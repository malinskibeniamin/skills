# Executable PR-entrypoint routing and context composition.

for command in 'gh pr create --fill' 'gh pr edit 12 --body-file /tmp/body.md' 'gh pr reopen 12' 'gh pr ready 12' 'gh stack submit --auto' 'gh --repo org/repo pr create --fill' 'git push origin feature' 'env GH_HOST=github.com gh pr create --draft'; do
  input=$(jq -nc --arg command "$command" '{tool_name:"Bash",tool_input:{command:$command}}')
  run_hook_eval "$REPO_ROOT/.claude/hooks/pre-bash.sh" "$input" 0 \
    "PR evidence reminder: $command" '[pr-evidence]'
done

# Native PR writes have no shell command. Check both hosts' generated matchers
# and the model-visible result; metadata-only edits must stay quiet.
if python3 - "$REPO_ROOT" <<'PY'
import json, re, subprocess, sys
from pathlib import Path

root = Path(sys.argv[1])
hook = root / ".claude/hooks/pr-evidence-nudge.sh"
for config in ["hooks/hooks.json", "hooks/codex-hooks.json"]:
    entries = json.loads((root / config).read_text())["hooks"]["PreToolUse"]
    for name, args, expected in [
        ("mcp__t3_code__pull_request_create", {"body": "draft", "draft": True}, True),
        ("mcp__t3_code__pull_request_update", {"body": "revised"}, True),
        ("mcp__t3_code__pull_request_update", {"ready": True}, True),
        ("mcp__t3_code__pull_request_update", {"ready": False}, True),
        ("mcp__t3_code__pull_request_update", {"addLabels": ["ui"]}, False),
        ("mcp__t3_code__pull_request_read", {}, False),
        ("mcp__codex_apps__github_create_pull_request", {"body": "ready"}, True),
        ("mcp__codex_apps__github_mark_pull_request_ready_for_review", {"pr_number": 1}, True),
        ("mcp__codex_apps__github_convert_pull_request_to_draft", {"pr_number": 1}, True),
        ("mcp__codex_apps__github_list_pull_request_reviews", {"pr_number": 1}, False),
        ("mcp__codex_apps__github_update_pull_request", {"body": "updated"}, True),
        ("mcp__codex_apps__github_update_pull_request", {"base_branch": "release"}, True),
        ("mcp__codex_apps__github_update_pull_request", {"title": "title only"}, False),
        ("Bash", {"command": "git push origin feature"}, True),
        ("Bash", {"command": "gh pr create --draft"}, True),
    ]:
        matched = name == "Bash" or any(
            re.search(entry.get("matcher", ""), name)
            and any(hook.name in item["command"] for item in entry["hooks"])
            for entry in entries
        )
        output = subprocess.check_output([hook], text=True, input=json.dumps(
            {"tool_name": name, "tool_input": args}
        )) if matched else ""
        assert bool(output) == expected, (config, name, args)
        if output:
            context = json.loads(output)["hookSpecificOutput"]["additionalContext"]
            assert "[pr-evidence]" in context and len(context.encode()) <= 480, context
            assert "pr/SKILL.md" in context
PY
then
  echo '  PASS  bounded evidence guidance reaches native and shell publication'
  PASS=$((PASS + 1))
else
  echo '  FAIL  evidence routing or context budget'
  FAIL=$((FAIL + 1)); ERRORS="$ERRORS\n  FAIL: evidence routing or context budget"
fi

# Successful hooks must return model-visible additionalContext; stderr alone is
# debug output on some hosts. A later RTK rewrite must survive alongside it.
fixture=$(mktemp -d)
cp "$REPO_ROOT/.claude/hooks/pre-bash.sh" "$REPO_ROOT/.claude/hooks/pr-evidence-nudge.sh" "$fixture/"
# A matching first line can make grep -q close a pipe while printf is still
# writing the body. Under pipefail the dispatcher used to skip the child.
if jq -nc '{tool_name:"Bash",tool_input:{command:("gh pr create --draft\n#" + ("x" * 262144))}}' \
  | "$fixture/pre-bash.sh" | jq -se 'length == 1 and (.[0].hookSpecificOutput.additionalContext | contains("[pr-evidence]"))' >/dev/null; then
  echo "  PASS  a long multiline body still routes the first command"
  PASS=$((PASS + 1))
else
  echo "  FAIL  a long multiline body lost the PR evidence reminder"
  FAIL=$((FAIL + 1)); ERRORS="$ERRORS\n  FAIL: long command routing"
fi
cat > "$fixture/rtk-rewrite.sh" <<'EOF'
#!/bin/bash
cat >/dev/null
printf '%s\n' '{"hookSpecificOutput":{"hookEventName":"PreToolUse","updatedInput":{"command":"rtk proxy gh pr create --fill"},"additionalContext":"rewrite context"}}'
EOF
chmod +x "$fixture/rtk-rewrite.sh"
input='{"tool_name":"Bash","tool_input":{"command":"gh pr create --fill"}}'
output=$(printf '%s' "$input" | "$fixture/pre-bash.sh" 2>/dev/null)
if printf '%s' "$output" | jq -e '.hookSpecificOutput | (.additionalContext | contains("[pr-evidence]") and contains("rewrite context")) and (.updatedInput.command == "rtk proxy gh pr create --fill")' >/dev/null 2>&1; then
  echo '  PASS  model-visible PR reminder composes with command rewrite'
  PASS=$((PASS + 1))
else
  echo '  FAIL  PR reminder lost from model context or clobbered rewrite'
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: PR reminder and command rewrite composition"
fi
rm -f "$fixture/rtk-rewrite.sh"
cat > "$fixture/enforce-toolchain.sh" <<'EOF'
#!/bin/bash
cat >/dev/null
printf '%s\n' '{"hookSpecificOutput":{"hookEventName":"PreToolUse","updatedInput":{"command":"git push --quiet"}}}'
EOF
chmod +x "$fixture/enforce-toolchain.sh"
input='{"tool_name":"Bash","tool_input":{"command":"git push"}}'
output=$(printf '%s' "$input" | "$fixture/pre-bash.sh" 2>/dev/null)
if printf '%s' "$output" | jq -e '.hookSpecificOutput | (.additionalContext | contains("[pr-evidence]")) and (.updatedInput.command == "git push --quiet")' >/dev/null 2>&1; then
  echo '  PASS  reminder preserves an earlier rewrite when RTK is absent'
  PASS=$((PASS + 1))
else
  echo '  FAIL  reminder clobbered an earlier rewrite without RTK'
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: earlier rewrite lost without RTK"
fi
rm -f "$fixture/pre-bash.sh" "$fixture/pr-evidence-nudge.sh" "$fixture/enforce-toolchain.sh"
rmdir "$fixture"

for command in 'gh pr view 12' 'gh pr checks 12' 'gh issue create' 'gh stack view --json' 'git status --short'; do
  input=$(jq -nc --arg command "$command" '{tool_name:"Bash",tool_input:{command:$command}}')
  output=$(printf '%s' "$input" | "$REPO_ROOT/.claude/hooks/pre-bash.sh" 2>&1)
  if printf '%s' "$output" | grep -qF '[pr-evidence]'; then
    echo "  FAIL  read-only/unrelated command nudged: $command"
    FAIL=$((FAIL + 1))
    ERRORS="$ERRORS\n  FAIL: unrelated PR evidence reminder: $command"
  else
    echo "  PASS  no PR evidence reminder: $command"
    PASS=$((PASS + 1))
  fi
done

# Completion must inspect the hosted PR body, not just print a reminder.
if python3 - "$REPO_ROOT" <<'PY'
import subprocess, sys
from pathlib import Path

root = Path(sys.argv[1])
template = (root / "pr/SKILL.md").read_text().split("```markdown\n", 1)[1].split("\n```", 1)[0]
url = "https://github.com/user-attachments/assets/1234"
def accepted(text):
    return subprocess.run([sys.executable, root / "scripts/pr-visual-evidence.py"],
                          text=True, input=text, capture_output=True).returncode == 0

filled = "\n".join(
    "UI packaging: " + url if line.startswith("UI packaging: ") else line
    for line in template.replace("<hosted-recording-url>", url).splitlines()
)
assert not accepted(template)
assert accepted(filled)
assert not accepted(filled.replace(f"![]({url})", ""))

# A non-behavioral PR still needs something the reviewer can see and check.
receipt = "<details>\nUI packaging: not applicable - documentation only.\n</details>"
proof = "Evidence: The guide now uses `--dry-run`; the documented command printed a plan."
assert accepted(proof + "\n" + receipt)
assert not accepted(receipt.replace("</details>", proof + "\n</details>"))
assert not accepted(proof + "\n" + receipt.replace("documentation only.", "<reason>"))
assert not accepted(proof + "\n" + receipt.replace("not applicable - documentation only.", url))
for invalid in ["Evidence: TBD", "Evidence: <example or result>", "Evidence: not applicable",
                "Visual evidence: not applicable - docs only.", "![diagram](https://example.com/broken.png",
                "<!-- " + proof + " -->", "```md\n" + proof + "\n```"]:
    assert not accepted(invalid + "\n" + receipt), invalid
assert not accepted("UI packaging: waived - no access; approval: <reference>\n![Still](https://example.com/state.png)")
PY
then
  echo "  PASS  the PR body template requires a real player and matching receipt"
  PASS=$((PASS + 1))
else
  echo "  FAIL  PR body template and hosted evidence checker disagree"
  FAIL=$((FAIL + 1)); ERRORS="$ERRORS\n  FAIL: PR body template and hosted evidence checker disagree"
fi

visual_root=$(mktemp -d)
visual_repo="$visual_root/repo"
visual_sid="pr-visual-eval-$$"
visual_session="/tmp/hook-session-$visual_sid"
trap 'rm -rf "$visual_root" "$visual_session"' EXIT
mkdir -p "$visual_root/bin" "$visual_session"
git init --bare -q "$visual_root/origin.git"
git init -q -b main "$visual_repo"
git -C "$visual_repo" config user.email eval@example.com
git -C "$visual_repo" config user.name Eval
printf 'syntax = "proto3";\n' > "$visual_repo/api.proto"
git -C "$visual_repo" add api.proto
git -C "$visual_repo" commit -qm base
git -C "$visual_repo" remote add origin "$visual_root/origin.git"
git -C "$visual_repo" push -qu origin main
git -C "$visual_repo" checkout -qb feature/api-contract
printf 'message Result { string value = 1; }\n' >> "$visual_repo/api.proto"
git -C "$visual_repo" commit -qam change
git -C "$visual_repo" push -qu origin feature/api-contract
: > "$visual_session/dirty-files-baseline"
cat > "$visual_root/bin/gh" <<'GH'
#!/bin/bash
case "$1 $2" in
  'pr list')
    case "${PR_LOOKUP:-ok}" in
      error) exit 1 ;;
      empty) echo '[]'; exit 0 ;;
      malformed) echo 'null'; exit 0 ;;
      stale) echo '[{"headRefOid":"old","body":"another revision"}]'; exit 0 ;;
      ambiguous) echo '[{},{}]'; exit 0 ;;
    esac
    test -f "$VISUAL_BODY" || exit 1
    jq -n --arg head "$(git rev-parse HEAD)" --rawfile body "$VISUAL_BODY" \
      '[{number:17,headRefOid:$head,body:$body}]'
    ;;
  *) exit 1 ;;
esac
GH
chmod +x "$visual_root/bin/gh"
export VISUAL_BODY="$visual_root/body.md"
visual_input=$(jq -nc --arg sid "$visual_sid" \
  '{session_id:$sid,last_assistant_message:"Intent: explain the contract | Impact: reviewable change\n🟢 done — PR published"}')
pushd "$visual_repo" >/dev/null
export PATH="$visual_root/bin:$PATH"

# Exercise the real prompt -> Stop connection, not just a prefilled endpoint.
for request in '/file-pr --draft' 'Open a ready PR.'; do
  rm -f "$visual_session/task-endpoint"
  jq -nc --arg prompt "$request" --arg sid "$visual_sid" \
    '{hook_event_name:"UserPromptSubmit",prompt:$prompt,session_id:$sid}' \
    | CLAUDE_SESSION_ID="$visual_sid" "$REPO_ROOT/.claude/hooks/intent-detect.sh" >/dev/null
  printf 'UI packaging: not applicable - API only.\n' > "$VISUAL_BODY"
  CLAUDE_SESSION_ID="$visual_sid" run_hook_eval "$REPO_ROOT/.claude/hooks/lifecycle-stop.sh" \
    "$visual_input" 2 "$request rejects a receipt without evidence" 'visual evidence'
  printf '\n```mermaid\nflowchart LR\n  API --> Result\n```\n' >> "$VISUAL_BODY"
  CLAUDE_SESSION_ID="$visual_sid" run_hook_eval "$REPO_ROOT/.claude/hooks/lifecycle-stop.sh" \
    "$visual_input" 0 "$request accepts a visible diagram on the same head"
done

printf 'Adds the result contract.\n\n- Testing: compatibility passes.\n' > "$VISUAL_BODY"
for result in 'error:Cannot read' 'malformed:Cannot read' 'stale:does not match' 'ambiguous:Multiple open PRs' 'empty:requested draft or ready'; do
  PR_LOOKUP=${result%%:*} CLAUDE_SESSION_ID="$visual_sid" run_hook_eval "$REPO_ROOT/.claude/hooks/lifecycle-stop.sh" \
    "$visual_input" 2 "PR lookup distinguishes missing, failed and stale: ${result%%:*}" "${result#*:}"
done
CLAUDE_SESSION_ID="$visual_sid" run_hook_eval "$REPO_ROOT/.claude/hooks/lifecycle-stop.sh" \
  "$visual_input" 2 'backend PR without visuals cannot complete' 'visual evidence'

for body in \
  $'```mermaid\nsequenceDiagram\n  Browser->>API: Read result\n  API-->>Browser: Result.value\n```' \
  $'```mermaid\n---\ntitle: Contract flow\n---\nflowchart LR\n  Browser-->API\n```' \
  $'```mermaid\nflowchart LR; Browser-->API\n```' \
  $'~~~mermaid\r\nflowchart LR\r\n  Browser-->API\r\n~~~\r\n' \
  '![Contract diagram](https://example.com/contract.png)' \
  '<video src="https://example.com/flow.mp4" controls></video>' \
  'https://github.com/user-attachments/assets/1234' \
  'Evidence: Sorted declarations; the generated schema diff was empty.'; do
  printf '%s\nUI packaging: not applicable — API-only change.\n' "$body" > "$VISUAL_BODY"
  CLAUDE_SESSION_ID="$visual_sid" run_hook_eval "$REPO_ROOT/.claude/hooks/lifecycle-stop.sh" \
    "$visual_input" 0 "hosted evidence or explicit scoped exception permits completion: ${body:0:45}"
done

for body in \
  'Architecture preview unavailable: browser missing.' \
  '![Diagram](/tmp/architecture.png)' \
  $'```mermaid\n```' \
  $'```mermaid\nsequenceDiagram\n```' \
  $'```mermaid\nflowchart LR\n A-->B' \
  $'```markdown\n![Example](https://example.com/example.png)\n```' \
  $'<details>\n```mermaid\nflowchart LR\n  A-->B\n```\n</details>' \
  $'<details>\n![Hidden](https://example.com/diagram.png)\n</details>' \
  '    ![Code, not a diagram](https://example.com/diagram.png)' \
  '<!-- ![Hidden](https://example.com/hidden.png) -->' \
  'Visual evidence: not applicable —'; do
  printf '%s\nUI packaging: not applicable — API-only change.\n' "$body" > "$VISUAL_BODY"
  CLAUDE_SESSION_ID="$visual_sid" run_hook_eval "$REPO_ROOT/.claude/hooks/lifecycle-stop.sh" \
    "$visual_input" 2 "missing, local, empty or hidden evidence is rejected: ${body:0:45}" 'visual evidence'
done

# Every PR declares whether consumer/end-user UI changed; unrelated visuals cannot
# silently satisfy the recording requirement. These exercise the real Stop hook.
for body in \
  '![UI screenshot](https://example.com/screen.png)' \
  $'UI packaging: https://example.com/demo.mp4\n```mermaid\nflowchart LR\n  A-->B\n```' \
  $'UI packaging: https://example.com/old.mp4\n<video src="https://example.com/new.mp4" controls></video>' \
  $'```mermaid\nflowchart LR\n  A-->B\n```' \
  $'UI packaging: https://example.com/screen.png\n![UI screenshot](https://example.com/screen.png)' \
  $'UI packaging: https://example.com/demo.mp4\n<img src="https://example.com/demo.mp4">' \
  $'UI packaging: https://example.com/demo.mp4\n<details>\n<video src="https://example.com/demo.mp4"></video>\n</details>' \
  $'UI packaging: https://example.com/demo.mp4\n<details><details>notes</details>\n![](https://example.com/demo.mp4)\n</details>' \
  $'UI packaging: https://example.com/demo.mp4\n<video data-src="https://example.com/demo.mp4"></video>' \
  $'UI packaging: https://example.com/demo.mp4\n<pre>\n![](https://example.com/demo.mp4)\n</pre>' \
  $'UI packaging: https://example.com/demo.mp4\n[watch this](https://example.com/demo.mp4)' \
  $'UI packaging: https://github.com/user-attachments/assets/1234\n![Screenshot](https://github.com/user-attachments/assets/1234)' \
  $'UI packaging: https://example.com/demo.mp4\n    <video src="https://example.com/demo.mp4"></video>' \
  $'UI packaging: /tmp/demo.mp4\n![UI screenshot](https://example.com/screen.png)' \
  $'UI packaging: https://localhost/demo.mp4\n![UI screenshot](https://example.com/screen.png)' \
  $'<!-- UI packaging: https://example.com/demo.mp4 -->\n![UI screenshot](https://example.com/screen.png)' \
  $'```markdown\nUI packaging: https://example.com/demo.mp4\n```\n![UI screenshot](https://example.com/screen.png)' \
  $'UI packaging: not applicable —\n![UI screenshot](https://example.com/screen.png)' \
  $'UI packaging: waived — recorder missing\n![UI screenshot](https://example.com/screen.png)'; do
  printf '%s\n' "$body" > "$VISUAL_BODY"
  CLAUDE_SESSION_ID="$visual_sid" run_hook_eval "$REPO_ROOT/.claude/hooks/lifecycle-stop.sh" \
    "$visual_input" 2 "UI packaging declaration rejects missing/invalid evidence: ${body:0:45}" 'UI packaging'
done
for body in \
  $'UI packaging: https://example.com/demo.mp4\n<video src="https://example.com/demo.mp4" controls></video>' \
  $'![](<https://example.com/demo.mp4>)\n\n<details>\nUI packaging: https://example.com/demo.mp4\n</details>' \
  $'<details>notes</details>\n\n![](https://example.com/demo.mp4)\n\nUI packaging: https://example.com/demo.mp4' \
  $'UI packaging: https://github.com/user-attachments/assets/1234\nhttps://github.com/user-attachments/assets/1234' \
  $'https://github.com/user-attachments/assets/1234\n\n<details>\n<summary>Notes</summary>\nUI packaging: https://github.com/user-attachments/assets/1234\n</details>' \
  $'UI packaging: waived — capture access unavailable; approval: user message in this PR.\n![UI state](https://example.com/state.png)'; do
  printf '%s\n' "$body" > "$VISUAL_BODY"
  CLAUDE_SESSION_ID="$visual_sid" run_hook_eval "$REPO_ROOT/.claude/hooks/lifecycle-stop.sh" \
    "$visual_input" 0 "explicit recording or owner waiver permits completion: ${body:0:45}"
done

printf 'UI packaging: not applicable — API-only change.\n' > "$VISUAL_BODY"
printf 'ship\n' > "$visual_session/task-endpoint"
CLAUDE_SESSION_ID="$visual_sid" run_hook_eval "$REPO_ROOT/.claude/hooks/lifecycle-stop.sh" \
  "$visual_input" 2 'ship endpoint retains the same visual requirement' 'visual evidence'
rm "$VISUAL_BODY"
CLAUDE_SESSION_ID="$visual_sid" run_hook_eval "$REPO_ROOT/.claude/hooks/lifecycle-stop.sh" \
  "$visual_input" 2 'unreadable hosted body cannot pass evidence verification' 'Cannot read'
printf 'push\n' > "$visual_session/task-endpoint"
CLAUDE_SESSION_ID="$visual_sid" run_hook_eval "$REPO_ROOT/.claude/hooks/lifecycle-stop.sh" \
  "$visual_input" 0 'push-only endpoint needs no PR or diagram'
popd >/dev/null

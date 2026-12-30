# Evals for bash-verbose-guard.sh + CLAUDE.md Bash Discipline section.

HOOK="$REPO_ROOT/.claude/hooks/bash-verbose-guard.sh"

run_file_eval "$HOOK" "bash-verbose-guard.sh exists"
run_executable_eval "$HOOK" "bash-verbose-guard.sh executable"
run_content_eval "$REPO_ROOT/.claude/hooks/pre-bash.sh" "bash-verbose-guard.sh" \
  "manifest registers bash-verbose-guard"

# Check the actual model-facing output, not just stderr. A repeated command
# isn't redundant evidence: live state and test results can change.
if (
  set -e
  export CLAUDE_SESSION_ID="bash-budget-$$" HOOK_METRICS_DISABLED=0
  HOOK_METRICS_DIR=$(mktemp -d)
  export HOOK_METRICS_DIR
  trap 'rm -rf "$HOOK_METRICS_DIR" "/tmp/hook-session-$CLAUDE_SESSION_ID"' EXIT
  run() {
    jq -nc --arg command "$1" '{tool_name:"Bash",tool_input:{command:$command}}' | bash "$HOOK" 2>&1
  }
  test -z "$(run ls)" || exit 1
  for i in 1 2; do
    test -z "$(run 'bun run test --filter changed-after-the-first-failure')" || exit 1
    test -z "$(run 'gh pr view 12 --json statusCheckRollup --jq .statusCheckRollup')" || exit 1
  done
  run 'gh pr view sensitive-fixture --json body,comments' | jq -e '.hookSpecificOutput.additionalContext | contains("jq")' >/dev/null || exit 1
  jq -se 'length == 1 and .[0].drain_type == "nudge-gh-jq" and (tostring | contains("sensitive-fixture") | not)' "$HOOK_METRICS_DIR/bash-drains.jsonl" >/dev/null
); then
  echo "  PASS  fresh verification stays quiet; large queries warn without logging arguments"; PASS=$((PASS + 1))
else
  echo "  FAIL  Bash context or telemetry regression"; FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: Bash context or telemetry regression"
fi

# Bash discipline is machine-enforced, not documented in CLAUDE.md (lean contract).
run_file_eval "$REPO_ROOT/.claude/hooks/bash-verbose-guard.sh" \
  "bash-verbose-guard hook exists (owns bash discipline)"
run_file_eval "$REPO_ROOT/.claude/hooks/llm-truncate.sh" \
  "llm-truncate hook exists (owns output caps)"

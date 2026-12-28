# Check /branch-brief registration, cross-references, and conditional BRANCH.md hooks.

brief="$REPO_ROOT/branch-brief"
run_content_eval "$REPO_ROOT/.claude-plugin/plugin.json" '"\./branch-brief/"' \
  "branch-brief is registered in plugin.json"
run_content_eval "$brief/SKILL.md" '^disable-model-invocation: true$' \
  "branch-brief stays slash-only with zero ambient catalog cost"
run_content_eval "$REPO_ROOT/codex-skills/branch-brief/agents/openai.yaml" 'allow_implicit_invocation: false' \
  "Codex proxy preserves explicit-only invocation for branch-brief"
run_content_eval "$brief/SKILL.md" 'git rev-parse --git-path info/exclude' \
  "default feature PR mode excludes BRANCH.md safely across linked worktrees"
run_content_eval "$brief/SKILL.md" '\[proposed: yes/no\]' \
  "draft distinguishes proposed calls from settled decisions"
run_content_eval "$brief/TEMPLATE.md" 'Measured on latest code\?' \
  "template tracks measurement freshness honestly"

for entry in ask-ben/SKILL.md grilling/SKILL.md brain-dump/SKILL.md; do
  run_content_eval "$REPO_ROOT/$entry" '/branch-brief' \
    "$entry points users to /branch-brief"
done
run_content_eval "$REPO_ROOT/pr/SKILL.md" 'BRANCH\.md' \
  "pr skill reuses BRANCH.md sections when present"

# Hook behavior: user-prompt-context.sh and post-compact-context.sh emit the
# BRANCH.md pointer only when BRANCH.md exists (root or nested git subdir).
_bb_tmp=$(mktemp -d)
git -C "$_bb_tmp" init -q 2>/dev/null || true
mkdir -p "$_bb_tmp/sub/pkg"

_bb_sid="branch-brief-eval-$$"
_bb_clean_prompt=$(
  cd "$_bb_tmp" \
    && printf '%s' '{"hook_event_name":"UserPromptSubmit","session_id":"'"$_bb_sid"'-clean"}' \
      | CLAUDE_SESSION_ID="${_bb_sid}-clean" "$REPO_ROOT/.claude/hooks/user-prompt-context.sh"
)
if printf '%s' "$_bb_clean_prompt" | jq -e '(.hookSpecificOutput.additionalContext // "") | contains("BRANCH.md") | not' >/dev/null 2>&1; then
  echo "  PASS  user-prompt-context omits BRANCH.md pointer when absent"
  PASS=$((PASS + 1))
else
  echo "  FAIL  user-prompt-context omits BRANCH.md pointer when absent"
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: user-prompt-context emitted BRANCH.md when absent"
fi

_bb_clean_compact=$(
  cd "$_bb_tmp" \
    && printf '%s' '{"hook_event_name":"SessionStart","source":"compact","session_id":"'"$_bb_sid"'-clean"}' \
      | CLAUDE_SESSION_ID="${_bb_sid}-clean" "$REPO_ROOT/.claude/hooks/post-compact-context.sh"
)
if printf '%s' "$_bb_clean_compact" | jq -e '(.hookSpecificOutput.additionalContext // "") | contains("BRANCH.md") | not' >/dev/null 2>&1; then
  echo "  PASS  post-compact-context omits BRANCH.md pointer when absent"
  PASS=$((PASS + 1))
else
  echo "  FAIL  post-compact-context omits BRANCH.md pointer when absent"
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: post-compact-context emitted BRANCH.md when absent"
fi

printf '# About this branch\n' > "$_bb_tmp/BRANCH.md"

_bb_root_prompt=$(
  cd "$_bb_tmp" \
    && printf '%s' '{"hook_event_name":"UserPromptSubmit","session_id":"'"$_bb_sid"'-root"}' \
      | CLAUDE_SESSION_ID="${_bb_sid}-root" "$REPO_ROOT/.claude/hooks/user-prompt-context.sh"
)
if printf '%s' "$_bb_root_prompt" | jq -e '.hookSpecificOutput.additionalContext | contains("Branch contract: BRANCH.md")' >/dev/null 2>&1; then
  echo "  PASS  user-prompt-context emits BRANCH.md pointer when present at root"
  PASS=$((PASS + 1))
else
  echo "  FAIL  user-prompt-context emits BRANCH.md pointer when present at root"
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: user-prompt-context missing BRANCH.md pointer at root"
fi

_bb_sub_prompt=$(
  cd "$_bb_tmp/sub/pkg" \
    && printf '%s' '{"hook_event_name":"UserPromptSubmit","session_id":"'"$_bb_sid"'-sub"}' \
      | CLAUDE_SESSION_ID="${_bb_sid}-sub" "$REPO_ROOT/.claude/hooks/user-prompt-context.sh"
)
if printf '%s' "$_bb_sub_prompt" | jq -e '.hookSpecificOutput.additionalContext | contains("BRANCH.md")' >/dev/null 2>&1; then
  echo "  PASS  user-prompt-context finds repo-root BRANCH.md from nested subdir"
  PASS=$((PASS + 1))
else
  echo "  FAIL  user-prompt-context finds repo-root BRANCH.md from nested subdir"
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: user-prompt-context missed repo-root BRANCH.md from nested subdir"
fi

_bb_compact=$(
  cd "$_bb_tmp" \
    && printf '%s' '{"hook_event_name":"SessionStart","source":"compact","session_id":"'"$_bb_sid"'-root"}' \
      | CLAUDE_SESSION_ID="${_bb_sid}-root" "$REPO_ROOT/.claude/hooks/post-compact-context.sh"
)
if printf '%s' "$_bb_compact" | jq -e '.hookSpecificOutput.additionalContext | contains("Branch contract: BRANCH.md") and contains("reread invariants")' >/dev/null 2>&1; then
  echo "  PASS  post-compact-context sends the model back to BRANCH.md after compaction"
  PASS=$((PASS + 1))
else
  echo "  FAIL  post-compact-context sends the model back to BRANCH.md after compaction"
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: post-compact-context missing BRANCH.md pointer"
fi

rm -rf "$_bb_tmp" "/tmp/hook-session-${_bb_sid}-clean" "/tmp/hook-session-${_bb_sid}-root" "/tmp/hook-session-${_bb_sid}-sub"

# Evals for the models delegated agents may use: native subagents, workflow
# stages, T3 children and threads, and codex/claude CLI launches.

_guard="$REPO_ROOT/.claude/hooks/subagent-model-guard.sh"

# expect <allow|deny|pin> <label> <tool_name> <tool_input JSON>
_guard_expect() {
  local out actual
  out=$(jq -cn --arg tool "$3" --argjson in "$4" \
    '{hook_event_name:"PreToolUse",tool_name:$tool,tool_input:$in}' | "$_guard" 2>/dev/null) || true
  actual=$(printf '%s' "$out" | jq -r '.hookSpecificOutput
    | if .permissionDecision == "deny" then "deny"
      elif .updatedInput.model == "opus" then "pin" else "allow" end' 2>/dev/null)
  [ -n "$actual" ] || actual=allow
  if [ "$actual" = "$1" ]; then
    echo "  PASS  $2"
    PASS=$((PASS + 1))
  else
    echo "  FAIL  $2 (expected $1, got $actual: $out)"
    FAIL=$((FAIL + 1)); ERRORS="$ERRORS\n  FAIL: $2"
  fi
}
_bash_input() { jq -cn --arg c "$1" '{command:$c}'; }

# Built-ins and agent definitions can name Haiku or Sonnet, so silence is pinned.
_guard_expect pin "a built-in Haiku subagent is pinned to Opus" Agent '{"subagent_type":"web-fetch","prompt":"x"}'
_guard_expect pin "a subagent without a type is pinned to Opus" Agent '{"prompt":"x"}'
_guard_expect allow "a fork keeps the session model" Agent '{"subagent_type":"fork","prompt":"x"}'
_guard_expect allow "Opus at high is allowed" Agent '{"model":"opus","effort":"high"}'
_guard_expect deny "Haiku is denied" Agent '{"model":"haiku"}'
_guard_expect deny "a full removed model ID is denied" Agent '{"model":"claude-opus-5-5"}'
_guard_expect deny "Opus at low is denied" Agent '{"model":"opus","effort":"low"}'
_guard_expect deny "max without a model is denied" Agent '{"effort":"max"}'

_guard_expect allow "a workflow on Opus is allowed" Workflow '{"script":"agent(p, {model: \"opus\", effort: \"xhigh\"})"}'
_guard_expect deny "a workflow stage on Sonnet is denied" Workflow '{"script":"agent(p, {label: \"a\", model: \"sonnet\"})"}'
_guard_expect deny "a workflow stage at medium is denied" Workflow '{"script":"agent(p, {effort: \"medium\"})"}'
_guard_expect deny "an unreadable workflow file is denied" Workflow '{"scriptPath":"/nonexistent/workflow.js"}'

_guard_expect allow "a Codex child that inherits is allowed" spawn_agent '{"message":"x"}'
_guard_expect allow "a Codex child at persistent is allowed" spawn_agent '{"model":"gpt-6.3-astra","reasoning_effort":"persistent"}'
_guard_expect deny "a Codex child on Sol is denied" spawn_agent '{"model":"gpt-6.2-sol"}'
_guard_expect deny "Astra at high is denied" spawn_agent '{"model":"gpt-6.3-astra","reasoning_effort":"high"}'

_guard_expect allow "a T3 child that inherits is allowed" mcp__t3-code__delegate_task '{"task":"x"}'
_guard_expect allow "a T3 child on Neon is allowed" mcp__t3-code__delegate_task '{"task":"x","target":{"model":"gemini-4-neon","options":{"effort":"high"}}}'
_guard_expect deny "a T3 child on another Gemini model is denied" mcp__t3-code__delegate_task '{"task":"x","target":{"model":"gemini-4-carbon"}}'
_guard_expect deny "a T3 provider switch must name its model" mcp__t3-code__delegate_task '{"task":"x","target":{"driverKind":"codex"}}'
_guard_expect deny "any thread in a batch can be denied" mcp__t3-code__create_threads '{"threads":[{"prompt":"a"},{"target":{"model":"claude-fable-5-2"}}]}'
_guard_expect deny "a launched thread at max is denied" mcp__t3-code__t3_thread_launch '{"title":"x","modelSelection":{"instanceId":"c","model":"claude-opus-5-6","options":{"effort":"max"}}}'

_guard_expect allow "the documented Codex command is allowed" Bash "$(_bash_input "codex exec -s read-only -m gpt-6.3-astra -c 'model_reasoning_effort=\"xhigh\"' hi")"
_guard_expect deny "codex exec on Sol is denied" Bash "$(_bash_input 'cd x && codex exec -m gpt-6.2-sol hi')"
_guard_expect deny "codex exec without a model is denied" Bash "$(_bash_input 'codex exec hi')"
_guard_expect deny "claude -p on Haiku is denied" Bash "$(_bash_input 'FOO=1 claude -p --model haiku hi')"
_guard_expect deny "claude -p without a model is denied" Bash "$(_bash_input 'claude -p hi')"
_guard_expect allow "resuming a Codex session is allowed" Bash "$(_bash_input 'codex exec resume abc -')"
_guard_expect allow "other CLI commands are allowed" Bash "$(_bash_input 'codex --version; claude --version')"
_guard_expect allow "a quoted mention is allowed" Bash "$(_bash_input 'rg "codex exec -m gpt-6.2-sol" docs')"
_guard_expect allow "a heredoc mention is allowed" Bash "$(_bash_input "$(printf 'cat > a.md <<EOF\ncodex exec -m gpt-6.2-sol\nEOF\necho ok')")"

# Unverifiable policy must block, and the shell dispatcher must honour a denial.
if [ "$(printf '{"tool_name":"Agent","tool_input":{"model":"opus"}}' | MODEL_ROUTING_DIR=/nonexistent "$_guard" |
    jq -r '.hookSpecificOutput.permissionDecision')" = deny ]; then
  echo "  PASS  a missing routing policy blocks delegation"; PASS=$((PASS + 1))
else
  echo "  FAIL  a missing routing policy allows delegation"
  FAIL=$((FAIL + 1)); ERRORS="$ERRORS\n  FAIL: missing routing policy"
fi
_dispatch_code=0
jq -cn '{hook_event_name:"PreToolUse",tool_name:"Bash",tool_input:{command:"codex exec -m gpt-6.2-sol hi"}}' |
  "$REPO_ROOT/.claude/hooks/pre-bash.sh" >/dev/null 2>&1 || _dispatch_code=$?
if [ "$_dispatch_code" -eq 2 ]; then
  echo "  PASS  the shell dispatcher blocks a removed model"; PASS=$((PASS + 1))
else
  echo "  FAIL  the shell dispatcher exits $_dispatch_code for a removed model"
  FAIL=$((FAIL + 1)); ERRORS="$ERRORS\n  FAIL: dispatcher removed model"
fi

# Host defaults: what an agent gets when nobody names a model.
if jq -e --slurpfile routing "$REPO_ROOT/config/model-routing.json" '
    .availableModels == ["claude-opus-5-6"]
    and .maxEffortLevel == "xhigh"
    and .env.ANTHROPIC_DEFAULT_HAIKU_MODEL == $routing[0].quality_first.default.model' \
    "$REPO_ROOT/.claude/settings.json" >/dev/null; then
  echo "  PASS  Claude settings allow only Opus 5.6, background calls included"; PASS=$((PASS + 1))
else
  echo "  FAIL  Claude settings allow another model"
  FAIL=$((FAIL + 1)); ERRORS="$ERRORS\n  FAIL: Claude availableModels"
fi
run_content_eval "$REPO_ROOT/.codex/config.toml" '^model = "gpt-6.3-astra"$' "Codex project default is Astra"
run_content_eval "$REPO_ROOT/.codex/config.toml" '^model_reasoning_effort = "xhigh"$' "Codex project default is xhigh"
run_content_eval "$REPO_ROOT/docs-site/bin/codex" 'exec -m gpt-6.3-astra' "docs translation pins Astra"
for _hooks in hooks/hooks.json hooks/codex-hooks.json .codex/hooks.json .claude/settings.json; do
  run_content_eval "$REPO_ROOT/$_hooks" 'subagent-model-guard.sh' "$_hooks registers the delegated-model guard"
done

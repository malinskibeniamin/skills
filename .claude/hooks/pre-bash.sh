#!/bin/bash
set -uo pipefail

# PreToolUse(Bash) dispatcher: one process decides which guards can possibly
# fire before spawning them. Each policy child costs ~25-125ms (hook-lib init);
# an innocent `ls` used to pay all guards. Now the dispatcher extracts the
# command once, spawns only matching policy children, then always delegates to
# RTK so its upstream registry owns rewrite-versus-pass-through decisions.
#
# Contract: children run in order; first deny (exit 2) wins -- its output is
# forwarded and the batch stops; otherwise all stderr is forwarded, model
# context accumulates, and the LAST non-empty stdout owns other fields
# (rtk-rewrite runs last so its rewritten input survives).
#
# When adding a rule to a child, extend its trigger union here -- the
# differential evals catch a union that goes stale (deny stops firing).

_input=$(cat)
_dir="$(cd "$(dirname "$0")" && pwd)"
_cmd=$(printf '%s' "$_input" | jq -r '.tool_input.command // empty' 2>/dev/null || true)
[ -z "$_cmd" ] && exit 0
# Union matching is on NORMALIZED text: backslash escapes (r\m) and quote
# splitting (r"m") are classic guard evasion; argv still resolves to rm.
_cmd_norm=$(printf '%s' "$_cmd" | tr -d "\\\\\"'")

# hook script -> trigger union (ERE). Child is spawned only when it matches.
_hooks=(
  "enforce-toolchain.sh|npm|npx|yarn|pnpm|tsgo|eslint|prettier|bun|rm|sleep|git|cat <<|killall|pkill|osascript"
  "llm-test-flags.sh|vitest|rstest|playwright|bun (run )?test|jest|--watch"
  "conventional-commits-check.sh|git commit|git.*-m"
  "branch-safety-check.sh|git (commit|push|checkout|switch|worktree|branch)"
  # snyk stays dispatcher-routed: a standalone `if: "Bash(snyk *)"` entry
  # missed bunx/npx/env-prefixed invocations and curl calls to api.snyk.io
  # (PR 72 review). The union below covers every shape the guard accepts.
  "snyk-project-create-guard.sh|snyk"
  "launchdarkly-cli-guard.sh|[Ll][Aa][Uu][Nn][Cc][Hh][Dd][Aa][Rr][Kk][Ll][Yy]"
  "bash-verbose-guard.sh|git[[:space:]]+commit|gh[[:space:]]"
  "pr-evidence-nudge.sh|gh[[:space:]]|git[[:space:]]+push"
  "bend-laws-guard.sh|\.bend"
  "subagent-model-guard.sh|(codex|claude) "
  # Universal by design: RTK's registry is the command allowlist.
  "rtk-rewrite.sh|.+"
)

_input_file=$(mktemp) || { printf '%s\n' 'Cannot create hook payload file.' >&2; exit 2; }
trap 'rm -f "$_input_file"' EXIT

_stdout_final=""
_contexts=""
_updated_command=""
for _entry in "${_hooks[@]}"; do
  _h="${_entry%%|*}"
  _union="${_entry#*|}"
  [ -x "$_dir/$_h" ] || continue
  # No per-rule process on ordinary calls. For multiline input preserve
  # grep's line boundaries without a short-read SIGPIPE under pipefail.
  if [[ "$_cmd_norm" == *$'\n'* ]]; then
    grep -qE -- "$_union" <<< "$_cmd_norm" || continue
  else
    [[ "$_cmd_norm" =~ $_union ]] || continue
  fi
  # Children write stderr straight through. Payload-file failures block rather
  # than silently disabling guards. Deny = exit 2. A child emitting
  # updatedInput rewrites the command for every LATER child, so rewrites
  # compose instead of last-stdout-wins clobbering earlier ones.
  _out=""; _code=0
  printf '%s' "$_input" >"$_input_file" || exit 2
  _out=$("$_dir/$_h" <"$_input_file") || _code=$?
  if [ "$_code" -eq 2 ]; then
    [ -n "$_out" ] && printf '%s\n' "$_out"
    exit 2
  fi
  if [ -n "$_out" ]; then
    _stdout_final="$_out"
    _context=$(printf '%s' "$_out" | jq -r '.hookSpecificOutput.additionalContext // empty | select(type == "string")' 2>/dev/null || true)
    if [ -n "$_context" ]; then
      _contexts="${_contexts:+$_contexts
}$_context"
    fi
    _upd=$(printf '%s' "$_out" | jq -r '.hookSpecificOutput.updatedInput.command // empty' 2>/dev/null || true)
    if [ -n "$_upd" ]; then
      _updated_command="$_upd"
      _cmd="$_upd"
      _cmd_norm=$(printf '%s' "$_cmd" | tr -d "\\\\\"'")
      _input=$(printf '%s' "$_input" | jq -c --arg c "$_upd" '.tool_input.command = $c' 2>/dev/null || printf '%s' "$_input")
    fi
  fi
done

if [ -n "$_contexts$_updated_command" ]; then
  _stdout_final=$(printf '%s' "$_stdout_final" | jq -c --arg context "$_contexts" --arg command "$_updated_command" '
    if $context != "" then .hookSpecificOutput.additionalContext = $context else . end |
    if $command != "" then .hookSpecificOutput.updatedInput.command = $command else . end')
fi
[ -n "$_stdout_final" ] && printf '%s\n' "$_stdout_final"
exit 0

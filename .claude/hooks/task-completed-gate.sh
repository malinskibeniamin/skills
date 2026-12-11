#!/bin/bash
set -eo pipefail
_lib="$(dirname "$0")/_hook-lib.sh"; if [ -f "$_lib" ]; then source "$_lib"; else _m="${TMPDIR:-/tmp}/frontend-skills-broken.${CLAUDE_SESSION_ID:-fs}"; [ -f "$_m" ] || { echo "[frontend-skills] _hook-lib.sh unavailable - run: /plugin install frontend-skills --force" >&2; touch "$_m" 2>/dev/null; }; exit 0; fi

# TaskCompleted: a prior session failure is a reason to refresh verification,
# not a current task verdict. Recheck once against current session-owned files.
# PASS/unknown state adds no run; final Stop verification remains authoritative.

_hook_input=$(cat 2>/dev/null || echo '{}')
hook_adopt_stdin_session
_hook_assert_bound_worktree

status=$(hook_stop_get_test_status)
[ "$status" = "FAIL" ] || exit 0

# Without current ownership or a runner, the old marker is not proof of a
# current failure. Leave it unchanged rather than inventing a passing result.
hook_has_session_tracking || exit 0
changed_files=$(hook_session_changed_files "ts|tsx")
[ -n "$changed_files" ] || exit 0
repo_root=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
[ -n "$(hook_select_test_runner "$repo_root")" ] || exit 0

test_output=""
test_exit=0
test_output=$(hook_run_related_tests "$repo_root" "$changed_files" 2>&1) || test_exit=$?
if [ "$test_exit" -eq 0 ]; then
  hook_stop_save_test_results "PASS" "$test_output"
  exit 0
fi
hook_stop_save_test_results "FAIL" "$test_output"

subject=$(echo "$_hook_input" | jq -r '.task.subject // .subject // empty' 2>/dev/null | head -c 120)
diagnostics=$(printf '%s' "$test_output" | tail -20)
reason=$(printf 'Blocked completing task%s: current test run FAILED (exit %s).\n%s' \
  "${subject:+ \"$subject\"}" "$test_exit" "${diagnostics:-No diagnostics were emitted.}")
_hook_log_entry "block" "task-completed-red-tests" task-completed-gate
escaped=$(_safe_json_escape "$reason")
echo "{\"decision\":\"block\",\"reason\":$escaped}" >&2
exit 2

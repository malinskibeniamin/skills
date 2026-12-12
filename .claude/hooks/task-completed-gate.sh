#!/bin/bash
set -eo pipefail
_lib="$(dirname "$0")/_hook-lib.sh"; if [ -f "$_lib" ]; then source "$_lib"; else _m="${TMPDIR:-/tmp}/frontend-skills-broken.${CLAUDE_SESSION_ID:-fs}"; [ -f "$_m" ] || { echo "[frontend-skills] _hook-lib.sh unavailable - run: /plugin install frontend-skills --force" >&2; touch "$_m" 2>/dev/null; }; exit 0; fi

# A historical failure is a reason to recheck, not a current verdict.
_hook_input=$(cat 2>/dev/null || echo '{}')
hook_adopt_stdin_session
_hook_assert_bound_worktree
[ "$(hook_stop_get_test_status)" = "FAIL" ] || exit 0
hook_has_session_tracking || exit 0
repo_root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
cd "$repo_root" || exit 0
changed_files=$(hook_session_changed_files "ts|tsx")
hook_run_related_tests "$repo_root" "$changed_files" --record && exit 0

subject=$(printf '%s' "$_hook_input" | jq -r '(.task_subject // .task.subject // .subject // "")[:120]' 2>/dev/null || true)
reason=$(printf 'Blocked completing task%s: %s' "${subject:+ \"$subject\"}" "$hook_test_failure")
_hook_log_entry "block" "task-completed-red-tests" task-completed-gate
printf '{"decision":"block","reason":%s}\n' "$(_safe_json_escape "$reason")" >&2
exit 2

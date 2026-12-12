#!/bin/bash
set -eo pipefail

# Canonical hook. scripts/generate-hook-configs.sh syncs the starter copy.
# The dispatcher owns the retry limit and needs the actual repair verdict.
# Keep the loop guard for standalone installations.
_hook_input=$(cat)
if printf '%s' "$_hook_input" | jq -e '.stop_hook_active == true' >/dev/null 2>&1; then
  [ "${HOOK_STOP_DISPATCHED:-}" = 1 ] || exit 0
  # The dispatcher reports this verdict without another continuation.
  # Spending the block budget (or downgrading to a note) would hide a failure.
  HOOK_STOP_BLOCK_CAP_GUARD=0
fi

_shim="$(dirname "$0")/source-hook-lib.sh"
if [ -f "$_shim" ]; then . "$_shim"; fi
if ! type hook_run_related_tests &>/dev/null; then
  echo "Cannot verify: install source-hook-lib.sh and _hook-lib.sh alongside typecheck-stop.sh." >&2
  exit 1
fi
hook_adopt_stdin_session
_hook_assert_bound_worktree

# Discover paths from the worktree root even when invoked from a subdirectory.
# Keep a package-local type:check when there is one.
repo_root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
changed_files=$(cd "$repo_root" && hook_session_changed_files "ts|tsx")
[ -n "$changed_files" ] || exit 0
if [ ! -f package.json ]; then cd "$repo_root"; fi
jq -e '.scripts["type:check"]' package.json >/dev/null 2>&1 || exit 0

# Type errors outside this session or already in the baseline are not new
# findings. Neither case should skip related tests or imply they passed.
type_status=PASS
type_exit=0
output=$(bun run type:check 2>&1) || type_exit=$?
if [ "$type_exit" -ne 0 ]; then
  type_status=FAIL
  errors=$(printf '%s\n' "$output" | grep -E '^.+\.(ts|tsx)\([0-9]+,' | sort || true)
  if [ -z "$errors" ] || grep -Eq '^error TS[0-9]+:' <<< "$output"; then
    # A crashed checker or project-level error has no file to attribute.
    truncated=$(head -30 <<< "$output")
    hook_stop_finding "$(printf 'Type check failed (exit %s):\n%s' "$type_exit" "${truncated:-No diagnostics were emitted.}")"
  else
    # If scoping itself fails, retain the checker diagnostics.
    if hook_has_session_tracking && scoped=$(hook_filter_errors_to_session "$errors" "$changed_files" "$repo_root" 2>/dev/null); then
      errors="$scoped"
      [ -n "$errors" ] || type_status="FAIL (other session)"
    fi
    baseline="$_hook_session_dir/typecheck-baseline"
    if [ -n "$errors" ] && [ -s "$baseline" ]; then
      errors=$(comm -23 - "$baseline" <<< "$errors" 2>/dev/null || printf '%s' "$errors")
      [ -n "$errors" ] || type_status="FAIL (pre-existing only)"
    fi
    if [ -n "$errors" ]; then
      hook_stop_finding "$(printf 'Type errors:\n%s' "$(head -30 <<< "$errors")")"
    fi
  fi
fi

cd "$repo_root"
hook_run_related_tests "$repo_root" "$changed_files" --record || hook_stop_finding "$hook_test_failure"
printf 'typecheck %s, tests %s\n' "$type_status" "$hook_test_status" > "$_hook_session_dir/last-stop" 2>/dev/null || true
hook_stop_enforce

#!/bin/bash
set -eo pipefail

# Escape hatch: when Claude is already responding to a Stop block, do not
# block again -- prevents infinite hostage loops (audit cluster 1).
_sha_in=$(cat); if printf '%s' "$_sha_in" | jq -e '.stop_hook_active == true' >/dev/null 2>&1; then exit 0; fi


# Stop hook: run type checking and related tests before Claude finishes.
# Only runs if JS/TS files were actually changed BY THIS SESSION.

# Source hook-lib for session-scoped file tracking
_shim="$(dirname "$0")/source-hook-lib.sh"; if [ -f "$_shim" ]; then . "$_shim" 2>/dev/null || true; fi
_hook_input="$_sha_in"
type hook_adopt_stdin_session &>/dev/null && hook_adopt_stdin_session
type _hook_assert_bound_worktree &>/dev/null && _hook_assert_bound_worktree

# Session-scoped: only check files this session touched
if type hook_session_changed_files &>/dev/null; then
  changed_files=$(hook_session_changed_files "ts|tsx")
else
  changed_files=$(git diff --name-only HEAD 2>/dev/null | grep -E '\.(ts|tsx)$' || true)
fi

if [ -z "$changed_files" ]; then
  exit 0
fi

# Skip if project doesn't have a type:check script
if [ ! -f "package.json" ] || ! jq -e '.scripts["type:check"]' package.json >/dev/null 2>&1; then
  exit 0
fi

# ── Type check (incremental for speed) ──────────────────────────
# Type checkers (tsc, tsrs) cannot target single files — they need the full project graph.
# --incremental reuses .tsbuildinfo to skip unchanged modules.
output=""
exit_code=0
output=$(bun run type:check 2>&1) || exit_code=$?

if [ $exit_code -ne 0 ]; then
  # ── Filter errors to session-owned files ──────────────────────────
  # The checker runs project-wide, so filter output to only errors in files
  # this session touched. Errors in sibling-session files pass through.
  if [ "$(hook_has_session_tracking 2>/dev/null && echo true || echo false)" = true ] && [ -n "$changed_files" ]; then
    _session_errors=$(hook_filter_errors_to_session "$output" "$changed_files")
    if [ -z "$_session_errors" ]; then
      # All errors are in files OTHER sessions touched — allow through
      echo "{\"decision\":\"allow\",\"reason\":\"Type errors exist but none in session files. Allow.\"}"
      echo "typecheck FAIL (other session)" > "$_hook_session_dir/last-stop" 2>/dev/null || true
      exit 0
    fi
    # Show only this session's errors
    truncated=$(echo "$_session_errors" | head -30)
  else
    truncated=$(echo "$output" | head -30)
  fi

  # ── Baseline comparison (second filter layer) ────────────────────
  _baseline="$_hook_session_dir/typecheck-baseline"
  if [ -f "$_baseline" ]; then
    _current_errors=$(echo "$output" | grep -E '^.+\.(ts|tsx)\([0-9]+,' | sort)
    _new_errors=$(echo "$_current_errors" | comm -23 - "$_baseline" 2>/dev/null || echo "$_current_errors")

    # Apply session-file filter to new errors too
    if [ "$(hook_has_session_tracking 2>/dev/null && echo true || echo false)" = true ] && [ -n "$changed_files" ]; then
      _new_errors=$(hook_filter_errors_to_session "$_new_errors" "$changed_files")
    fi

    if [ -z "$_new_errors" ]; then
      _error_count=$(echo "$_current_errors" | wc -l | tr -d ' ')
      echo "{\"decision\":\"allow\",\"reason\":\"$_error_count pre-existing type error(s). Allow.\"}"
      echo "typecheck FAIL (pre-existing only)" > "$_hook_session_dir/last-stop" 2>/dev/null || true
      exit 0
    fi

    truncated=$(echo "$_new_errors" | head -20)
    _new_count=$(echo "$_new_errors" | wc -l | tr -d ' ')
    hook_stop_finding "$(printf "Type errors (%s new):\n%s" "$_new_count" "$truncated")"
    echo "typecheck FAIL (new errors)" > "$_hook_session_dir/last-stop" 2>/dev/null || true
  fi

  # ── Fallback: no baseline available ──────────────────────────────
  if [ -z "${_new_errors+x}" ]; then
    # Only report if we didn't already handle via baseline comparison
    hook_stop_finding "$(printf "Type errors:\n%s" "$truncated")"
    echo "typecheck FAIL" > "$_hook_session_dir/last-stop" 2>/dev/null || true
  fi
fi

# ── Related tests (only tests affected by session's changed files) ──
repo_root=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
test_output=""
test_exit=0
test_output=$(hook_run_related_tests "$repo_root" "$changed_files" 2>&1) || test_exit=$?

if [ "$test_exit" -ne 0 ]; then
  truncated=$(echo "$test_output" | tail -20)
  hook_stop_finding "$(printf "Related tests fail (exit %s):\n%s" "$test_exit" "${truncated:-No diagnostics were emitted.}")"
  echo "typecheck PASS, tests FAIL" > "$_hook_session_dir/last-stop" 2>/dev/null || true
  hook_stop_save_test_results "FAIL" "$test_output"
else
  echo "typecheck PASS, tests PASS" > "$_hook_session_dir/last-stop" 2>/dev/null || true
  hook_stop_save_test_results "PASS" "$test_output"
fi

hook_stop_enforce

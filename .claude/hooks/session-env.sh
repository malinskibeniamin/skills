#!/bin/bash
set -euo pipefail

# Guard: CLAUDE_ENV_FILE may not exist during /clear-triggered SessionStart
CLAUDE_ENV_FILE="${CLAUDE_ENV_FILE:-}"
_input=$(cat 2>/dev/null || echo '{}')
_input_model=$(printf '%s' "$_input" | jq -r '.model // empty' 2>/dev/null || true)
_input_session=$(printf '%s' "$_input" | jq -r '.session_id // empty' 2>/dev/null || true)

# ── Frontend project detection ───────────────────────────────────
# These skills are for React/TypeScript frontend projects.
# Warn if installed in the wrong directory (backend, Go, root of monorepo).

# A hook's stdout is parsed as ONE JSON object — stacked objects arrive as
# raw text. Accumulate context lines and emit a single combined payload at
# the end of this script.
_ctx=""

# The skills repo itself (hook authoring, not a frontend app) is exempt. Match
# its plugin manifest: worktrees and workspaces are rarely named "skills".
_is_skills_repo=0
if grep -qE '"name": *"frontend-skills"' "$(git rev-parse --show-toplevel 2>/dev/null)/.claude-plugin/plugin.json" 2>/dev/null; then
  _is_skills_repo=1
fi
if [ ! -f "package.json" ] && [ "$_is_skills_repo" = "0" ]; then
  _ctx="WARNING: No package.json. Skills need React+TS frontend. Monorepo? Install in app dir (apps/web-ui/)."
fi

_is_frontend=1
if [ -f "package.json" ] && [ "$_is_skills_repo" = "0" ] && ! grep -qE '"react"|"react-dom"' package.json 2>/dev/null; then
  _is_frontend=0
  _ctx="${_ctx:+$_ctx }No React in ./package.json (DISABLE_FRONTEND_HOOKS=1): frontend hooks check only files under a package.json that declares react."
fi

# Set environment variables for LLM-friendly defaults
if [ -n "$CLAUDE_ENV_FILE" ]; then
  _test_runner="vitest"
  _test_script=$(jq -r '.scripts.test // empty' package.json 2>/dev/null || true)
  case "$_test_script" in
    *rstest*) _test_runner="rstest" ;;
    *vitest*) _test_runner="vitest" ;;
    *)
      if jq -e '[.scripts[]? | select(contains("rstest"))] | length > 0' package.json >/dev/null 2>&1; then
        _test_runner="rstest"
      else
        for _config in ./rstest.config.*; do
          [ -f "$_config" ] && _test_runner="rstest" && break
        done
      fi
      ;;
  esac
  echo "export PKG_MANAGER=bun" >> "$CLAUDE_ENV_FILE"
  echo "export LINTER=biome" >> "$CLAUDE_ENV_FILE"
  echo "export TEST_RUNNER=$_test_runner" >> "$CLAUDE_ENV_FILE"

  # Prevent OOM on large test suites, builds, and type checks
  echo "export NODE_OPTIONS=--max-old-space-size=8192" >> "$CLAUDE_ENV_FILE"

  # Disable frontend hooks on non-React repos (Go, Python, etc).
  # hook_filter_extensions() early-exits on this flag. Saves ~50ms per
  # Edit/Write across ~42 gated hooks.
  if [ "$_is_frontend" = "0" ]; then
    echo "export DISABLE_FRONTEND_HOOKS=1" >> "$CLAUDE_ENV_FILE"
  fi
fi

# Clean up stale session directories (safe: /tmp/ only, specific prefix).
# Age by the newest file INSIDE each dir, not dir mtime -- appends don't
# bump dir mtime, so -mmin on the dir deleted live sessions that were
# merely quiet for an hour (issue #60 P2). 24h keeps overnight sessions.
if [ "${HOOK_SESSION_SWEEP_DISABLED:-0}" != "1" ]; then
  "$(dirname "$0")/session-state-sweep.sh" 2>/dev/null || true
fi

# ── Session directory for state tracking ──────────────────────────
# Deterministic fallback when CLAUDE_SESSION_ID/CODEX_SESSION_ID unset:
# hash the worktree root + PID. Prevents two terminals on sibling
# worktrees from pooling into one /tmp dir after PID wrap.
if [ -n "${CLAUDE_SESSION_ID:-}" ]; then
  _session_id="$CLAUDE_SESSION_ID"
elif [ -n "${CODEX_SESSION_ID:-}" ]; then
  _session_id="$CODEX_SESSION_ID"
elif [ -n "$_input_session" ]; then
  _session_id="$_input_session"
else
  _wt_fallback=$(git rev-parse --show-toplevel 2>/dev/null || echo "/tmp")
  if command -v md5 >/dev/null 2>&1; then
    _wt_hash=$(printf '%s' "$_wt_fallback" | md5 2>/dev/null || echo "nohash")
  elif command -v md5sum >/dev/null 2>&1; then
    _wt_hash=$(printf '%s' "$_wt_fallback" | md5sum 2>/dev/null | cut -d' ' -f1 || echo "nohash")
  else
    _wt_hash="nohash"
  fi
  _session_id="wt-${_wt_hash}-$$"
fi
_session_dir="/tmp/hook-session-${_session_id}"
mkdir -p "$_session_dir" 2>/dev/null || true
if [ -n "$_input_model" ]; then
  printf '%s\n' "$_input_model" > "$_session_dir/current-model" 2>/dev/null || true
fi
case "$_input_model" in
  claude-fable-5-2|gemini-4-*|*neon*|*carbon*|*hydrogen*)
    source "$(dirname "$0")/../../shared/model-prompting.sh"
    _ctx="${_ctx:+$_ctx
}$(harness_model_prompting_context "$_input_model")"
    ;;
esac

# ── Bind session to current worktree + branch ─────────────────────
# Every hook asserts against this binding to prevent cross-worktree leakage
# when two Claude Code terminals share a CLAUDE_SESSION_ID by accident.
_current_root=$(git rev-parse --show-toplevel 2>/dev/null || echo "")
if [ -n "$_current_root" ]; then
  _current_root=$(cd "$_current_root" 2>/dev/null && pwd -P 2>/dev/null || echo "$_current_root")
  echo "$_current_root" > "$_session_dir/bound-worktree" 2>/dev/null || true
  git branch --show-current > "$_session_dir/bound-branch" 2>/dev/null || true
  git rev-parse HEAD > "$_session_dir/session-start-head" 2>/dev/null || true
fi

# ── /mux session-hint: pre-bind for worktrees spawned via /mux ────
# /mux writes .claude/session-hint with key=value lines. Read +
# export as MUX_* env vars; leave the file in place as breadcrumb.
if [ -f ".claude/session-hint" ]; then
  while IFS='=' read -r _k _v; do
    case "$_k" in
      worktree|branch|base|spawned_at) export "MUX_$(printf '%s' "$_k" | tr '[:lower:]' '[:upper:]')=$_v" ;;
    esac
  done < .claude/session-hint
fi

# ── Capture dirty-files baseline (which files are already uncommitted) ──
# Used by Stop hooks to exclude files dirty before this session started.
{
  git diff --name-only HEAD 2>/dev/null
  git ls-files --others --exclude-standard 2>/dev/null
} | sort -u > "$_session_dir/dirty-files-baseline" || touch "$_session_dir/dirty-files-baseline"

# ── Register FileChanged watches for pattern-shaped filenames ─────
# FileChanged matchers are literal filenames only (no globs). Static names
# (biome.jsonc, package.json, ...) are matched in settings; dynamic names
# (*.proto, tsconfig.*.json, vitest.config.*, rstest.config.*) are discovered here and
# registered via the SessionStart watchPaths output field. Capped at 200 —
# the overflow is reported in context, never silently dropped.
_watch_paths="[]"
if command -v jq >/dev/null 2>&1; then
  # watchPaths requires ABSOLUTE paths; discovery is shared with
  # cwd-changed.sh (which re-registers after /cd) via this helper.
  _watch_found=$("$(dirname "$0")/discover-watch-paths.sh" "$PWD" 2>/dev/null || true)
  if [ -n "$_watch_found" ]; then
    _watch_count=$(printf '%s\n' "$_watch_found" | wc -l | tr -d ' ')
    if [ "$_watch_count" -gt 200 ]; then
      _watch_found=$(printf '%s\n' "$_watch_found" | head -200)
      _ctx="${_ctx:+$_ctx
}[watch] 200-file FileChanged watch cap hit; some schema/config files unwatched."
    fi
    _watch_paths=$(printf '%s\n' "$_watch_found" | jq -R . | jq -s -c .)
  fi
fi

# Route setup in the installed harness; startup itself stays local/read-only.
if [ -n "$_current_root" ]; then
  _harness_root=$(cd "$(dirname "$0")/../.." && pwd -P)
  _ctx="${_ctx:+$_ctx
}[harness-setup] Automatically set up local review safeguards during authorized delivery. Follow $_harness_root/shared/delivery-workflow.md#automatic-pr-maintenance for owned-PR upkeep; PR/draft endpoints load $_harness_root/pr-approval-loop/SKILL.md for actual final-HEAD approval, feedback/CI/base completion and human queue handoff. Preserve hosted policy unless the owner explicitly requests changes: read $_harness_root/shared/review-enforcement.md (Automatic setup). Preserve read-only/local-only and narrower endpoints; startup alone authorizes no hosted writes."
  # Reconcile unfinished work after context loss, not on fresh starts or clears.
  case "$(printf '%s' "$_input" | jq -r '.source // empty' 2>/dev/null)" in
    resume|compact)
      _catch_up="$_harness_root/tstack-skills/catch-up/SKILL.md"
      if [ -f "$_catch_up" ] && [ ! -e "$_session_dir/task-completed" ]; then
        _ctx="$_ctx
[TASK-ROUTE] Before continuing unfinished work, use $_catch_up once for read-only context. Keep the original scope."
      fi
      ;;
  esac
fi

# ── Capture typecheck baseline (opt-in, background) ──────────────
# Used by typecheck-stop.sh to distinguish pre-existing errors from
# errors introduced by this session. Default off: SessionStart must not
# launch work that can outlive an ordinary turn. Opt in explicitly for
# long implementation sessions.
if [ "${CAPTURE_TYPECHECK_BASELINE:-0}" = "1" ] \
  && [ -f "package.json" ] \
  && jq -e '.scripts["type:check"]' package.json >/dev/null 2>&1; then
  (bun run type:check 2>&1 | grep -E '^.+\.(ts|tsx)\([0-9]+,' | sort > "$_session_dir/typecheck-baseline" 2>/dev/null || touch "$_session_dir/typecheck-baseline") &
fi

# ── Capture test timing baseline (opt-in; expensive) ─────────────
# Used by test-perf-stop.sh to detect test performance changes.
# Full vitest run is heavy (10s–2min depending on suite) — default OFF.
# Opt in with CAPTURE_TEST_BASELINE=1 for sessions that will edit tests.
# ── Single combined SessionStart payload ─────────────────────────
# One JSON object on stdout: additionalContext (accumulated above) +
# watchPaths (FileChanged registrations). Emitting them separately would
# reach Claude as raw text, not parsed output.
if command -v jq >/dev/null 2>&1 && { [ -n "$_ctx" ] || [ "$_watch_paths" != "[]" ]; }; then
  jq -cn --arg ctx "$_ctx" --argjson wp "$_watch_paths" '
    {hookSpecificOutput:
      ({hookEventName: "SessionStart"}
       | (if $ctx != "" then . + {additionalContext: $ctx} else . end)
       + (if ($wp | length) > 0 then {watchPaths: $wp} else {} end))}' 2>/dev/null || true
fi

if [ "${CAPTURE_TEST_BASELINE:-0}" = "1" ]; then
  _vitest_configs=$(find . -maxdepth 1 -name 'vitest.config.*' 2>/dev/null | head -5)
  if [ -n "$_vitest_configs" ] && command -v jq >/dev/null 2>&1; then
    (
      : > "$_session_dir/test-timing-baseline.tsv"
      for cfg in $_vitest_configs; do
        bun vitest --run --reporter=json --config "$cfg" 2>/dev/null \
          | jq -r '.testResults[]?.assertionResults[]? | [.fullName, (.duration // 0 | tostring)] | @tsv' \
          >> "$_session_dir/test-timing-baseline.tsv" 2>/dev/null || true
      done
    ) &
  fi
fi

exit 0

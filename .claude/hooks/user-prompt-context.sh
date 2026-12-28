#!/bin/bash
set -euo pipefail
trap 'exit 0' ERR

# UserPromptSubmit hook: inject project state on the first prompt and when it changes.
# Target: <200ms total. Claude starts each response knowing the project state
# without wasting tool calls on git status, file reads, or config checks.
#
# Turn-aware output (prompt-cache optimization):
#   First turn of session:  full dynamic context (config + paths + state)
#   Subsequent turns:       delta only (git state + new violations)
#   Rationale: stable rules/config in CLAUDE.md already; re-injecting per-turn
#   wastes ~150 tok/turn. First-turn injection + CLAUDE.md covers cache-miss path.
#
# Levels (PROMPT_CONTEXT_LEVEL env var):
#   minimal  — git state only (~80ms)
#   standard — git + scripts + violations + config + rules (~120ms, default)
#   full     — standard + paths + UI inventory + route tree + proto version (~170ms)

input=$(cat)
hook_event=$(echo "$input" | jq -r '.hook_event_name // empty')

if [ "$hook_event" != "UserPromptSubmit" ]; then
  exit 0
fi

level="${PROMPT_CONTEXT_LEVEL:-standard}"
context=""

# ── First-turn marker ────────────────────────────────────────────
# On first UserPromptSubmit of session: emit full dynamic context.
# Subsequent turns: emit only dynamic state (git, violations).
# CLAUDE.md owns stable rules; this hook adds only environment-derived state.

# Session state needs a stable id: env first, Codex stdin second. With
# neither, every hook run has a fresh PID, so a bare $$ dir can never be
# shared across invocations and can collide after PID wrap -- skip.
_hook_sid="${CLAUDE_SESSION_ID:-${CODEX_SESSION_ID:-}}"
[ -z "$_hook_sid" ] && _hook_sid=$(echo "$input" | jq -r '.session_id // empty' 2>/dev/null || true)
[ -z "$_hook_sid" ] && exit 0
_session_dir="/tmp/hook-session-${_hook_sid}"
mkdir -p "$_session_dir" 2>/dev/null || true

# A new user prompt ends any consecutive Stop-block streak — reset the
# budget hook_stop_block tracks against CLAUDE_CODE_STOP_HOOK_BLOCK_CAP.
rm -f "$_session_dir/stop-block-count" "$_session_dir/stop-block-marker" 2>/dev/null || true

_first_turn_marker="$_session_dir/first-turn-done"
_is_first_turn=0
if [ ! -f "$_first_turn_marker" ]; then
  _is_first_turn=1
  touch "$_first_turn_marker" 2>/dev/null || true
fi

# ── Git state (~80ms) ───────────────────────────────────────────

branch=$(git branch --show-current 2>/dev/null || echo "detached")
dirty=$(git diff --stat HEAD 2>/dev/null | tail -1 || echo "clean")
last_commit=$(git log --oneline -1 2>/dev/null || echo "no commits")
ahead_behind=$(git rev-list --left-right --count HEAD...@{upstream} 2>/dev/null | awk '{if(NF>=2) print "ahead:"$1" behind:"$2}' 2>/dev/null || echo "")

vfile="$_session_dir/violations"
violation_state=""
if [ -f "$vfile" ] && [ -s "$vfile" ]; then
  total=$(wc -l < "$vfile" | tr -d ' ')
  summary=$(sort "$vfile" | uniq -c | sort -rn | head -5 | awk '{print $1"x "$2}' | paste -sd ", " -)
  violation_state="Violations ($total): $summary"
fi

branch_contract=""
if [ -f "BRANCH.md" ]; then
  branch_contract="BRANCH.md"
else
  _repo_top=$(git rev-parse --show-toplevel 2>/dev/null || true)
  if [ -n "$_repo_top" ] && [ -f "$_repo_top/BRANCH.md" ]; then
    branch_contract="$_repo_top/BRANCH.md"
  fi
fi

state_raw="$branch|$dirty|$last_commit|$ahead_behind|$violation_state|$branch_contract"
state_hash=$(printf '%s' "$state_raw" | cksum | awk '{print $1":"$2}')
state_file="$_session_dir/last-prompt-state"
if [ "$_is_first_turn" != "1" ] && [ -f "$state_file" ] \
  && [ "$(cat "$state_file" 2>/dev/null)" = "$state_hash" ]; then
  exit 0
fi
printf '%s\n' "$state_hash" > "$state_file" 2>/dev/null || true

context="Branch: $branch"
[ -n "$dirty" ] && context="$context | $dirty"
[ -n "$ahead_behind" ] && context="$context | $ahead_behind"
context="$context\nLast commit: $last_commit"
[ -n "$violation_state" ] && context="$context\n$violation_state"
[ -n "$branch_contract" ] && context="$context\nBranch contract: $branch_contract -- read invariants, priority order, settled decisions, and dead ends; update Status/Decisions/Dead ends with changes"

# ── Standard+ sections — FIRST TURN ONLY ────────────────────────

if [ "$_is_first_turn" = "1" ] && { [ "$level" = "standard" ] || [ "$level" = "full" ]; }; then

  # ── Package.json scripts (~30ms) ───────────────────────────────

  if [ -f "package.json" ]; then
    scripts=$(jq -r '.scripts // {} | keys[]' package.json 2>/dev/null | paste -sd ", " - || echo "")
    [ -n "$scripts" ] && context="$context\nScripts: $scripts"
  fi

  # ── Active config (~5ms) ───────────────────────────────────────

  config=""
  [ "${REACT_COMPILER_MODE:-}" ] && config="$config compiler=$REACT_COMPILER_MODE"
  [ "${ISSUE_TRACKER:-}" ] && config="$config tracker=$ISSUE_TRACKER"
  [ "${HOOKS_FAIL_CLOSED:-}" = "1" ] && config="$config fail-closed=on"
  [ -n "$config" ] && context="$context\nConfig:$config"
fi

# ── Full level sections — FIRST TURN ONLY ───────────────────────

if [ "$_is_first_turn" = "1" ] && [ "$level" = "full" ]; then

  # ── tsconfig path aliases (~8ms) ───────────────────────────────

  if [ -f "tsconfig.json" ]; then
    paths=$(jq -r '.compilerOptions.paths // {} | to_entries[] | "\(.key)=\(.value[0])"' tsconfig.json 2>/dev/null | paste -sd " " - || echo "")
    [ -n "$paths" ] && context="$context\nPaths: $paths"
  fi

  # ── UI component inventory (~5ms) ──────────────────────────────

  ui_dir=""
  [ -d "src/components/ui" ] && ui_dir="src/components/ui"
  [ -d "components/ui" ] && ui_dir="components/ui"

  if [ -n "$ui_dir" ]; then
    components=$(ls "$ui_dir"/*.tsx 2>/dev/null | xargs -I{} basename {} .tsx | paste -sd "," - || echo "")
    [ -n "$components" ] && context="$context\nUI: $components"
  fi

  # ── Route tree (~10ms) ─────────────────────────────────────────

  routes_dir=""
  [ -d "src/routes" ] && routes_dir="src/routes"
  [ -d "app/routes" ] && routes_dir="app/routes"

  if [ -n "$routes_dir" ]; then
    routes=$(find "$routes_dir" -name '*.tsx' -o -name '*.ts' 2>/dev/null | sed "s|$routes_dir/||" | grep -v '__' | sort | head -15 | paste -sd "," - || echo "")
    [ -n "$routes" ] && context="$context\nRoutes: $routes"
  fi

  # ── Protobuf version (~3ms) ────────────────────────────────────

  if [ -f "package.json" ]; then
    proto_v=$(grep -oE '"@bufbuild/protobuf":\s*"[\^~]?([0-9]+)' package.json 2>/dev/null | grep -oE '[0-9]+$' || echo "")
    [ -n "$proto_v" ] && context="$context\nProto: v$proto_v"
  fi

  # ── Last Stop hook outcome (~2ms) ──────────────────────────────

  stop_file="$_session_dir/last-stop"
  if [ -f "$stop_file" ]; then
    stop_result=$(cat "$stop_file" 2>/dev/null | head -1)
    [ -n "$stop_result" ] && context="$context\nLast stop: $stop_result"
  fi
fi

# ── Output ───────────────────────────────────────────────────────

if [ -n "$context" ]; then
  escaped=$(printf '%s' "$context" | jq -Rs . 2>/dev/null) || exit 0
  echo "{\"hookSpecificOutput\":{\"hookEventName\":\"UserPromptSubmit\",\"additionalContext\":$escaped}}"
fi

exit 0

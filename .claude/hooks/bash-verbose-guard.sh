#!/bin/bash
set -eo pipefail

# PreToolUse Bash: warn (never deny) on commands that blow up token cost.
# Complements llm-truncate.sh (post-output cap). This fires pre-execution
# so the model sees the nudge before it pays the cost.
#
# Every nudge also logs to ~/.claude/hook-metrics/bash-drains.jsonl via
# _hook_log_bash_drain so we can measure fire rate against baseline.

_shim="$(dirname "$0")/source-hook-lib.sh"; if [ -f "$_shim" ]; then . "$_shim" 2>/dev/null || true; fi
hook_parse_bash

nudge=""

_fire() {
  # $1 = drain_type, $2 = nudge text appended to $nudge
  local dtype="$1" text="$2"
  nudge="$nudge | $text"
  if command -v _hook_log_bash_drain >/dev/null 2>&1; then
    _hook_log_bash_drain "$dtype"
  fi
}

# NOTE: nudge-find, nudge-git-log, nudge-cat-artifact, nudge-grep-root removed
# 2026-04-27 — duplicates of CLAUDE.md "Bash Discipline" section. Model honors
# the rule from CLAUDE.md context; per-call advisory was paying tokens for
# behaviour the model already exhibited. Kept rules below are non-obvious or
# repo-specific (not in CLAUDE.md). Re-add via git history if /hook-audit
# shows regression in catch rate.

# git commit without --quiet when lefthook/husky present
# Lefthook/Ultracite pre-commit output (~26k chars per commit) is the #1
# measured bash drain. --quiet suppresses the hook output without
# disabling the hook itself.
if echo "$command" | grep -qE '\bgit +commit\b' && \
   ! echo "$command" | grep -qE '(\-\-quiet|\s-q\b)'; then
  _repo_root=$(git rev-parse --show-toplevel 2>/dev/null || echo "")
  if [ -n "$_repo_root" ] && \
     { [ -f "$_repo_root/lefthook.yml" ] || [ -f "$_repo_root/lefthook.yaml" ] || [ -d "$_repo_root/.husky" ]; }; then
    _fire "nudge-git-commit" "Prefer git commit --quiet; keep hooks enabled and inspect failures."
  fi
fi

# gh with --json but no --jq / pipe filter
# Measured: gh pr view/api with --json and no filter averaged 6.7k chars,
# 3 calls hit the 30k output cap on the same PR in the sample.
if echo "$command" | grep -qE '\bgh +(pr +view|api|pr +list|issue +view|run +view|repo +view)\b' && \
   echo "$command" | grep -qE '\-\-json\b' && \
   ! echo "$command" | grep -qE '(\-\-jq\b|\| *jq\b|\| *head\b|\| *wc\b|\| *tail\b)'; then
  _fire "nudge-gh-jq" "Select needed fields with --jq instead of the full response."
fi

# Repeating live reads or checks after changes is valid verification.
[ -z "$nudge" ] && exit 0

echo "{\"hookSpecificOutput\":{\"hookEventName\":\"PreToolUse\",\"additionalContext\":\"[bash-verbose]$nudge\"}}"
exit 0

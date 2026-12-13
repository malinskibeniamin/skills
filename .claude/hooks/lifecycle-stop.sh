#!/bin/bash
set -eo pipefail

input=$(cat)

# Stop hook: enforce the delivery endpoint resolved from the user's request.
# Ordinary action work defaults to push; explicit local/no-delivery intent stops locally.
#
# Lifecycle gates (sequential):
#   commit → commit, stop
#   push   → commit + push, stop
#   pr/ship → verify + commit + push + PR; author skill owns maintenance continuation
#   All pass → allow finish

source "$(dirname "$0")/../../shared/hook-lib.sh" 2>/dev/null || true
_hook_input="$input"
hook_adopt_stdin_session

# ── Quick exits (most sessions hit one of these) ────────────────

endpoint=$(cat "$_hook_session_dir/task-endpoint" 2>/dev/null | tr -d '[:space:]')
case "$endpoint" in
  commit|push|pr|ship) ;;
  *) exit 0 ;;
esac

# A real blocker or reserved decision may end an incomplete turn. A corrected
# Stop event still owes delivery; stop_hook_active alone is not proof of it.
last_line=$(printf '%s' "$input" | jq -r '.last_assistant_message // empty' 2>/dev/null \
  | awk 'NF { line=$0 } END { print line }' || true)
case "$last_line" in
  "🔴 blocked — "*|"🟡 awaiting decision — "*) exit 0 ;;
esac

# Missing delivery is a hard completion failure, not a soft quality reminder.
# The explicit incomplete statuses above remain the escape for real blockers.
HOOK_STOP_BLOCK_CAP_GUARD=0

branch=$(git branch --show-current 2>/dev/null || true)
case "$branch" in
  main|master|develop|"")
    hook_stop_block "Requested '$endpoint' endpoint cannot finish on the default or detached branch. Create or switch to the intended feature branch, then retry."
    ;;
esac

# ── Step 0: Uncommitted changes → commit ───────────────────────
# Include pre-existing dirty files touched/adopted by this session; untouched
# unrelated work stays outside delivery. Resolve mixed ownership before staging.
_session_dirty=$(hook_session_changed_files "" true)
if [ -n "$_session_dirty" ]; then
  _dirty_count=$(echo "$_session_dirty" | wc -l | tr -d ' ')
  if ! hook_has_session_tracking; then
    hook_stop_block "${_dirty_count} uncommitted file(s) without ownership tracking. Identify and commit only the requested scope; preserve unrelated work. If ownership is unclear, report the reserved decision instead of completion."
  fi
  hook_stop_block "${_dirty_count} uncommitted file(s) touched by this session, including adopted work. Inspect ownership, commit only the requested scope, then retry; preserve unrelated hunks."
fi

if [ "$endpoint" = "commit" ]; then
  exit 0
fi

# Need a remote to push to
if ! git remote get-url origin &>/dev/null 2>&1; then
  hook_stop_block "Requested '$endpoint' endpoint needs an origin remote. Configure or identify the intended remote, then retry."
fi

# ── Step 1: Unpushed commits → push ─────────────────────────────

unpushed=""
if git rev-parse --verify "origin/$branch" &>/dev/null 2>&1; then
  _divergence=$(git rev-list --left-right --count "origin/$branch...HEAD" 2>/dev/null || true)
  _remote_only=$(printf '%s' "$_divergence" | awk '{print $1}')
  _local_only=$(printf '%s' "$_divergence" | awk '{print $2}')
  if [ "${_remote_only:-0}" -gt 0 ] && [ "${_local_only:-0}" -gt 0 ]; then
    hook_stop_block "Branch '$branch' diverged: ahead $_local_only, behind $_remote_only. For current user-owned rewritten history, run: git push --force-with-lease origin $branch — then retry. If remote commits may be foreign or concurrent, reconcile instead of overwriting them."
  fi
  unpushed=$(git log "origin/$branch..HEAD" --oneline 2>/dev/null || true)
else
  # Branch never pushed — all commits since default branch are unpushed
  for base in origin/main origin/master; do
    if git rev-parse --verify "$base" &>/dev/null 2>&1; then
      unpushed=$(git log --oneline "$base..HEAD" 2>/dev/null || true)
      break
    fi
  done
fi

if [ -n "$unpushed" ]; then
  _count=$(echo "$unpushed" | wc -l | tr -d ' ')
  hook_stop_block "${_count} unpushed on '$branch'. Run: git push -u origin $branch — then retry."
fi

# Cached origin refs can survive a failed push or remote branch deletion.
# Confirm the actual remote head before treating delivery as complete.
remote_status=0
remote_ref=$(git ls-remote --exit-code origin "refs/heads/$branch" 2>/dev/null) \
  || remote_status=$?
case "$remote_status" in
  0) ;;
  2)
    hook_stop_block "Branch '$branch' is not published. Run: git push -u origin $branch — then retry."
    ;;
  *)
    hook_stop_block "Cannot verify origin for '$branch'. Resolve remote access and retry, or report the external blocker with 🔴 blocked —; do not claim delivery complete."
    ;;
esac
remote_head=$(printf '%s' "$remote_ref" | awk '{print $1}')
if [ "$remote_head" != "$(git rev-parse HEAD)" ]; then
  hook_stop_block "Remote head for '$branch' does not match HEAD. Fetch and reconcile the current feature branch, then push the requested scope and retry. Preserve foreign or concurrent remote commits."
fi

if [ "$endpoint" = "push" ]; then
  exit 0
fi

# Need gh CLI for PR/CI operations
if ! command -v gh &>/dev/null; then
  hook_stop_block "Requested '$endpoint' endpoint needs the authenticated gh CLI. Install or authenticate gh, then retry."
fi

# Read identity and body in one snapshot. A failed lookup is not permission to
# create a duplicate, and the first result may be another stack or fork.
if ! prs=$(gh pr list --state open --head "$branch" --limit 2 --json headRefOid,body 2>/dev/null) \
  || ! count=$(jq -er 'select(type == "array") | length' <<< "$prs"); then
  hook_stop_block "Cannot read open PRs for '$branch'. Restore access and verify the existing PR; do not create a replacement."
fi
if [ "$count" = 0 ]; then
  hook_stop_block "No open PR for '$branch'. Confirm repo, base and scope. Create the requested draft or ready PR with evidence via pr/SKILL.md#body-template only if authorized; never replace a closed PR implicitly."
elif [ "$count" != 1 ]; then
  hook_stop_block "Multiple open PRs for '$branch'. Verify the intended repository, head and base before reporting delivery."
elif ! jq -e --arg head "$remote_head" '.[0].headRefOid == $head' <<< "$prs" >/dev/null; then
  hook_stop_block "Hosted PR for '$branch' does not match the verified origin HEAD. Recheck the target and refresh stale evidence; do not create a replacement."
fi

# ── Step 3: Hosted visual explanation or explicit scoped exception ───────────
# Read back the published body: a local capture or a pre-publication reminder is
# not evidence the reviewer can see. This checks presence, not semantic quality.
if ! pr_body=$(jq -er '.[0].body | select(type == "string")' <<< "$prs"); then
  hook_stop_block "Cannot read PR body to verify visual evidence. Restore access and retry, or report the external blocker."
fi
if ! visual_result=$(printf '%s' "$pr_body" | python3 "$(dirname "$0")/../../scripts/pr-visual-evidence.py" 2>&1); then
  hook_stop_block "$visual_result"
fi

# This hook checks publication, the per-PR UI packaging declaration and visual-evidence presence. The author owns upkeep and
# native wake registration; publication alone is not production readiness.
# Hosted merge policy and merge authorization remain separate from delivery.
exit 0

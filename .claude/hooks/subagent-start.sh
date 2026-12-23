#!/bin/bash
# SubagentStart hook — injects session context into all subagents.
# Provides: touched files, dirty baseline, branch/PR info, review guidance paths.
# Cannot block subagent creation (SubagentStart limitation) — context injection only.

set -euo pipefail
trap 'exit 0' ERR

# ── Parse stdin ──────────────────────────────────────────────────
input=$(cat)
agent_type=$(echo "$input" | jq -r '.agent_type // empty')
agent_id=$(echo "$input" | jq -r '.agent_id // empty')
session_id=$(echo "$input" | jq -r '.session_id // empty')

# ── Session state ────────────────────────────────────────────────
session_dir="/tmp/hook-session-${session_id:-${CLAUDE_SESSION_ID:-$$}}"
context_parts=()

# ── Active-agent registry ────────────────────────────────────────
if [ -n "$agent_id" ]; then
  safe_agent_id=$(printf '%s' "$agent_id" | tr -cd '[:alnum:]_.-')
  if [ -n "$safe_agent_id" ]; then
    mkdir -p "$session_dir/active-subagents" 2>/dev/null || true
    printf '%s\n' "${agent_type:-unknown}" > "$session_dir/active-subagents/$safe_agent_id" 2>/dev/null || true
  fi
fi

# ── Touched files ────────────────────────────────────────────────
touched_file="$session_dir/session-touched-files"
if [ -f "$touched_file" ] && [ -s "$touched_file" ]; then
  touched_list=$(sort -u "$touched_file" | head -50)
  context_parts+=("## Session-Touched Files\nThese files were modified in this session:\n\`\`\`\n${touched_list}\n\`\`\`")
fi

# ── Dirty baseline ──────────────────────────────────────────────
baseline_file="$session_dir/dirty-files-baseline"
if [ -f "$baseline_file" ] && [ -s "$baseline_file" ]; then
  baseline_list=$(cat "$baseline_file" | head -50)
  context_parts+=("## Pre-Existing Changes (Dirty Baseline)\nThese files were already modified before this session started. A dirty filename is not defect provenance. Compare the cited behavior with the supplied baseline; mark \`pre_existing: true\` only when the defect itself predates this change. New defects in these files remain in scope:\n\`\`\`\n${baseline_list}\n\`\`\`")
fi

# ── Branch/PR context ────────────────────────────────────────────
branch=$(git branch --show-current 2>/dev/null || echo "unknown")
pr_number=""
if command -v gh >/dev/null 2>&1; then
  pr_number=$(gh pr view --json number -q '.number' 2>/dev/null || echo "")
fi

branch_context="## Branch Context\n- Branch: \`${branch}\`"
if [ -n "$pr_number" ]; then
  branch_context="${branch_context}\n- PR: #${pr_number}"
fi
context_parts+=("$branch_context")

# ── Reviewer-specific context ────────────────────────────────────
harness_root=$(cd "$(dirname "$0")/../.." && pwd)
source "$harness_root/shared/model-prompting.sh"
# Explore and other host agents can use a different model from their parent.
# Give the conditional reference without claiming they inherited its model.
context_parts+=("$(harness_model_prompting_context)")
case "$agent_type" in
  self-reviewer|code-reviewer|adversarial-reviewer|interface-reviewer|integration-reviewer|runtime-reviewer|contracts-data-reviewer|performance-reviewer)
    context_parts+=("## Review Output Format\nYou MUST output findings as structured JSON per \`${harness_root}/agents/references/findings-schema.md\`. Read that file for the exact format. Start from the hypothesis that the change is wrong. Completed reviews require concrete falsification challenges, actual observations and dispositions; unresolved checks are NEEDS_CHANGES. A clean result is valid when evidence refutes the hypotheses.")
    context_parts+=("## Specialist Review Routing\nWhen this review proceeds, read \`${harness_root}/shared/change-evidence.md\` and load applicable specialist guidance, including protobuf schema, generation and consumer contracts. Review inline unless delegation was explicitly authorized; loading guidance grants no additional execution or publication permission.")
    ;;
esac

# ── Emit context ─────────────────────────────────────────────────
if [ ${#context_parts[@]} -gt 0 ]; then
  combined=$(printf '%b\n\n' "${context_parts[@]}")
  # Escape for JSON
  escaped=$(echo "$combined" | jq -Rs . 2>/dev/null) || exit 0
  echo "{\"hookSpecificOutput\":{\"hookEventName\":\"SubagentStart\",\"additionalContext\":${escaped}}}"
fi

exit 0

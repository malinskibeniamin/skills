#!/bin/bash
set -euo pipefail

# Route only. The hosted body check owns enforcement; never echo user content.
payload=$(cat)
tool=$(jq -r '.tool_name // "Bash"' <<< "$payload")
context='Draft or ready: follow pr/SKILL.md#body-template. Lead with the changed route and why. UI: captioned clip, edge cases, matched light/dark finish, before/after and UI packaging. Non-UI: use a diagram for unexplained contracts or explain non-applicability. Verify hosted evidence and flag gaps; never upload private media without authorization.'
case "$tool" in
  mcp__t3_code__pull_request_create|mcp__codex_apps__github_create_pull_request) ;;
  mcp__codex_apps__github_mark_pull_request_ready_for_review|mcp__codex_apps__github_convert_pull_request_to_draft) ;;
  mcp__t3_code__pull_request_update|mcp__codex_apps__github_update_pull_request)
    jq -e '.tool_input | .body != null or .base_branch != null or .ready != null or .state == "open"' <<< "$payload" >/dev/null || exit 0
    ;;
  Bash)
    command=$(jq -r '.tool_input.command // empty' <<< "$payload" | tr -d "\\\\\"'")
    if ! grep -qE '(^|[[:space:];|&/])gh[[:space:]]+((--repo|-R|--hostname)[=[:space:]]+[^[:space:]]+[[:space:]]+)*(pr[[:space:]]+(create|edit|reopen|ready)|stack[[:space:]]+submit)([[:space:];|&]|$)' <<< "$command"; then
      grep -qE '(^|[[:space:];|&/])git[[:space:]]+push([[:space:];|&]|$)' <<< "$command" || exit 0
      context='Push alone never authorizes a PR. On an owned PR, refresh only stale evidence against the full diff (pr/SKILL.md#existing-pr).'
    fi
    ;;
  *) exit 0 ;;
esac

jq -nc --arg context "[pr-evidence] $context" \
  '{hookSpecificOutput:{hookEventName:"PreToolUse",additionalContext:$context}}'

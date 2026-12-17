#!/bin/bash
set -euo pipefail
trap 'exit 0' ERR

# UserPromptSubmit hook: inject DYNAMIC context derived from prompt +
# environment state. Runs alongside user-prompt-context.sh.
# Target: <30ms (keyword grep cascade).
#
# Policy (2026-07 audit): only dynamic endpoint, branch, and PR state belongs here.
# Static rule restatements stay in ambient repository instructions.

input=$(cat)
hook_event=$(echo "$input" | jq -r '.hook_event_name // empty')

if [ "$hook_event" != "UserPromptSubmit" ]; then
  exit 0
fi

# Host setup and hook retries are context, not fresh delivery authorization.
prompt=$(printf '%s' "$input" | jq -r '
  .prompt // empty
  | gsub("(?s)<(system_instruction|hook_prompt)\\b[^>]*>.*?</(system_instruction|hook_prompt)>"; "")
' | awk '
  {
    line=$0
    sub(/^[[:space:]]*/, "", line)
    if (match(line, /^```+|^~~~+/)) {
      marker=substr(line, 1, 1)
      width=RLENGTH
      if (!fence) { fence=marker; fence_width=width; next }
      if (marker == fence && width >= fence_width && substr(line, width+1) ~ /^[[:space:]]*$/) {
        fence=""
        next
      }
    }
    if (!fence && line !~ /^>/) print
  }
' | tr '[:upper:]' '[:lower:]')

if [ -z "$prompt" ]; then
  exit 0
fi

# Normalize only leading public workflow commands, after quoted/setup text is removed.
# Review and research can describe an edit without requesting it.
_work_request=false
prompt=$(printf '%s\n' "$prompt" | sed '/[^[:space:]]/,$!d')
_workflow_line=${prompt%%$'\n'*}
if grep -qE '^[[:space:]]*/(frontend-skills:)?work([[:space:]]|$)' <<< "$_workflow_line"; then
  _work_request=true
  prompt=$(printf '%s\n' "$prompt" | sed -E '1s#^[[:space:]]*/(frontend-skills:)?work([[:space:]]+|$)##')
elif grep -qE '^[[:space:]]*/(frontend-skills:)?(review|(ui-)?research)([[:space:]]|$)' <<< "$_workflow_line"; then
  prompt=$(printf '%s\n' "$prompt" | sed -E '1s#^[[:space:]]*/(frontend-skills:)?(ui-)?(review|research)#\3#')
fi

directives=""

# ── Requested endpoint + turn completion state ──────────────────

_hook_sid="${CLAUDE_SESSION_ID:-${CODEX_SESSION_ID:-}}"
[ -z "$_hook_sid" ] && _hook_sid=$(echo "$input" | jq -r '.session_id // empty' 2>/dev/null || true)
_session_dir=""
if [ -n "$_hook_sid" ]; then
  _session_dir="/tmp/hook-session-${_hook_sid}"
  mkdir -p "$_session_dir" 2>/dev/null || true
  if [ -f "$_session_dir/task-completed" ]; then
    rm -f "$_session_dir/task-endpoint" "$_session_dir/task-completed" \
      "$_session_dir/last-injected-endpoint" 2>/dev/null || true
  fi
fi

_endpoint=""
_negated_pr=false
_negated_push=false
_negated_commit=false
_negated_action=false
_artifact_only=false
_delivery_override=false
_action_verbs='build|implement|fix|debug|refactor|update|change|add|remove|delete|write|wire|integrate|upgrade|migrate|rebase|correct|resolve|address'
_artifact_verbs='answer|explain|plan|review|analy[sz]e|summarize|inspect|audit|evaluate'
_research_verbs='research|compare|recommend'
_request_start='^[[:space:]]*(please[[:space:]]+)?((can|could|would)[[:space:]]+you[[:space:]]+(please[[:space:]]+)?)?'
_decision_question='how|what|which|where|should[[:space:]]+(we|i)'
_handoff='(give me|write|draft|prepare) ((a|the) )?(handoff prompt|prompt for (another|an) agent)'
_pr_request='(make|create|open)[[:space:]]+((a|the)[[:space:]]+)?(new[[:space:]]+|draft[[:space:]]+)?(pr|pull request)'
_delivery_verbs="push|commit|ship|/go|/commit-push-pr|$_pr_request"
_first_line=$(awk 'NF { print; exit }' <<< "$prompt")
grep -qiE '(^|[.!?;][[:space:]]*|please[[:space:]]+)unblock yourself|((do not|don.t|dont|never|stop)[^.;]{0,60}(ask|request)[^.;]{0,60}(permission|approval|prompt)[^.;]{0,100}(commit|push|rebase))' <<< "$prompt" && _delivery_override=true
grep -qiE "(do not|don.t|dont|never|without)[^.;]{0,80}((make|create|open)[[:space:]]+(a[[:space:]]+)?)?(pr|pull request)" <<< "$prompt" && _negated_pr=true
grep -qiE "(do not|don.t|dont|never|without)[^.;]{0,80}push" <<< "$prompt" && _negated_push=true
grep -qiE "(do not|don.t|dont|never|without)[^.;]{0,80}commit" <<< "$prompt" && _negated_commit=true
grep -qiE "(do not|don.t|dont|never|without)[^.;]{0,80}($_action_verbs)" <<< "$prompt" && _negated_action=true
grep -qiE 'unblock yourself[^.;]{0,100}(((do not|don.t|dont|never)[^.;]{0,40}push)|keep[^.;]{0,30}local)' <<< "$prompt" && _delivery_override=false
_compound_action=false
_context_prompt=$prompt
_compound_prompt=$prompt
_example_header='(transcript|report|prompt|instructions|example)[[:space:]]*:'
if [[ $_first_line =~ $_example_header ]]; then
  _compound_prompt=${_first_line%%:*}
fi
_question_request="${_request_start}($_research_verbs|$_decision_question|$_handoff)([[:space:][:punct:]]|$)"
if [[ $_first_line =~ $_question_request ]]; then
  # "How do apps add and remove members?" describes actions, not permission.
  # Only a separate command sets the endpoint. Ignore delivery words in the
  # subject ("Research how to open a PR, then build the dialog").
  _artifact_only=true
  _command="(please[[:space:]]+)?($_action_verbs|$_delivery_verbs|draft (pr|pull request))"
  _boundary=$'[.?!;][[:space:]]+|\n[[:space:]]*'
  _compound="($_boundary)(then[[:space:]]+)?$_command"
  if grep -qiE "${_request_start}($_research_verbs)[[:space:]]" <<< "$_first_line"; then
    _compound="$_compound|,[[:space:]]+then[[:space:]]+$_command"
    # A how-to or paired labels can describe a sequence ("commit and push").
    # In that case require a direct follow-up such as "then implement ours".
    _join='(and|then)'
    _directed="(build|implement|($_action_verbs) (ours?|it|the best)|$_pr_request)"
    if grep -qiE "(^|[[:space:]])(how to |prompt|instructions|($_action_verbs|$_delivery_verbs) and )" <<< "$_first_line"; then
      _join='then'
      _directed='(build|implement) (ours?|it)'
    fi
    _compound="$_compound|[[:space:]]+${_join}[[:space:]]+(please[[:space:]]+)?$_directed"
  fi
  _compound="($_compound)([^[:alnum:]_]|$).*"
  _handoff_clause="^[[:space:][:punct:]]*(then |and )?(please )?$_handoff"
  if [[ $_compound_prompt =~ $_compound ]]; then
    prompt=${BASH_REMATCH[0]}
    if ! [[ $prompt =~ $_handoff_clause ]]; then
      _artifact_only=false
      _compound_action=true
    fi
  fi
elif grep -qiE "${_request_start}($_artifact_verbs)([[:space:][:punct:]]|$)" <<< "$_first_line"; then
  # Explanations of how to deliver are still explanations. Otherwise preserve
  # explicit compound commands such as "review this, then open a draft PR".
  _artifact_only=true
  _compound_prefix='([,;][[:space:]]*(then[[:space:]]+)?|[[:space:]]+(and|then)[[:space:]]+)'
  if ! [[ $_first_line =~ $_example_header ]] \
    && grep -qiE "${_request_start}($_artifact_verbs)[[:space:]]+(how|why|what|whether)([[:space:][:punct:]]|$)" <<< "$_first_line"; then
    _compound_prefix='[,;][[:space:]]*(then[[:space:]]+)?'
  fi
  if grep -qiE "$_compound_prefix(please[[:space:]]+)?($_action_verbs|$_delivery_verbs)([^[:alnum:]_]|$)" <<< "$_compound_prompt"; then
    _artifact_only=false
    _compound_action=true
  fi
fi
# A proposal ending in a feasibility question is not an implementation request.
# Preserve an explicit action at the start, even when it ends with a question.
if printf '%s\n' "$prompt" | awk 'NF { line=$0 } END { print line }' \
  | grep -qiE '(^|[.!?][[:space:]]+)[[:space:]]*(can we do (this|that)|is (this|that) (possible|feasible)|would (this|that) work)[[:space:]]*\?[[:space:]]*$' \
  && [ "$_compound_action" = false ] \
  && ! grep -qiE "${_request_start}($_action_verbs|$_delivery_verbs)([[:space:][:punct:]]|$)" <<< "$_first_line"; then
  _artifact_only=true
fi

if [ "$_artifact_only" = true ] \
  || grep -qiE '^[[:space:]]*(stop|cancel|never mind|nevermind)([[:space:][:punct:]]|$)' <<< "$prompt"; then
  [ -n "$_session_dir" ] && rm -f "$_session_dir/task-endpoint" "$_session_dir/last-injected-endpoint" 2>/dev/null || true
elif [ "$_delivery_override" = true ] && [ "$_artifact_only" = false ]; then
  _endpoint="push"
elif grep -qiE '(^|[[:space:]])(/go|ship( it)?|plow ahead|babysit|do not stop|keep going until done|use your best judgment)([[:space:][:punct:]]|$)' <<< "$prompt" \
  && [ "$_negated_pr" = false ] && [ "$_negated_push" = false ] && [ "$_negated_commit" = false ]; then
  _endpoint="ship"
elif grep -qiE '(make|create|open)[[:space:]]+((a|the)[[:space:]]+)?(new[[:space:]]+|draft[[:space:]]+)?(pr|pull request)([^[:alnum:]_]|$)|(^|[.;!?][[:space:]]*)draft[[:space:]]+((a|the)[[:space:]]+)?(pr|pull request)([^[:alnum:]_]|$)|/commit-push-pr([^[:alnum:]]|$)' <<< "$prompt" \
  && ! grep -qi -- '--no-pr' <<< "$prompt" \
  && [ "$_negated_pr" = false ] && [ "$_negated_push" = false ] && [ "$_negated_commit" = false ]; then
  _endpoint="pr"
elif { grep -qiE '(^|[,.;!?][[:space:]]*|[[:space:]]+(and|then)[[:space:]]+)(please[[:space:]]+|can you[[:space:]]+|could you[[:space:]]+|would you[[:space:]]+)?push([[:space:][:punct:]]|$)' <<< "$prompt" \
    || grep -qiE 'commit[[:space:]]*/[[:space:]]*push|force-with-lease[[:space:]]+push' <<< "$prompt" \
    || grep -qi -- '--no-pr' <<< "$prompt"; } \
  && [ "$_negated_push" = false ] && [ "$_negated_commit" = false ] && [ "$_artifact_only" = false ]; then
  _endpoint="push"
elif grep -qiE '(^|[,.;!?][[:space:]]*|[[:space:]]+(and|then)[[:space:]]+)(please[[:space:]]+|can you[[:space:]]+|could you[[:space:]]+|would you[[:space:]]+)?commit([[:space:][:punct:]]|$)' <<< "$prompt" \
  && [ "$_negated_commit" = false ]; then
  _endpoint="commit"
# Remote-publication recovery is delivery even without a literal "push" verb.
elif grep -qiE '(propagat(e|ed|ing)|publish|sync)[^.;]{0,100}(remote|upstream)' <<< "$prompt" \
  && [ "$_artifact_only" = false ]; then
  if [ "$_negated_push" = true ] || [ "$_negated_commit" = true ]; then
    _endpoint="local"
  elif ! grep -qiE "(do not|don.t|dont|never)[^.;]{0,80}(propagat(e|ed|ing)|publish|sync)" <<< "$prompt"; then
    _endpoint="push"
  else
    _endpoint="local"
  fi
elif grep -qiE "(^|[^[:alnum:]_])($_action_verbs)([^[:alnum:]_]|$)" <<< "$prompt" \
  && [ "$_negated_action" = false ] && [ "$_artifact_only" = false ]; then
  if [ "$_negated_push" = true ] || [ "$_negated_commit" = true ]; then
    _endpoint="local"
  else
    _endpoint="push"
  fi
elif [ "$_work_request" = true ]; then
  if [ "$_negated_push" = true ] || [ "$_negated_commit" = true ]; then
    _endpoint="local"
  else
    _endpoint="push"
  fi
fi

if [ -n "$_endpoint" ] && [ -n "$_session_dir" ]; then
  printf '%s\n' "$_endpoint" > "$_session_dir/task-endpoint" 2>/dev/null || true
  rm -f "$_session_dir/task-completed" 2>/dev/null || true

  # Per-turn dogfood baseline. Session-wide touch/head state would make a
  # later docs-only task inherit an earlier runnable edit and get blocked.
  _dogfood_touched="$_session_dir/session-touched-files"
  _dogfood_touched_count=0
  [ -f "$_dogfood_touched" ] \
    && _dogfood_touched_count=$(wc -l < "$_dogfood_touched" | tr -d '[:space:]')
  printf '%s\n' "${_dogfood_touched_count:-0}" \
    > "$_session_dir/dogfood-task-start-touched-count" 2>/dev/null || true
  git rev-parse HEAD \
    > "$_session_dir/dogfood-task-start-head" 2>/dev/null || true
  {
    git diff --name-only HEAD 2>/dev/null
    git ls-files --others --exclude-standard 2>/dev/null
  } | sort -u \
    > "$_session_dir/dogfood-task-dirty-baseline" 2>/dev/null || true

fi

# ── PR-number auto-context ───────────────────────────────────────
# When prompt references a PR number near action keywords, inject branch context.

prompt=$_context_prompt
_pr_number=$(echo "$prompt" | grep -oiE '(pr|pull request)[^#]*#([0-9]+)' | grep -oE '#[0-9]+' | head -1 | tr -d '#' || true)

if [ -n "$_pr_number" ]; then
  if [ -z "$_endpoint" ] && grep -qiE 'review|analy[sz]e|summarize|inspect|explain' <<< "$prompt"; then
    directives="$directives\n[PR-CONTEXT] Review PR #$_pr_number read-only with: gh pr view $_pr_number and gh pr diff $_pr_number. Do not checkout, edit, push, or comment unless asked."
  else
    directives="$directives\n[PR-CONTEXT] Explicit PR #$_pr_number. First verify it with gh pr view $_pr_number. For requested write work, checkout only after that succeeds; otherwise keep the current branch and report the artifact mismatch."
  fi
fi

# ── Scope-lock: prefer committing to current feature branch ─────
# Auto-detected from branch state, not prompt keywords.

_current_branch=$(git branch --show-current 2>/dev/null || true)
_scope_lock_prompt=$_work_request
if grep -qiE 'fix|debug|broken|refactor|extract|move|split|consolidate|clean.?up|write.*test|add|create|build|implement|wire|integrate|set.*up|open.*pr|pull request|push|rebase|deploy|delete|migration|ci' <<< "$prompt"; then
  _scope_lock_prompt=true
fi
case "$_current_branch" in
  main|master|develop|"") ;;
  *)
    if [ "$_scope_lock_prompt" = true ]; then
      directives="$directives\n[SCOPE-LOCK] Stay in feature branch '$_current_branch'. Do not create another branch or PR unless explicitly instructed."
    fi
    ;;
esac

# ── Output ───────────────────────────────────────────────────────

if [ -n "$directives" ]; then
  escaped=$(printf '%s' "$directives" | jq -Rs . 2>/dev/null) || exit 0
  echo "{\"hookSpecificOutput\":{\"hookEventName\":\"UserPromptSubmit\",\"additionalContext\":$escaped}}"
fi

exit 0

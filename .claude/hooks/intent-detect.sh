#!/bin/bash
set -euo pipefail
trap 'exit 0' ERR

# UserPromptSubmit hook: inject DYNAMIC context derived from prompt +
# environment state. Runs alongside user-prompt-context.sh.
#
# Policy (2026-07 audit): only dynamic endpoint, branch, and PR state belongs here.
# Static rule restatements stay in ambient repository instructions.

input=$(cat)
# Host setup and hook retries are context, not fresh delivery authorization.
prompt=$(printf '%s' "$input" | jq -r '
  select(.hook_event_name == "UserPromptSubmit")
  | .prompt // empty
  | gsub("’"; "\u0027")
  | gsub("(?s)<(system_instruction|hook_prompt)\\b[^>]*>.*?</(system_instruction|hook_prompt)>"; "")
  # Drafting PR copy or a commit message is not publishing. Keep separate
  # commands intact, e.g. "write a PR summary, then open a draft PR".
  | gsub("(?i)\\b((pr|pull request)[[:blank:]]+(title|body|description|summary|comments?|review|message)|commit[[:blank:]]+message)\\b"; "wording")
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

# The prompt is lowercase. Use builtins for short turns; keep grep's per-line
# anchors and boundaries for pasted context.
matches() {
  local text="${2-$prompt}"
  if [[ "$text" == *$'\n'* ]]; then
    grep -qE -- "$1" <<< "$text"
  else
    [[ "$text" =~ $1 ]]
  fi
}

# Normalize only leading public workflow commands, after quoted/setup text is removed.
# Work supplies author intent; review must stay an artifact even when its subject
# contains action words such as "fix missing invalidation".
_work_request=false
prompt=$(printf '%s\n' "$prompt" | sed '/[^[:space:]]/,$!d')
_workflow_line=${prompt%%$'\n'*}
if matches '^[[:space:]]*/(frontend-skills:)?work([[:space:]]|$)' "$_workflow_line"; then
  _work_request=true
  prompt=$(printf '%s\n' "$prompt" | sed -E '1s#^[[:space:]]*/(frontend-skills:)?work([[:space:]]+|$)##')
elif matches '^[[:space:]]*/(frontend-skills:)?review([[:space:]]|$)' "$_workflow_line"; then
  prompt=$(printf '%s\n' "$prompt" | sed -E '1s#^[[:space:]]*/(frontend-skills:)?review#review#')
fi

directives=""

# ── Requested endpoint + turn completion state ──────────────────

_hook_sid="${CLAUDE_SESSION_ID:-${CODEX_SESSION_ID:-}}"
[ -z "$_hook_sid" ] && _hook_sid=$(echo "$input" | jq -r '.session_id // empty' 2>/dev/null || true)
_session_dir=""
_pending=""
if [ -n "$_hook_sid" ]; then
  _session_dir="/tmp/hook-session-${_hook_sid}"
  mkdir -p "$_session_dir" 2>/dev/null || true
  if [ -f "$_session_dir/task-completed" ]; then
    rm -f "$_session_dir/task-endpoint" "$_session_dir/task-completed" "$_session_dir/task-limit" \
      "$_session_dir/last-injected-endpoint" 2>/dev/null || true
  elif [ -s "$_session_dir/task-endpoint" ]; then
    IFS= read -r _pending < "$_session_dir/task-endpoint" || true
  elif [ -s "$_session_dir/task-limit" ]; then
    # A paused limit can only narrow implicit work. Never reactivate delivery.
    IFS= read -r _pending < "$_session_dir/task-limit" || true
    case "$_pending" in local|commit) ;; *) _pending="" ;; esac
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
_question='why|what|how|which|when|wdyt|is|are|does|(should|did|will) (i|we|this|that|it)|do (i|we|you (think|know))|(can|could|would) (i|we|this|that|it)[^?]*\?'
_polite='(please[[:space:]]+)?((can|could|would)[[:space:]]+you[[:space:]]+(please[[:space:]]+)?)?(just[[:space:]]+|only[[:space:]]+)?'
_artifact_start="^[[:space:]]*$_polite"
_copy_request='((write|draft|compose|prepare|create|make|suggest)[[:space:]]+((a|the|this|new|draft)[[:space:]]+){0,2})?wording'
_artifact_verbs="answer|explain|describe|plan|review|analy[sz]e|summarize|inspect|audit|evaluate|$_copy_request|$_question"
_pr_verbs='(make|create|open)[[:space:]]+((a|the)[[:space:]]+)?(new[[:space:]]+|draft[[:space:]]+)?(pr|pull request)|/commit-push-pr'
_draft='draft[[:space:]]+((a|the)[[:space:]]+)?(pr|pull request)'
_delivery_verbs="push|commit|ship|/go|$_pr_verbs|$_draft"
_command="(^[[:space:]]*|[,.;!?][[:space:]]*|[[:space:]]+(and|then)[[:space:]]+)(then[[:space:]]+)?$_polite"
_pr_request="($_pr_verbs|$_command$_draft)([^[:alnum:]_]|$)"
_first_line=$(awk 'NF { print; exit }' <<< "$prompt")
matches '(^|[.!?;][[:space:]]*|please[[:space:]]+)unblock yourself[^.;]{0,80}(push|rebase)|((do not|don.t|dont|never|stop)[^.;]{0,60}(ask|request)[^.;]{0,60}(permission|approval|prompt)[^.;]{0,100}(push|rebase))' && _delivery_override=true
_negative='(do not|don.t|dont|never|without|not asking you to)[^.;]{0,80}'
_no='(^|[[:space:],;])(--)?no[ -]'
matches "($_negative|$_no)(pr|pull request)([^[:alnum:]_]|$)" && _negated_pr=true
matches "($_negative|$_no)(push(es|ing)?|publish(ing)?|publication)([^[:alnum:]_]|$)" && _negated_push=true
matches "($_negative|$_no)commit(s|ting)?([^[:alnum:]_]|$)" && _negated_commit=true
# Pasted context can contain negated gerunds ("without adding"). Only
# discount a scoped "make changes to X" on an explicit opening command.
_action_text=$prompt
if [[ "$prompt" == *"make changes to "* ]] && matches "$_artifact_start($_action_verbs)[[:space:]]" "$_first_line"; then
  _action_text=${prompt//make changes to /}
fi
matches "$_negative($_action_verbs)" "$_action_text" && _negated_action=true
# "Don't ask for permission to push" is distinct from "don't push".
matches "($_no|(do not|don.t|dont|never|without)[[:space:]]+)(commit(s|ting)?|(force[ -])?push(es|ing)?|publish(ing)?|publication)([^[:alnum:]_]|$)" && _delivery_override=false
matches "$_artifact_start($_artifact_verbs)([[:space:][:punct:]]|$)" "$_first_line" && _artifact_only=true
# Explanations of how to deliver are still explanations. Otherwise preserve
# explicit compound commands such as "review this, then open a draft PR".
_compound_action=false
if [ "$_artifact_only" = true ]; then
  _compound_prompt=$prompt
  _compound_prefix='([,;][[:space:]]*(then[[:space:]]+)?|[[:space:]]+(and|then)[[:space:]]+)'
  if matches '(transcript|report|prompt|instructions|example)[[:space:]]*:' "$_first_line"; then
    _compound_prompt=${_first_line%%:*}
  elif matches "$_artifact_start($_question)([^[:alnum:]_]|$)" "$_first_line"; then
    _compound_prefix='[?;][[:space:]]*(then[[:space:]]+)?'
  elif matches "$_artifact_start($_artifact_verbs)[[:space:]]+(how|why|what|whether)([[:space:][:punct:]]|$)" "$_first_line"; then
    _compound_prefix='[,;][[:space:]]*(then[[:space:]]+)?'
  fi
  if matches "$_compound_prefix(please[[:space:]]+)?(improve|$_action_verbs|$_delivery_verbs)([^[:alnum:]_]|$)" "$_compound_prompt"; then
    _artifact_only=false
    _compound_action=true
  fi
fi
# A proposal ending in a feasibility question is not an implementation request.
# Preserve an explicit action at the start, even when it ends with a question.
if [[ "$prompt" == *'?'* ]] && printf '%s\n' "$prompt" | awk 'NF { line=$0 } END { print line }' \
  | grep -qiE '(^|[.!?,][[:space:]]+)[[:space:]]*(can we do (this|that)|is (this|that) (possible|feasible)|would (this|that) work|what do you think|should (i|we) .+)[[:space:]]*\?[[:space:]]*$' \
  && [ "$_compound_action" = false ] \
  && ! matches "$_artifact_start($_action_verbs|$_delivery_verbs)([[:space:][:punct:]]|$)" "$_first_line"; then
  _artifact_only=true
fi

# Standalone boundaries, not "fix the read-only setting" or "no changes to docs".
_read_only="((keep (it|this) )?read[ -]only|status[ -]only|just check (the )?status|no (code )?(edits?|changes?|writes?)|(do not|don.t|dont) ((edit|$_action_verbs)( (this|it|that|anything))?|(touch|do) anything|make (any )?(changes?|edits?)))( please| yet| for now)?[[:space:]]*([.,;:!?—-]|$)"
# Persistence changes how we work, never where we publish. Short repair
# follow-ups on an unfinished PR still owe the original PR checks.
_cancel='^[[:space:]]*(stop|cancel|never mind|nevermind)([[:space:][:punct:]]|$)'
_local_stop='(^|[[:space:],;])((keep|leave|stay) ((this|it|everything|(the |all )?(work|changes)) )?local|local[ -]only|(--)?no[ -]commit|locally(,? please)?[.!]?$)([[:space:][:punct:]]|$)'
_commit_stop="${_command}stop (here )?(at|after) (the )?commit([[:space:][:punct:]]|$)"
if matches "$_cancel" && ! matches "$_commit_stop"; then
  [ -n "$_session_dir" ] && rm -f "$_session_dir/task-endpoint" "$_session_dir/last-injected-endpoint" "$_session_dir/task-limit" 2>/dev/null || true
elif [ "$_artifact_only" = true ] || matches "$_command$_read_only" \
  || { [ "$_negated_pr" = false ] && { [ "$_negated_push" = true ] || [ "$_negated_commit" = true ]; } && matches "$_pr_request"; }; then
  if [ -n "$_session_dir" ]; then
    rm -f "$_session_dir/task-endpoint" "$_session_dir/last-injected-endpoint" 2>/dev/null || true
    # No action status for a question. Keep an unfinished local/commit limit
    # across the interruption, not beyond cancellation or completion.
    if [ -n "$_pending" ] && { [ "$_negated_push" = true ] || [ "$_negated_commit" = true ] || matches "$_local_stop"; }; then
      _pending=local
    fi
    if [[ "$_pending" = local || "$_pending" = commit ]]; then
      printf '%s\n' "$_pending" > "$_session_dir/task-limit" 2>/dev/null || true
    fi
  fi
elif matches "$_local_stop"; then
  _endpoint="local"
elif matches "$_commit_stop" && [ "$_negated_commit" = false ]; then
  _endpoint="commit"
elif [ "$_delivery_override" = true ]; then
  _endpoint="push"
elif matches "$_command(/go|ship|babysit)([[:space:][:punct:]]|$)" \
  && [ "$_negated_pr" = false ] && [ "$_negated_push" = false ] && [ "$_negated_commit" = false ]; then
  _endpoint="ship"
elif matches "$_pr_request" \
  && ! matches '--no-pr' \
  && [ "$_negated_pr" = false ] && [ "$_negated_push" = false ] && [ "$_negated_commit" = false ]; then
  _endpoint="pr"
elif { matches "${_command}push([[:space:][:punct:]]|$)" \
    || matches 'commit[[:space:]]*/[[:space:]]*push|force-with-lease[[:space:]]+push'; } \
  && [ "$_negated_push" = false ] && [ "$_negated_commit" = false ]; then
  _endpoint="push"
elif matches "${_command}commit([[:space:][:punct:]]|$)" \
  && [ "$_negated_commit" = false ]; then
  _endpoint="commit"
elif [ "$_negated_push" = true ] || [ "$_negated_commit" = true ]; then
  _endpoint="local"
# Remote-publication recovery is delivery even without a literal "push" verb.
elif matches '(propagat(e|ed|ing)|publish|sync)[^.;]{0,100}(remote|upstream)'; then
  if ! matches "(do not|don.t|dont|never)[^.;]{0,80}(propagat(e|ed|ing)|publish|sync)"; then
    _endpoint="push"
  else
    _endpoint="local"
  fi
elif [ "$_work_request" = true ] || matches "$_artifact_start(/go|/commit-push-pr)[[:space:]].*--no-pr" \
  || { [ "$_negated_action" = false ] && matches "(^|[^[:alnum:]_])($_action_verbs)([^[:alnum:]_]|$)|${_command}improve([[:space:]]|$)"; }; then
  # An implicit repair is not a new delivery instruction. Only carry the
  # broader PR obligation across a short, unambiguous maintenance follow-up.
  _endpoint=push
  case "$_pending" in
    local|commit) _endpoint=$_pending ;;
    pr|ship)
      _repair='(fix[[:space:]]+ci|rebase)'
      _repairs="^[[:space:]]*(please[[:space:]]+)?$_repair([,[:space:]]+(and[[:space:]]+)?$_repair)?([,[:space:]]+please)?[.![:space:]]*$"
      if [[ "$prompt" =~ $_repairs ]]; then _endpoint=$_pending; fi
      ;;
  esac
elif [ "$_negated_pr" = true ] && [[ "$_pending" = pr || "$_pending" = ship ]]; then
  rm -f "$_session_dir/task-endpoint" "$_session_dir/last-injected-endpoint" 2>/dev/null || true
fi

if [ -n "$_endpoint" ] && [ -n "$_session_dir" ]; then
  printf '%s\n' "$_endpoint" > "$_session_dir/task-endpoint" 2>/dev/null || true
  rm -f "$_session_dir/task-completed" "$_session_dir/task-limit" 2>/dev/null || true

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

_pr_number=""
if [[ "$prompt" == *"#"* ]]; then
  _pr_number=$(echo "$prompt" | grep -oiE '(pr|pull request)[^#]*#([0-9]+)' | grep -oE '#[0-9]+' | head -1 | tr -d '#' || true)
fi

if [ -n "$_pr_number" ]; then
  if [ -z "$_endpoint" ] && matches 'review|analy[sz]e|summarize|inspect|explain'; then
    directives="$directives\n[PR-CONTEXT] PR #$_pr_number: read-only. Use host PR tools or gh pr view $_pr_number and gh pr diff $_pr_number. No checkout, edits, push or comments."
  else
    directives="$directives\n[PR-CONTEXT] Verify PR #$_pr_number via host tools or gh pr view $_pr_number. Checkout only for authorized writes after confirming the target."
  fi
fi

# ── Scope-lock: prefer committing to current feature branch ─────
# Auto-detected from branch state, not prompt keywords.

if [ -n "$_endpoint" ]; then
  _current_branch=$(git branch --show-current 2>/dev/null || true)
  case "$_current_branch" in
    main|master|develop|"") ;;
    *) directives="$directives\n[SCOPE-LOCK] Stay on '$_current_branch'; no new branch or PR unless requested." ;;
  esac
fi

# ── Output ───────────────────────────────────────────────────────

if [ -n "$directives" ]; then
  escaped=$(printf '%s' "$directives" | jq -Rs . 2>/dev/null) || exit 0
  echo "{\"hookSpecificOutput\":{\"hookEventName\":\"UserPromptSubmit\",\"additionalContext\":$escaped}}"
fi

exit 0

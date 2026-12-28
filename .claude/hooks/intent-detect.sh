#!/bin/bash
set -euo pipefail
trap 'exit 0' ERR

# UserPromptSubmit hook: inject DYNAMIC context derived from prompt +
# environment state. Runs alongside user-prompt-context.sh.
# Target: <30ms (keyword grep cascade).
#
# Only dynamic endpoint, installed route, branch and PR state belongs here.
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
  | gsub("[\u2018\u2019]"; "\u0027") | gsub("[\u201c\u201d]"; "\"")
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
elif [[ "$_workflow_line" =~ ^[[:space:]]*/(frontend-skills:)?poteto-(reframe|in-your-own-words|sharpen)([[:space:]]|$) ]]; then
  # Arguments to a brief-only command are its subject, not a new endpoint.
  prompt="reframe"
fi

directives=""
add_context() {
  directives="${directives:+$directives$'\n'}$1"
}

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
_artifact_verbs='answer|explain|diagnose|plan|review|analy[sz]e|summarize|inspect|audit|evaluate'
_rewrite='(sharpen|rewrite|improve) (this |my |our |the )?(task|brief|prompt|request|idea|description|plan)'
_readback="restate|rephrase|reframe|in your own words|walk me through|$_rewrite"
_research_verbs='research|compare|recommend'
_request_start='^[[:space:]]*(please[[:space:]]+)?((can|could|would)[[:space:]]+you[[:space:]]+(please[[:space:]]+)?)?'
_decision_question='how|why|what|which|where|should[[:space:]]+(we|i)'
_handoff='(give me|write|draft|prepare) ((a|the) )?(handoff prompt|prompt for (another|an) agent)'
_question_request="$_research_verbs|$_decision_question|$_handoff"
_pr_request='(make|create|open)[[:space:]]+((a|the)[[:space:]]+)?(new[[:space:]]+|draft[[:space:]]+)?(pr|pull request)'
_delivery_verbs="push|commit|ship|/go|/commit-push-pr|$_pr_request"

# Only unwrap /ask-ben and /teach for practice. Other workspace requests keep
# their endpoint. A named tutor's arguments and saved state are entirely data.
_lesson=false
_lesson_text=$prompt
if [[ "$_workflow_line" =~ ${_request_start}[/$](frontend-skills:)?(ask-ben|teach)[[:space:]]+ ]]; then
  _lesson_text=${prompt#"${BASH_REMATCH[0]}"}
fi
_tutor_command="${_request_start}"'(use[[:space:]]+)?[/$](frontend-skills:)?socratic-tutor([[:space:]:]|$)'
_practice='(teach|tutor|quiz|drill)[[:space:]]+(me|us)|help[[:space:]]+(me|us)[[:space:]]+master'
_practice="${_request_start}(i (want|need) you to[[:space:]]+)?($_practice)([[:space:][:punct:]]|$)"
if [[ "$_lesson_text" =~ $_tutor_command ]] ||
   [[ "$_lesson_text" =~ ^[[:space:]]*resume[[:space:]]+from:[[:space:]]*socratic-tutor([[:space:][:punct:]]|$) ]]; then
  _lesson=true
  prompt="tutor me"
elif [[ "$_lesson_text" =~ $_practice ]]; then
  _lesson=true
  prompt=$_lesson_text
fi

_first_line=$(awk 'NF { print; exit }' <<< "$prompt")
request_starts() {
  local pattern="${_request_start}($1)([[:space:][:punct:]]|$)"
  [[ "$_first_line" =~ $pattern ]]
}
_pr_subject='((this|the|my|our) )?(pr|pull request)( #?[0-9]+)?'

# A thread update is an artifact, even when its subject is a fix, rebase or
# shipment. Resuming work uses the same orientation but keeps the prior stop.
_thread_mode=""
_brief='catch (me|us) up|(bring|get) (me|us) up to speed'
_catch_up="$_brief|[/$](frontend-skills:)?catch-up|catch[- ]up( on|[.!?]*$)"
_catch_up+='|where did we leave off|where were we|where do we stand|where are we( at| with| on|[.!?]*$)|what did (i|we) miss'
_catch_up+="|what(['’]?s| is) (the (current )?(status|latest)( of| on| with|[.!?]*$)|left|blocking (us|this|$_pr_subject))"
_catch_up+="|(is ($_pr_subject|this|it)|are we) (ready( to (merge|ship)| for review|[.!?]*$)|mergeable|still needed)"
_catch_up+='|give (me|us) (an update|a (quick )?(status update|recap))|(recap|summarize) (this|the) (thread|session)'
_catch_up+='|update (me|us) on|(any (updates?|progress)|status( update)?)( on|[.!?]*$)|what (changed|happened) since (last time|my last message)'
_resume='pick (this|it) back up|(continue|pick up|resume) (from )?where we left off|resume (this|the) (thread|task|session)'
_watch="(watch|monitor|babysit|keep an eye on) $_pr_subject"
if request_starts "$_catch_up"; then
  _thread_mode=status
  _artifact_only=true
elif request_starts "$_resume"; then
  _thread_mode=resume
elif request_starts "$_watch"; then
  _thread_mode=watch
  _artifact_only=true
elif [ "$_lesson" = true ] || request_starts "$_readback|$_artifact_verbs|$_question_request"; then
  _artifact_only=true
fi
if [ "$_artifact_only" = true ] || [ "$_thread_mode" = resume ]; then
  # A quoted task cannot choose the PR or delivery endpoint, even when an
  # explicit follow-up comes after it: 'Catch me up on "ship it", then commit'.
  prompt=$(sed -E -e 's/"[^"]*"/subject/g' -e "s/\`[^\`]*\`/subject/g" \
    -e "s/(^|[[:space:]])'[^']*'/\1subject/g" <<< "$prompt")
  _first_line=${prompt%%$'\n'*}
fi
grep -qiE '(^|[.!?;][[:space:]]*|please[[:space:]]+)unblock yourself|((do not|don.t|dont|never|stop)[^.;]{0,60}(ask|request)[^.;]{0,60}(permission|approval|prompt)[^.;]{0,100}(commit|push|rebase))' <<< "$prompt" && _delivery_override=true
grep -qiE "(do not|don.t|dont|never|without)[^.;]{0,80}((make|create|open)[[:space:]]+(a[[:space:]]+)?)?(pr|pull request)" <<< "$prompt" && _negated_pr=true
grep -qiE "(do not|don.t|dont|never|without)[^.;]{0,80}push" <<< "$prompt" && _negated_push=true
grep -qiE "(do not|don.t|dont|never|without)[^.;]{0,80}commit" <<< "$prompt" && _negated_commit=true
grep -qiE "(do not|don.t|dont|never|without)[^.;]{0,80}($_action_verbs)" <<< "$prompt" && _negated_action=true
grep -qiE 'unblock yourself[^.;]{0,100}(((do not|don.t|dont|never)[^.;]{0,40}push)|keep[^.;]{0,30}local)' <<< "$prompt" && _delivery_override=false

# A compound request may name its PR before the action that sets delivery.
_compound_action=false
_context_prompt=$prompt
_compound_prompt=$prompt
_compound=""
_example_header='(transcript|report|prompt|instructions|example)[[:space:]]*:'
if [[ $_first_line =~ $_example_header ]] || request_starts "$_readback"; then
  _compound_prompt=${_first_line%%:*}
fi
_handoff_clause="^[[:space:][:punct:]]*(then |and )?(please )?$_handoff"
if [ -n "$_thread_mode" ]; then
  # Only classify the requested follow-up. "What's left to fix and ship?"
  # is read-only; "Catch me up on shipping, then commit" stops at commit.
  _next='[;.!?] +(then +)?'
  if request_starts "($_brief|$_resume|$_watch) (and|then)"; then
    _next+='| +and +| +then +'
  elif [[ "$_first_line" != *"how to "* ]]; then
    _next+='|, +then +'
  fi
  _follow_up="($_next)((please +)?(continue|resume|$_action_verbs|$_delivery_verbs)([[:space:][:punct:]].*)?)$"
  _thread_request=${_first_line/frontend-skills:catch-up/catch-up}
  if [[ "${_thread_request%%:*}" =~ $_follow_up ]]; then
    prompt=${BASH_REMATCH[3]}
    if [[ $prompt =~ $_handoff_clause ]]; then
      _artifact_only=true
    elif [[ "$prompt" =~ ^(please +)?(continue|resume)([[:space:][:punct:]]|$) ]]; then
      _thread_mode=resume
    else
      _artifact_only=false
      _compound_action=true
    fi
  fi
elif [ "$_lesson" = true ] || request_starts "$_question_request"; then
  # "How do apps add and remove members?" describes actions, not permission.
  # Only a separate command sets the endpoint. Ignore delivery words in the
  # subject ("Research how to open a PR, then build the dialog").
  _command="(please[[:space:]]+)?($_action_verbs|$_delivery_verbs|draft (pr|pull request))"
  _boundary=$'[.?!;][[:space:]]+|\n[[:space:]]*'
  if [ "$_lesson" = true ]; then
    # Ignore pasted examples and numbered steps ("1. Build"). An explicit
    # ". Then" can still follow a versioned topic ("React 19. Then fix ...").
    _compound_prompt=${_first_line%%:*}
    _boundary='([?!]|[^[:digit:]][.]|[.][[:space:]]+then)[[:space:]]+'
  fi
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
elif [ "$_artifact_only" = true ]; then
  # Explanations of how to deliver are still explanations. Otherwise preserve
  # explicit compound commands such as "review this, then open a draft PR".
  _compound_prefix='([,;][[:space:]]*(then[[:space:]]+)?|[[:space:]]+(and|then)[[:space:]]+)'
  # A list of verbs in a question or description is not a compound command.
  _indirect="${_request_start}(in your own words|walk me through|[a-z]+ (how|why|what|whether))([[:space:][:punct:]]|$)"
  if request_starts "$_readback"; then
    _indirect+="| to ($_action_verbs|$_delivery_verbs)([^[:alnum:]_]|$)"
  fi
  if [[ "$_compound_prompt" =~ $_indirect ]]; then
    _compound_prefix='[,;.?][[:space:]]*then[[:space:]]+'
  fi
  _compound="$_compound_prefix(please[[:space:]]+)?($_action_verbs|$_delivery_verbs)"
  _diagnosis="${_request_start}diagnose[[:space:]]"
  if [[ "$_first_line" =~ $_diagnosis ]]; then
    _compound+="| and fix (it|this|that)"
  fi
fi
if [ -n "$_compound" ]; then
  # Select delivery from the follow-up, not the subject or a handoff prompt.
  _compound="($_compound)([^[:alnum:]_]|$).*"
  if [[ $_compound_prompt =~ $_compound ]]; then
    prompt=${BASH_REMATCH[0]}
    # Only a direct follow-up on the first line of a readback makes later
    # delivery instructions operative. Never reattach a colon-delimited example.
    if [[ $_compound_prompt == "$_first_line" ]]; then
      prompt+=${_context_prompt#"$_first_line"}
    fi
    if ! [[ $prompt =~ $_handoff_clause ]]; then
      _artifact_only=false
      _compound_action=true
    fi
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

if [ "$_thread_mode" = resume ] && [ "$_compound_action" = false ]; then
  if [ "$_negated_push" = true ] || [ "$_negated_commit" = true ]; then
    _endpoint="local"
  fi
elif [ "$_artifact_only" = true ] \
  || grep -qiE '^[[:space:]]*(stop|cancel|never mind|nevermind)([[:space:][:punct:]]|$)' <<< "$prompt"; then
  [ -n "$_session_dir" ] && rm -f "$_session_dir/task-endpoint" "$_session_dir/last-injected-endpoint" 2>/dev/null || true
  # Do not send the learner to a live PR or branch mentioned in an exercise.
  if [ "$_lesson" = true ]; then exit 0; fi
elif [ "$_delivery_override" = true ] && [ "$_artifact_only" = false ]; then
  _endpoint="push"
elif grep -qiE '(^|[[:space:]])(/go|ship( it)?|plow ahead|do not stop|keep going until done|use your best judgment)([[:space:][:punct:]]|$)' <<< "$prompt" \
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
  # A resume inherits its stop from the original request, even after a
  # status check cleared the per-turn endpoint. Explicit delivery wins above.
  elif [ -z "$_thread_mode" ] || { [ "$_thread_mode" != resume ] && [ ! -s "$_session_dir/task-endpoint" ]; }; then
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

# A single installed entry point for the current phase, never authority to do
# more. Do not infer review delegation, posting or merge consent from keywords.
_route=""
if [ "$_thread_mode" = watch ]; then
  _route=babysit-pr
elif [ -n "$_thread_mode" ]; then
  _route=catch-up
elif [ "$_artifact_only" = false ]; then
  if request_starts "take over ($_pr_subject|(this|the) (thread|branch))"; then
    _route=takeover
  elif request_starts "bring $_pr_subject up to date|rebase"; then
    _route=modernize
  elif request_starts "(get|make) ($_pr_subject|it|this) (ready ((for me )?to|for) merge|merge[- ]ready)"; then
    _route=full-stop
  elif [ "$_endpoint" = pr ] && request_starts 'draft|open|make|create|/commit-push-pr'; then
    _route=file-pr
  fi
fi
if [ -n "$_route" ]; then
  _plugin=$(CDPATH='' cd "$(dirname "$0")/../.." && pwd -P)
  _skill="$_plugin/tstack-skills/$_route/SKILL.md"
  if [ -f "$_skill" ]; then
    if [ "$_route" = catch-up ]; then
      add_context "[TASK-ROUTE] Use $_skill for read-only context."
    else
      add_context "[TASK-ROUTE] Use $_skill."
    fi
  fi
fi

# Recover the full subject even when only the follow-up needs delivery.
# Match an explicit PR reference, not "progress on issue #42".
prompt=$_context_prompt
_pr_ref='(^|[^[:alnum:]_])(pr|pull request)[[:blank:]]*#([0-9]+)([^[:alnum:]_]|$)'
if [[ "$prompt" =~ $_pr_ref ]]; then
  _pr_number=${BASH_REMATCH[3]}
  if [ -n "$_thread_mode" ] && [ -z "$_endpoint" ]; then
    add_context "[PR-CONTEXT] PR #$_pr_number: verify live state read-only."
  elif [ -z "$_endpoint" ] && { [ "$_artifact_only" = true ] || grep -qiE 'review|analy[sz]e|summarize|inspect|explain' <<< "$prompt"; }; then
    add_context "[PR-CONTEXT] Review PR #$_pr_number and its diff read-only with host PR tools (otherwise gh pr view $_pr_number and gh pr diff $_pr_number). Do not checkout, edit, push, or comment unless asked."
  else
    add_context "[PR-CONTEXT] Explicit PR #$_pr_number. Verify it with the host before any requested write. Keep the current branch on mismatch."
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
    if [ "$_scope_lock_prompt" = true ] && { [ -z "$_thread_mode" ] || [ "$_compound_action" = true ]; }; then
      add_context "[SCOPE-LOCK] Stay in feature branch '$_current_branch'. Do not create another branch or PR unless explicitly instructed."
    fi
    ;;
esac

# ── Output ───────────────────────────────────────────────────────

if [ -n "$directives" ]; then
  jq -nc --arg ctx "$directives" '{hookSpecificOutput: {hookEventName:"UserPromptSubmit", additionalContext:$ctx}}'
fi

exit 0

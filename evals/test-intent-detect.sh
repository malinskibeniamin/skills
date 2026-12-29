# Intent detection records endpoint and repository facts without workflow coaching.

INTENT_SCRIPT="$REPO_ROOT/.claude/hooks/intent-detect.sh"

run_file_eval "$INTENT_SCRIPT" "intent-detect.sh exists"
run_executable_eval "$INTENT_SCRIPT" "intent-detect.sh is executable"
run_content_eval "$INTENT_SCRIPT" "task-endpoint" "intent detection records the requested endpoint"
run_content_eval "$INTENT_SCRIPT" "PR-CONTEXT" "intent detection exposes an explicit PR identity"
run_content_eval "$INTENT_SCRIPT" "SCOPE-LOCK" "intent detection exposes current feature-branch state"

if grep -qE 'RISK:|\[BROWSER\]|\[CI-FIX\]|\[LIFECYCLE\]|\[TDD\]|quality:gate' "$INTENT_SCRIPT"; then
  echo "  FAIL  intent detection contains prompt coaching"
  FAIL=$((FAIL + 1)); ERRORS="$ERRORS\n  FAIL: intent prompt coaching"
else
  echo "  PASS  intent detection omits risk and workflow coaching"
  PASS=$((PASS + 1))
fi

_sid="intent-eval-$$"
_dir="/tmp/hook-session-${_sid}"
rm -rf "$_dir"
_out=$(printf '%s' '{"hook_event_name":"UserPromptSubmit","prompt":"fix the auth regression","session_id":"intent-eval-'$$'"}' \
  | CLAUDE_SESSION_ID="$_sid" "$INTENT_SCRIPT")
if [ "$(cat "$_dir/task-endpoint" 2>/dev/null)" = "push" ] \
  && ! printf '%s' "$_out" | grep -q '\[ENDPOINT:'; then
  echo "  PASS  implementation action records push without developer-context injection"
  PASS=$((PASS + 1))
else
  echo "  FAIL  implementation action injects immutable endpoint context"
  FAIL=$((FAIL + 1)); ERRORS="$ERRORS\n  FAIL: implementation endpoint developer context"
fi

printf 'local\n' > "$_dir/task-endpoint"
touch "$_dir/task-completed"
_out=$(printf '%s' '{"hook_event_name":"UserPromptSubmit","prompt":"fix another auth regression","session_id":"intent-eval-'$$'"}' \
  | CLAUDE_SESSION_ID="$_sid" "$INTENT_SCRIPT")
if [ "$(cat "$_dir/task-endpoint" 2>/dev/null)" = "push" ] \
  && [ ! -e "$_dir/task-completed" ] \
  && ! printf '%s' "$_out" | grep -q '\[ENDPOINT:'; then
  echo "  PASS  a completed task resets lifecycle state for the next task"
  PASS=$((PASS + 1))
else
  echo "  FAIL  completed task does not reset lifecycle state"
  FAIL=$((FAIL + 1)); ERRORS="$ERRORS\n  FAIL: lifecycle state reset between tasks"
fi

_rebase_sid="intent-rebase-eval-$$"
_rebase_dir="/tmp/hook-session-${_rebase_sid}"
rm -rf "$_rebase_dir"
_out=$(printf '%s' '{"hook_event_name":"UserPromptSubmit","prompt":"rebase this branch onto origin/main","session_id":"intent-rebase-eval-'$$'"}' \
  | CLAUDE_SESSION_ID="$_rebase_sid" "$INTENT_SCRIPT")
if [ "$(cat "$_rebase_dir/task-endpoint" 2>/dev/null)" = "push" ] \
  && ! printf '%s' "$_out" | grep -q '\[ENDPOINT:'; then
  echo "  PASS  rebase action records its force-with-lease push endpoint"
  PASS=$((PASS + 1))
else
  echo "  FAIL  rebase action omits or injects its push endpoint"
  FAIL=$((FAIL + 1)); ERRORS="$ERRORS\n  FAIL: rebase push endpoint"
fi

_upgrade_sid="intent-upgrade-eval-$$"
_upgrade_dir="/tmp/hook-session-${_upgrade_sid}"
rm -rf "$_upgrade_dir"
printf '%s' '{"hook_event_name":"UserPromptSubmit","prompt":"fix locally; do not commit or push","session_id":"intent-upgrade-eval-'$$'"}' \
  | CLAUDE_SESSION_ID="$_upgrade_sid" "$INTENT_SCRIPT" >/dev/null
_out=$(printf '%s' '{"hook_event_name":"UserPromptSubmit","prompt":"I stopped without confirming commit/push. [ENDPOINT:local] blocked delivery. Please unblock yourself and force-with-lease push.","session_id":"intent-upgrade-eval-'$$'"}' \
  | CLAUDE_SESSION_ID="$_upgrade_sid" "$INTENT_SCRIPT")
if [ "$(cat "$_upgrade_dir/task-endpoint" 2>/dev/null)" = "push" ] \
  && ! printf '%s' "$_out" | grep -q '\[ENDPOINT:'; then
  echo "  PASS  explicit delivery follow-up upgrades a stale local endpoint"
  PASS=$((PASS + 1))
else
  echo "  FAIL  explicit delivery follow-up leaves a stale local endpoint"
  FAIL=$((FAIL + 1)); ERRORS="$ERRORS\n  FAIL: stale local endpoint upgrade"
fi

_standing_sid="intent-standing-eval-$$"
_standing_dir="/tmp/hook-session-${_standing_sid}"
rm -rf "$_standing_dir"
_out=$(printf '%s' '{"hook_event_name":"UserPromptSubmit","prompt":"do not ask me for permission again before you commit, rebase, or push","session_id":"intent-standing-eval-'$$'"}' \
  | CLAUDE_SESSION_ID="$_standing_sid" "$INTENT_SCRIPT")
if [ "$(cat "$_standing_dir/task-endpoint" 2>/dev/null)" = "push" ] \
  && ! printf '%s' "$_out" | grep -q '\[ENDPOINT:'; then
  echo "  PASS  standing git authorization is not parsed as a delivery negation"
  PASS=$((PASS + 1))
else
  echo "  FAIL  standing git authorization is parsed as a delivery negation"
  FAIL=$((FAIL + 1)); ERRORS="$ERRORS\n  FAIL: standing authorization negation parsing"
fi

_override_negative_sid="intent-override-negative-eval-$$"
_override_negative_dir="/tmp/hook-session-${_override_negative_sid}"
rm -rf "$_override_negative_dir"
_out=$(printf '%s' '{"hook_event_name":"UserPromptSubmit","prompt":"fix this, but please unblock yourself and do not push; keep this local","session_id":"intent-override-negative-eval-'$$'"}' \
  | CLAUDE_SESSION_ID="$_override_negative_sid" "$INTENT_SCRIPT")
if [ "$(cat "$_override_negative_dir/task-endpoint" 2>/dev/null)" = "local" ] \
  && ! printf '%s' "$_out" | jq -e '.hookSpecificOutput.additionalContext | contains("[ENDPOINT:local]")' >/dev/null 2>&1; then
  echo "  PASS  explicit no-push intent stays internal instead of becoming developer context"
  PASS=$((PASS + 1))
else
  echo "  FAIL  explicit no-push intent becomes developer context"
  FAIL=$((FAIL + 1)); ERRORS="$ERRORS\n  FAIL: local endpoint context injection"
fi

_override_review_sid="intent-override-review-eval-$$"
_override_review_dir="/tmp/hook-session-${_override_review_sid}"
rm -rf "$_override_review_dir"
_out=$(printf '%s' '{"hook_event_name":"UserPromptSubmit","prompt":"review this transcript: please unblock yourself and force-with-lease push","session_id":"intent-override-review-eval-'$$'"}' \
  | CLAUDE_SESSION_ID="$_override_review_sid" "$INTENT_SCRIPT")
if [ ! -s "$_override_review_dir/task-endpoint" ] \
  && ! printf '%s' "$_out" | jq -e '.hookSpecificOutput.additionalContext | contains("[ENDPOINT:push]")' >/dev/null 2>&1; then
  echo "  PASS  artifact review does not execute quoted unblock wording"
  PASS=$((PASS + 1))
else
  echo "  FAIL  artifact review executes quoted unblock wording"
  FAIL=$((FAIL + 1)); ERRORS="$ERRORS\n  FAIL: quoted unblock artifact execution"
fi

_pr_sid="intent-pr-eval-$$"
_pr_dir="/tmp/hook-session-${_pr_sid}"
rm -rf "$_pr_dir"
_out=$(printf '%s' '{"hook_event_name":"UserPromptSubmit","prompt":"create a draft PR","session_id":"intent-pr-eval-'$$'"}' \
  | CLAUDE_SESSION_ID="$_pr_sid" "$INTENT_SCRIPT")
if [ "$(cat "$_pr_dir/task-endpoint" 2>/dev/null)" = "pr" ] \
  && ! printf '%s' "$_out" | grep -q '\[ENDPOINT:'; then
  echo "  PASS  PR action records its endpoint without developer-context injection"
  PASS=$((PASS + 1))
else
  echo "  FAIL  PR action omits or injects its endpoint"
  FAIL=$((FAIL + 1)); ERRORS="$ERRORS\n  FAIL: PR endpoint lifecycle state"
fi

_out=$(printf '%s' '{"hook_event_name":"UserPromptSubmit","prompt":"Review PR #42, then fix the regression"}' \
  | CLAUDE_SESSION_ID="$_pr_sid" "$INTENT_SCRIPT")
if [ "$(cat "$_pr_dir/task-endpoint" 2>/dev/null)" = "push" ] \
  && printf '%s' "$_out" | grep -q '\[PR-CONTEXT\] Explicit PR #42'; then
  echo "  PASS  a compound repair retains the PR being reviewed"
  PASS=$((PASS + 1))
else
  echo "  FAIL  a compound repair lost the PR identity or endpoint"
  FAIL=$((FAIL + 1)); ERRORS="$ERRORS\n  FAIL: compound repair PR context"
fi

_out=$(printf '%s' '{"hook_event_name":"UserPromptSubmit","prompt":"Quiz me on this example: rebase PR #42 and push."}' \
  | CLAUDE_SESSION_ID="$_pr_sid" "$INTENT_SCRIPT")
if [ ! -e "$_pr_dir/task-endpoint" ] && [ -z "$_out" ]; then
  echo "  PASS  a practice PR clears delivery without injecting live repo instructions"
  PASS=$((PASS + 1))
else
  echo "  FAIL  a practice PR retained delivery or injected live repo instructions"
  FAIL=$((FAIL + 1)); ERRORS="$ERRORS\n  FAIL: practice PR context"
fi

_artifact_sid="intent-artifact-eval-$$"
rm -rf "/tmp/hook-session-${_artifact_sid}"
printf '%s' '{"hook_event_name":"UserPromptSubmit","prompt":"review this fix and report findings","session_id":"intent-artifact-eval-'$$'"}' \
  | CLAUDE_SESSION_ID="$_artifact_sid" "$INTENT_SCRIPT" >/dev/null
if [ ! -e "/tmp/hook-session-${_artifact_sid}/task-endpoint" ]; then
  echo "  PASS  review artifact does not become action work"
  PASS=$((PASS + 1))
else
  echo "  FAIL  review artifact became action work"
  FAIL=$((FAIL + 1)); ERRORS="$ERRORS\n  FAIL: review artifact endpoint"
fi

_remote_sid="intent-remote-recovery-eval-$$"
_remote_dir="/tmp/hook-session-${_remote_sid}"
mkdir -p "$_remote_dir"
printf 'local\n' > "$_remote_dir/task-endpoint"
printf '%s' "$(jq -nc --arg sid "$_remote_sid" \
  --arg prompt 'The agent finished with changes uncommitted. Please make sure it is all propagated to the remote/upstream.' \
  '{hook_event_name:"UserPromptSubmit",session_id:$sid,prompt:$prompt}')" \
  | CLAUDE_SESSION_ID="$_remote_sid" "$INTENT_SCRIPT" >/dev/null
if [ "$(cat "$_remote_dir/task-endpoint" 2>/dev/null)" = push ]; then
  echo "  PASS  remote recovery request replaces a stale local endpoint"
  PASS=$((PASS + 1))
else
  echo "  FAIL  remote recovery request leaves work local"
  FAIL=$((FAIL + 1)); ERRORS="$ERRORS\n  FAIL: remote recovery endpoint"
fi
printf '%s' "$(jq -nc --arg sid "$_remote_sid" \
  --arg prompt 'Do not sync these changes to the remote.' \
  '{hook_event_name:"UserPromptSubmit",session_id:$sid,prompt:$prompt}')" \
  | CLAUDE_SESSION_ID="$_remote_sid" "$INTENT_SCRIPT" >/dev/null
if [ "$(cat "$_remote_dir/task-endpoint" 2>/dev/null)" = local ]; then
  echo "  PASS  explicit publication stop replaces a prior push endpoint"
  PASS=$((PASS + 1))
else
  echo "  FAIL  explicit publication stop leaves a prior push endpoint"
  FAIL=$((FAIL + 1)); ERRORS="$ERRORS\n  FAIL: publication stop endpoint"
fi
rm -rf "$_remote_dir"

while IFS='|' read -r _remote_expected _remote_prompt; do
  rm -rf "$_remote_dir"
  printf '%s' "$(jq -nc --arg sid "$_remote_sid" --arg prompt "$_remote_prompt" \
    '{hook_event_name:"UserPromptSubmit",session_id:$sid,prompt:$prompt}')" \
    | CLAUDE_SESSION_ID="$_remote_sid" "$INTENT_SCRIPT" >/dev/null
  _remote_actual=$(cat "$_remote_dir/task-endpoint" 2>/dev/null || true)
  if [ "${_remote_actual:-none}" = "$_remote_expected" ]; then
    echo "  PASS  remote recovery intent: $_remote_prompt"
    PASS=$((PASS + 1))
  else
    echo "  FAIL  remote recovery intent: $_remote_prompt (expected $_remote_expected, got ${_remote_actual:-none})"
    FAIL=$((FAIL + 1)); ERRORS="$ERRORS\n  FAIL: remote recovery intent $_remote_prompt"
  fi
done <<'REMOTE_INTENTS'
push|Please publish the agent's finished commits to the remote.
pr|Please sync the finished work to upstream and open a draft PR.
local|Please sync the changes to the remote, but do not push yet.
none|Review this agent report: changes uncommitted; publish them to the remote.
local|Do not sync these changes to the remote.
REMOTE_INTENTS
rm -rf "$_remote_dir"

_discussion_sid="intent-discussion-eval-$$"
_discussion_dir="/tmp/hook-session-${_discussion_sid}"
# Bash 3.2 misparses the apostrophe in a heredoc inside $(). read ends at EOF (status 1).
IFS= read -r -d '' _discussion_prompt <<'DISCUSSION_PROMPT' || :
<system_instruction>
After you open a PR from a different branch, or a PR stack, check out that PR's branch so Conductor shows it.
</system_instruction>

my method is:
1 agent opens PR
2nd agent polls periodically for any PRs I own that have no review
if no review yet, it will:
run @ claude review for me
do adversarial codex review
run skills depending on what I did:
backend change? AIP, protobuf, SQL, Golang
frontend change? design, UX performance, codebase architecture
3rd agent auto-checks PRs with not addressed comments, and pushes to the branch with the fixes.
4th agent checks for any PRs not yet approved or with rebasing conflicts or not green CI. it babysits them until everything is happy days
5th agent reminds me what agents are idle :joy:

can we do this?
DISCUSSION_PROMPT
_discussion_prompt=${_discussion_prompt%$'\n'}
printf '%s' "$(jq -nc --arg sid "$_discussion_sid" --arg prompt "$_discussion_prompt" \
  '{hook_event_name:"UserPromptSubmit",session_id:$sid,prompt:$prompt}')" \
  | CLAUDE_SESSION_ID="$_discussion_sid" "$INTENT_SCRIPT" >/dev/null
if [ ! -s "$_discussion_dir/task-endpoint" ]; then
  echo "  PASS  wrapped workflow feasibility discussion does not request delivery"
  PASS=$((PASS + 1))
else
  echo "  FAIL  wrapped workflow feasibility discussion requests $(cat "$_discussion_dir/task-endpoint")"
  FAIL=$((FAIL + 1)); ERRORS="$ERRORS\n  FAIL: discussion-only delivery endpoint"
fi
_discussion_cwd=$(mktemp -d)
pushd "$_discussion_cwd" >/dev/null
CLAUDE_SESSION_ID="$_discussion_sid" run_hook_eval \
  "$REPO_ROOT/.claude/hooks/lifecycle-stop.sh" \
  "$(jq -nc --arg sid "$_discussion_sid" \
    '{hook_event_name:"Stop",session_id:$sid,last_assistant_message:"Feasibility explained; no changes requested."}')" 0 \
  "discussion can finish without Git publication or a PR"
popd >/dev/null
rm -rf "$_discussion_cwd"
rm -rf "$_discussion_dir"

# Exercise endpoint transitions through Codex's session-id path as well.
_transition_sid="intent-transition-eval-$$"
_transition_dir="/tmp/hook-session-${_transition_sid}"
# Parse all fixtures in one jq call. JSON-encoded prompts keep tabs and newlines
# out of the columns; a paused question must not owe an action status.
IFS= read -r -d '' _transition_input <<'ENDPOINT_TRANSITIONS' || :
{"name":"a command listed below prose does not grant author intent","expected":"none","prompt":"The menu contains:\n/work"}
{"name":"setup whitespace does not hide the author command","expected":"pr","prompt":"<system_instruction>Current workspace.</system_instruction>\n\n  /work draft PR"}
{"name":"leading whitespace does not hide read-only review","prior":"pr","expected":"none","prompt":"\n  /review fix missing invalidation"}
{"name":"author entry point resumes current work through push","expected":"push","prompt":"/work"}
{"name":"author entry point accepts a requested draft PR","expected":"pr","prompt":"/work draft PR"}
{"name":"namespaced author entry point accepts a draft PR","expected":"pr","prompt":"/frontend-skills:work draft PR"}
{"name":"author entry point preserves a local stop","expected":"local","prompt":"/work fix the cache, do not commit or push"}
{"name":"author entry point preserves commit-only","expected":"commit","prompt":"/work commit"}
{"name":"author entry point preserves full delivery","expected":"ship","prompt":"/work ship it"}
{"name":"review entry point clears stale delivery","prior":"push","expected":"none","prompt":"/review the cache fix"}
{"name":"deep review does not execute a defect description","expected":"none","prompt":"/review --deep fix missing cache invalidation"}
{"name":"namespaced review remains read-only","prior":"pr","expected":"none","prompt":"/frontend-skills:review fix missing cache invalidation"}
{"name":"a design question clears stale delivery","prior":"pr","expected":"none","prompt":"What should our command menu show before typing?"}
{"name":"other products' actions are not a build request","expected":"none","prompt":"How do other apps add and remove team members?"}
{"name":"a pattern choice is not an edit","expected":"none","prompt":"Which pattern should we use to add a team member?"}
{"name":"a design question can describe a destructive action","expected":"none","prompt":"What is the best way to remove a workspace?"}
{"name":"asking how to edit a toolbar is not an edit","prior":"push","expected":"none","prompt":"How can I add filters without cluttering this toolbar?"}
{"name":"a sequence inside a question is not a delivery request","expected":"none","prompt":"How do other apps add tags then remove them?"}
{"name":"researching a quoted prompt cannot authorize publication","prior":"pr","expected":"none","prompt":"Research this prompt: implement a menu, then open a draft PR."}
{"name":"a transcript in a research task does not authorize edits","expected":"none","prompt":"Research this transcript: compare patterns. Then build and push our picker."}
{"name":"research about publication does not create a PR","expected":"none","prompt":"Research how to commit and open a draft PR."}
{"name":"handoff instructions do not create a PR","expected":"none","prompt":"/ui-research Give me a prompt to implement and open a draft PR."}
{"name":"researching a flow does not implement it","prior":"push","expected":"none","prompt":"Please research how apps build a command palette."}
{"name":"comparing UI patterns stays read-only","expected":"none","prompt":"Compare ways to add filters to a table."}
{"name":"paired action labels are not instructions","expected":"none","prompt":"Compare the commit and push buttons."}
{"name":"paired design actions remain research","expected":"none","prompt":"Research add and remove flows in team settings."}
{"name":"research can refer to an edit without authorizing it","expected":"none","prompt":"/frontend-skills:ui-research Should we add a confirmation dialog?"}
{"name":"a prompt for another agent is not implementation","prior":"pr","expected":"none","prompt":"/ui-research Give me a handoff prompt to implement a picker."}
{"name":"a handoff needs no manual command","prior":"push","expected":"none","prompt":"Write a handoff prompt to build the menu."}
{"name":"writing a handoff after comparing does not implement it","expected":"none","prompt":"Compare these menus, then write a prompt for another agent to implement ours."}
{"name":"reframing before a handoff still returns only a prompt","prior":"pr","expected":"none","prompt":"Reframe the menu decision, then write a handoff prompt to implement it."}
{"name":"quoted UI copy cannot request delivery","prior":"ship","expected":"none","prompt":"/ui-research Compare “Save, then open a draft PR” with “Save”."}
{"name":"quoted UI copy cannot escalate an explicit update","expected":"push","prompt":"Compare “Save, then open a draft PR” with “Save”, then update ours."}
{"name":"a sequence of operations within one question stays read-only","expected":"none","prompt":"How do other apps add tags, then remove them?"}
{"name":"general research stays read-only","expected":"none","prompt":"/research How do I update the API client?"}
{"name":"research can precede explicitly requested local implementation","expected":"local","prompt":"Research how apps handle empty states, then implement ours. Do not push."}
{"name":"an explicit build survives research first","expected":"push","prompt":"Compare menu patterns and implement the best fit."}
{"name":"a direct build after a how-to is not a list of steps","expected":"push","prompt":"Research how to handle the empty state and then build ours."}
{"name":"research and a requested build share the same endpoint","expected":"push","prompt":"Research how apps handle invites and implement the best fit."}
{"name":"a politely phrased compound request is still a build","expected":"push","prompt":"Could you compare these patterns and implement the best fit?"}
{"name":"research plus an explicit update keeps a local stop","expected":"local","prompt":"Compare our menu with other apps and update ours. Do not commit."}
{"name":"the research subject cannot escalate a build to a PR","expected":"push","prompt":"Research how to open a draft PR, then build the dialog."}
{"name":"shipping terminology does not escalate the follow-up","expected":"push","prompt":"Research how apps ship updates. Implement the best flow."}
{"name":"a follow-up sentence can request a local edit","expected":"local","prompt":"What should our menu show? Implement it but do not push."}
{"name":"a multiline comparison can still request delivery","expected":"pr","prompt":"Research how other apps handle search.\nThen build ours and open a draft PR."}
{"name":"an explicit draft remains the author endpoint","expected":"pr","prompt":"/work Research how other apps handle invites, then implement our flow and open a draft PR."}
{"name":"review entry point can explicitly authorize repair","expected":"push","prompt":"/review this, then fix the regression"}
{"name":"explaining the author command remains read-only","expected":"none","prompt":"Explain /work and how to push"}
{"name":"learning a delivery sequence does not execute it","prior":"pr","expected":"none","prompt":"Could you teach me how to commit and push?"}
{"name":"a quiz clears stale delivery even without action words","prior":"ship","expected":"none","prompt":"Quiz me on cache invalidation"}
{"name":"a drill can describe PR creation","expected":"none","prompt":"Drill me on how to open a draft PR"}
{"name":"a mastery request is not implementation","expected":"none","prompt":"Help me master git rebase"}
{"name":"a tutoring topic is not a request to edit","expected":"none","prompt":"Tutor me on how to fix flaky tests"}
{"name":"a request to be taught a repair is not the repair","expected":"none","prompt":"I want you to teach me how to fix a bug."}
{"name":"a direct tutor invocation treats commands as subject matter","expected":"none","prompt":"/socratic-tutor build, commit and push"}
{"name":"numbered tutor arguments are examples, not actions","expected":"none","prompt":"/socratic-tutor 1. Add a file. 2. Push it"}
{"name":"a namespaced lesson does not authorize delivery","prior":"push","expected":"none","prompt":"/frontend-skills:socratic-tutor how to ship it"}
{"name":"a Codex tutor invocation does not create a PR","expected":"none","prompt":"$frontend-skills:socratic-tutor how to create a PR"}
{"name":"using a named tutor treats a git exercise as data","expected":"none","prompt":"Use /socratic-tutor to teach me how to commit and push"}
{"name":"a polite Codex invocation can contain delivery instructions","prior":"pr","expected":"none","prompt":"Could you please use $socratic-tutor to drill me on how to ship it?"}
{"name":"a named tutor accepts a colon before the exercise","expected":"none","prompt":"Use /socratic-tutor: fix conflict markers then ship it."}
{"name":"whitespace in a quiz request cannot turn an exercise into a push","expected":"none","prompt":"Quiz\tme on how to commit and push"}
{"name":"the skill router can request a quiz without publication","prior":"ship","expected":"none","prompt":"/ask-ben quiz me on how to create a PR"}
{"name":"a namespaced router accepts a polite quiz request","expected":"none","prompt":"/frontend-skills:ask-ben could you quiz me on how to fix a race?"}
{"name":"live workspace practice keeps delivery verbs in the lesson","expected":"none","prompt":"/teach Quiz me on how to commit and push"}
{"name":"a polite workspace drill is not a git command","expected":"none","prompt":"$frontend-skills:teach please drill me on how to commit and push"}
{"name":"restoring a tutor map does not execute its examples","prior":"pr","expected":"none","prompt":"Resume from: socratic-tutor\nTopic: git\nCommit and push the change"}
{"name":"the entire saved tutor block is data","expected":"none","prompt":"Resume from: socratic-tutor. Commit and push."}
{"name":"the tutor marker may follow the resume label","expected":"none","prompt":"Resume from:\nsocratic-tutor\nTopic: fix a bug"}
{"name":"a pasted exercise is not a command","prior":"pr","expected":"none","prompt":"Quiz me on this:\nBuild the release; push the tag"}
{"name":"a multi-sentence tutor example cannot authorize publication","expected":"none","prompt":"Teach me this example: Build a tag. Push it."}
{"name":"a list of lesson steps is not a follow-up","expected":"none","prompt":"Teach me the release steps: build; commit; push"}
{"name":"numbered steps in a lesson are not new commands","expected":"none","prompt":"Teach me the steps 1. Add a file 2. Commit and push."}
{"name":"a versioned topic still allows a separate follow-up with a local stop","expected":"local","prompt":"Quiz me on React 19. Then fix the bug locally, do not push."}
{"name":"the router namespace does not hide a separate local repair","expected":"local","prompt":"/frontend-skills:ask-ben Quiz me on shell syntax. Then fix this locally; don't commit."}
{"name":"non-tutoring workspace edits keep their endpoint","expected":"local","prompt":"/teach update my mission locally, do not commit"}
{"name":"implementing a tutor is author work","expected":"push","prompt":"Implement a quiz me button for the tutor"}
{"name":"a skill path is not a tutor invocation","expected":"push","prompt":"/socratic-tutor/SKILL.md: fix the example"}
{"name":"explanation clears a stale PR endpoint","prior":"pr","expected":"none","prompt":"can you explain what happened here? why are we stuck"}
{"name":"restating a goal does not authorize its implementation","prior":"pr","expected":"none","prompt":"Can you restate what I want to build and fix in your own words?"}
{"name":"a request for understanding clears stale delivery","prior":"push","expected":"none","prompt":"In your own words, what problem am I trying to fix?"}
{"name":"a vocabulary question is not an edit","prior":"pr","expected":"none","prompt":"What do you call a job that can safely retry an update?"}
{"name":"asking for a name clears old delivery even without an action verb","prior":"ship","expected":"none","prompt":"What is this called?"}
{"name":"a term question can describe a sequence of actions","prior":"pr","expected":"none","prompt":"What's the term for a job that can write, commit and push twice safely?"}
{"name":"a typographic apostrophe does not change a vocabulary question","prior":"pr","expected":"none","prompt":"What’s the term for a retry that does not duplicate a write?"}
{"name":"a hypothetical action is not delivery","prior":"ship","expected":"none","prompt":"What happens if I push a change?"}
{"name":"a problem statement can mention a repair","prior":"push","expected":"none","prompt":"What problem am I trying to fix?"}
{"name":"a runtime walkthrough can mention author actions","prior":"pr","expected":"none","prompt":"How does the release task build and push the image?"}
{"name":"a history question is not PR authorization","prior":"push","expected":"none","prompt":"Why did we open a PR instead of changing main?"}
{"name":"catch-up is not permission to resume","prior":"ship","expected":"none","prompt":"Catch me up on the importer fix"}
{"name":"a diagnosis request does not authorize repair","prior":"ship","expected":"none","prompt":"Diagnose why the build fails on retries"}
{"name":"explicit repair after diagnosis still delivers","expected":"push","prompt":"Diagnose the failed build and fix it"}
{"name":"a diagnosis can explicitly request a repair after a why clause","expected":"push","prompt":"Diagnose why the deploy fails and fix it"}
{"name":"diagnosing a quoted task cannot start delivery","prior":"pr","expected":"none","prompt":"Diagnose the task named \"build and ship it\""}
{"name":"explaining a sequence of operations does not run them","prior":"pr","expected":"none","prompt":"Explain how the job can build, commit and push safely"}
{"name":"a how-to question with ordered verbs is not delivery","prior":"pr","expected":"none","prompt":"How do we build then push release images?"}
{"name":"a direct follow-up does not inherit the endpoint being explained","expected":"push","prompt":"Why did we open a draft PR? Then fix the importer"}
{"name":"an explanation does not change the following endpoint","expected":"push","prompt":"Explain why we open a PR, then fix the tests"}
{"name":"a task description can contain multiple verbs without a colon","prior":"ship","expected":"none","prompt":"Reframe my request to add retries and ship it"}
{"name":"a brief can describe a delivery endpoint before an explicit action","expected":"push","prompt":"Restate how to ship the build, then fix the docs"}
{"name":"the subject of a rewrite can contain delivery commands","prior":"pr","expected":"none","prompt":"Please rephrase \"fix the tests and ship it\" in your own words"}
{"name":"single-quoted tasks are subject matter","expected":"none","prompt":"Reframe 'fix it and ship it'"}
{"name":"quoted delivery cannot escalate a follow-up","expected":"push","prompt":"Reframe \"fix it and ship it\", then implement it"}
{"name":"smart quotes protect the same subject","expected":"push","prompt":"Reframe “fix it and ship it”, then implement it"}
{"name":"explaining a quoted brief never executes its instructions","prior":"pr","expected":"none","prompt":"Explain \"add retries and ship it\" in simple terms"}
{"name":"reviewing quoted action words is read only","prior":"pr","expected":"none","prompt":"Review the \"fix and push\" plan"}
{"name":"asking for better wording does not start the task","prior":"pr","expected":"none","prompt":"Can you rewrite my brief: implement retries and ship it?"}
{"name":"an explicit framing command is still an artifact","prior":"pr","expected":"none","prompt":"/frontend-skills:poteto-reframe fix stale writes and push"}
{"name":"a standalone framing command clears an earlier endpoint","prior":"ship","expected":"none","prompt":"/poteto-in-your-own-words"}
{"name":"reframing an embedded brief never executes it","prior":"ship","expected":"none","prompt":"Reframe this request: add retries and open a draft PR"}
{"name":"a pasted brief on the next line is not a follow-up","prior":"pr","expected":"none","prompt":"Reframe this request\nFix the importer, then open a draft PR."}
{"name":"a direct implementation after framing keeps a later commit-only stop","expected":"commit","prompt":"Restate the goal, then implement it.\nCommit the fix."}
{"name":"sharpening a brief returns only a brief","prior":"push","expected":"none","prompt":"Sharpen this task: fix the importer and ship it"}
{"name":"framing before an explicit local implementation respects the stop","expected":"local","prompt":"Reframe this, then implement it. Do not push."}
{"name":"framing before explicit delivery retains that endpoint","expected":"pr","prompt":"Restate the goal, then open a draft PR"}
{"name":"framing as a first step still allows authoring","expected":"push","prompt":"Restate the goal and implement it"}
{"name":"an author request can include reframing","expected":"push","prompt":"Implement retries and reframe the error message"}
{"name":"a user-facing bug report can request a direct fix","expected":"push","prompt":"Fix duplicate orders"}
{"name":"a build request containing a question retains its endpoint","expected":"push","prompt":"Fix the importer and tell me why we got duplicates"}
{"name":"planning a PR is not creating one","prior":"pr","expected":"none","prompt":"Plan how to create a draft PR"}
{"name":"reviewing ship instructions is read-only","prior":"ship","expected":"none","prompt":"Review this transcript: ship it; create a PR"}
{"name":"explaining commit instructions is read-only","prior":"commit","expected":"none","prompt":"Explain this: commit the fix"}
{"name":"injected setup does not authorize a PR","expected":"push","prompt":"<system_instruction>After you open a PR, check out its branch.</system_instruction>\nPlease fix the hook"}
{"name":"hook feedback preserves rather than escalates delivery","prior":"push","expected":"push","prompt":"<hook_prompt hook_run_id=\"stop:81\">Create a PR NOW; ship it.</hook_prompt>"}
{"name":"fenced examples do not authorize delivery","expected":"none","prompt":"Here is the current behavior:\n```text\nship it\ncreate a PR\n```\nWhat does this do?"}
{"name":"quoted examples do not authorize delivery","expected":"none","prompt":"> create a PR\nWhat does this mean?"}
{"name":"fenced examples cannot escalate a real fix to PR","expected":"push","prompt":"Please fix intent detection.\n~~~text\ncreate a PR\n~~~"}
{"name":"an explicit action survives a trailing feasibility question","expected":"push","prompt":"Implement the workflow.\nCan we do this?"}
{"name":"an explicit PR request survives a trailing question","expected":"pr","prompt":"Open a draft PR.\nCan we do this?"}
{"name":"a feasibility question can follow prose on the same line","expected":"none","prompt":"My method is to create a PR. Can we do this?"}
{"name":"review followed by implementation still delivers","expected":"push","prompt":"Review this and fix the regression"}
{"name":"an explicit compound action survives a trailing question","expected":"push","prompt":"Review this, then fix it.\nCan we do this?"}
{"name":"an explanation followed by an explicit repair still delivers","expected":"push","prompt":"Explain how it works, then fix the regression"}
{"name":"review followed by PR creation still delivers","expected":"pr","prompt":"Review this, then open a draft PR"}
{"name":"review and PR creation still delivers","expected":"pr","prompt":"Review this and open a draft PR"}
{"name":"reviewing a change with an infinitive preserves explicit delivery","expected":"pr","prompt":"Review the change to fix ordering and open a draft PR"}
{"name":"review followed by commit honors its endpoint","expected":"commit","prompt":"Review this, then commit the fix"}
{"name":"review followed by go still ships","expected":"ship","prompt":"Review this, then /go"}
{"name":"review followed by publication alias still creates a PR","expected":"pr","prompt":"Review this, then /commit-push-pr"}
{"name":"explanation of publication stays read-only","expected":"none","prompt":"Explain how to create a PR and push it"}
{"name":"an unrelated follow-up preserves pending delivery","prior":"pr","expected":"pr","prompt":"Use the existing fixture"}
{"name":"judgment is not publication authority","expected":"push","prompt":"Fix the stale preview. Use your best judgment."}
{"name":"persistence preserves the active stop","prior":"local","expected":"local","prompt":"Do not stop; keep going until done"}
{"name":"a PR follow-up retains its required evidence","prior":"pr","expected":"pr","prompt":"fix CI"}
{"name":"a rebase keeps maintenance on the existing PR","prior":"ship","expected":"ship","prompt":"Rebase."}
{"name":"punctuation does not retire an unfinished PR","prior":"pr","expected":"pr","prompt":"Rebase, please."}
{"name":"combined repairs retain the same PR","prior":"pr","expected":"pr","prompt":"Please rebase and fix CI."}
{"name":"implicit work cannot widen a local stop","prior":"local","expected":"local","prompt":"Add the missing regression test."}
{"name":"a polite CI repair still honors a local stop","prior":"local","expected":"local","prompt":"Fix CI, please."}
{"name":"a resumed workflow respects its local stop","prior":"local","expected":"local","prompt":"/work"}
{"name":"implicit work cannot widen a commit-only stop","prior":"commit","expected":"commit","prompt":"Fix the failed check."}
{"name":"an explicit delivery request can replace a narrower stop","prior":"local","expected":"push","prompt":"Push it now."}
{"name":"a fresh CI repair authorizes push, not a PR","expected":"push","prompt":"fix CI"}
{"name":"a new local stop overrides pending delivery","prior":"pr","expected":"local","prompt":"Fix CI, keep this local"}
{"name":"local only means no implicit push","expected":"local","prompt":"Implement the filter. Local only."}
{"name":"commit and no push retain the commit endpoint","expected":"commit","prompt":"Fix the filter, then commit. No push."}
{"name":"a new no-commit stop cancels a pending PR","prior":"pr","expected":"local","prompt":"No commit, please."}
{"name":"a negated push cancels pending publication","prior":"pr","expected":"local","prompt":"Do not push yet."}
{"name":"explicitly local repair is local","expected":"local","prompt":"Fix this locally."}
{"name":"push without PR honors the push","expected":"push","prompt":"Fix CI and push. No PR."}
{"name":"explicit stop cannot turn into a ship via a short repair","prior":"local","expected":"local","prompt":"fix CI"}
{"name":"a fresh local resume never publishes","prior":"local","expected":"local","prompt":"continue where you left off"}
{"name":"unblocking alone is not a push request","prior":"local","expected":"local","prompt":"Please unblock yourself."}
{"name":"a contradictory draft request cancels stale publication","prior":"pr","expected":"none","prompt":"Open a draft PR, but do not push."}
{"name":"keep going does not defeat a no-push stop","prior":"push","expected":"local","prompt":"Keep going. No push."}
{"name":"a future PR does not authorize one now","prior":"pr","expected":"push","prompt":"Fix the bug; no PR yet."}
{"name":"a standalone PR cancellation retires the stale endpoint","prior":"pr","expected":"none","prompt":"No PR yet."}
{"name":"a PR cancellation cannot widen a narrower stop","prior":"local","expected":"local","prompt":"No PR please."}
{"name":"unblocking does not override a no-push instruction","prior":"pr","expected":"local","prompt":"Please unblock yourself, no push."}
{"name":"no-push flag is stricter than the default build stop","expected":"local","prompt":"/work fix the failing test --no-push"}
{"name":"without pushing is an explicit stop","prior":"push","expected":"local","prompt":"Fix this without pushing."}
{"name":"advice about rebasing is not a rebase request","prior":"push","expected":"none","prompt":"Should we rebase before we fix CI?"}
{"name":"a pasted essay asking for an opinion is not delivery","prior":"pr","expected":"none","prompt":"Wdyt of this\n\nWe ship more often when teams fix feedback early."}
{"name":"a statement about shipping is not an instruction","expected":"none","prompt":"I ship more frequently on Fridays."}
{"name":"a direct request to deliver still ships","expected":"ship","prompt":"Please ship it."}
{"name":"a real compound request still ships","expected":"ship","prompt":"Fix this, then ship it."}
{"name":"no-commit flag takes priority over commit","expected":"local","prompt":"Commit the diff --no-commit"}
{"name":"a just-explain follow-up stays read-only","prior":"ship","expected":"none","prompt":"Just explain why we should fix this and push."}
{"name":"a quoted request in a question stays read-only","prior":"push","expected":"none","prompt":"What does \"fix CI, then open a PR\" mean?"}
{"name":"a commit-only stop is narrower than persistence","expected":"commit","prompt":"Fix the filter, then commit only. Use your best judgment."}
{"name":"do not escalate a question about prior work","prior":"pr","expected":"none","prompt":"Why did you change the package manifest?"}
{"name":"a question may explicitly request action too","expected":"pr","prompt":"Why did this fail? Fix it and open a draft PR."}
{"name":"a concurrent question does not cancel a pending local stop","prior":"local","expected":"local","prompt":"Please keep going"}
{"name":"an explicit draft still wins with a persistence cue","expected":"pr","prompt":"Open a draft PR. Do not stop until done."}
{"name":"a status-only lookup does not renew delivery","prior":"pr","expected":"none","prompt":"Status only. Why did the fix fail?"}
{"name":"read-only questions about an action are not permission","prior":"push","expected":"none","prompt":"Read-only. Is it safe to rebase this change?"}
{"name":"a no-edits request clears the author endpoint","prior":"pr","expected":"none","prompt":"No edits. Can you review this fix?"}
{"name":"a polite no-change instruction is still read-only","prior":"pr","expected":"none","prompt":"No changes please."}
{"name":"a status check must not finish stale delivery","prior":"pr","expected":"none","prompt":"Just check status. Do not make changes."}
{"name":"an explicit read-only follow-up cancels delivery","prior":"ship","expected":"none","prompt":"Keep it read-only."}
{"name":"typographic apostrophes still cancel changes","prior":"pr","expected":"none","prompt":"Don’t touch anything; just tell me if it’s ready."}
{"name":"a scoped exception is not a global cancellation","expected":"push","prompt":"Implement the filter. Don't make changes to the service."}
{"name":"discussing integration depth does not request delivery","expected":"none","prompt":"Can we choose how deeply to integrate this? I don’t want to introduce changes yet."}
{"name":"pasted advice is not an implicit push","expected":"none","prompt":"Our guide shows how to fix a failing build without adding more tools."}
{"name":"the artifact itself can describe a forbidden change","expected":"none","prompt":"A guide to build verification. Learn the checks from the base, never from the pull request’s changes."}
{"name":"a read-only component is not a stop instruction","expected":"push","prompt":"Fix the read-only setting. No changes to docs."}
{"name":"a plural no-commit stop still binds","expected":"local","prompt":"Implement the change. No commits or pushes."}
{"name":"a plural no-push stop still binds","expected":"local","prompt":"Update the parser. No pushes."}
{"name":"a request to keep all work local still binds","expected":"local","prompt":"Fix the test but keep all work local."}
{"name":"leading draft endpoint in a normal ticket brief","expected":"pr","prompt":"Draft PR. Preserve filters on refresh and Back. Keep it draft; no merge."}
{"name":"ready PRs reach the same evidence gate as drafts","expected":"pr","prompt":"Please open a ready PR."}
{"name":"filing a draft is publication","expected":"pr","prompt":"File a draft pull request."}
{"name":"explicit PR publication after an edit","expected":"pr","prompt":"Fix the issue, then publish a PR."}
{"name":"a request to raise a PR is not just a push","expected":"pr","prompt":"Could you raise a PR?"}
{"name":"submitting a PR needs proof too","expected":"pr","prompt":"Submit a pull request."}
{"name":"opening a numbered PR for inspection is not publication","prior":"push","expected":"none","prompt":"Open PR #7 for review."}
{"name":"body-only edits do not request a source push","prior":"push","expected":"none","prompt":"Update the PR body."}
{"name":"a body edit can precede an explicit publishing command","expected":"pr","prompt":"Update the PR description, then submit a draft PR."}
{"name":"the file-pr entry point requires evidence","expected":"pr","prompt":"/file-pr --draft"}
{"name":"namespaced Codex skill applies the same endpoint","expected":"pr","prompt":"$frontend-skills:file-pr"}
{"name":"namespaced delivery applies the same endpoint","expected":"pr","prompt":"/frontend-skills:commit-push-pr"}
{"name":"namespaced push-only delivery needs no PR","expected":"push","prompt":"/frontend-skills:commit-push-pr --no-pr"}
{"name":"mentioning a publication skill is not invoking it","expected":"none","prompt":"The guide uses /file-pr and /commit-push-pr."}
{"name":"an open PR is not a publication command","expected":"push","prompt":"Fix the open PR counter."}
{"name":"PR copy remains an artifact","expected":"none","prompt":"Create a ready PR description."}
{"name":"an authored request can specify its delivery","expected":"pr","prompt":"I want you to open a PR for this change."}
{"name":"queue triage is not publication","prior":"pr","expected":"none","prompt":"Which open PRs need me? Confirm checks and ownership. No writes, retries or watches."}
{"name":"a status question suspends checks without granting a later push","prior":"local","pause":"Status only. Why did the build fail?","expected":"local","prompt":"Fix CI."}
{"name":"an explicit resume restores a paused limit, not a push","prior":"commit","pause":"What failed?","expected":"commit","prompt":"Catch me up and continue."}
{"name":"resuming after a status check cannot revive publication","prior":"pr","pause":"What failed?","expected":"none","prompt":"Catch me up and continue."}
{"name":"a new stop narrows a catch-up and resume","prior":"pr","expected":"local","prompt":"Catch me up, then resume, but do not push."}
{"name":"read-only still wins over a resume","prior":"pr","expected":"none","prompt":"Catch me up, then resume. Read only."}
{"name":"a paused commit-only task does not silently widen","prior":"commit","pause":"Explain the failure.","expected":"commit","prompt":"Rebase."}
{"name":"a question cannot resurrect PR publication","prior":"pr","pause":"Read only.","expected":"push","prompt":"Fix CI."}
{"name":"the owner can explicitly lift a paused local stop","prior":"local","pause":"Review this.","expected":"push","prompt":"Push the result."}
{"name":"a no-push interruption narrows the pending PR","prior":"pr","pause":"Review the patch. No push.","expected":"local","prompt":"Fix CI."}
{"name":"a negative PR flag does not lift local-only work","prior":"local","expected":"local","prompt":"/work fix the tests --no-pr"}
{"name":"a negative flag alone cannot authorize a push","expected":"none","prompt":"--no-pr"}
{"name":"a standalone veto cancels stale delivery","prior":"pr","expected":"none","prompt":"Don't fix this yet."}
{"name":"a publication stop is local","prior":"pr","expected":"local","prompt":"Fix the test. Do not publish yet."}
{"name":"a local repair keeps its stop through a courtesy suffix","prior":"pr","expected":"local","prompt":"Fix CI locally, please."}
{"name":"a question about past work is not a new action","prior":"pr","expected":"none","prompt":"Did we update the fixture?"}
{"name":"a tentative question about a choice is not an action","prior":"pr","expected":"none","prompt":"Can we change the page?"}
{"name":"a direct request without a question remains an action","expected":"push","prompt":"Can we update the empty state to match this example"}
{"name":"an explicit draft request can follow a question","expected":"pr","prompt":"Can we make it smaller? Draft a PR, please."}
{"name":"polite analysis does not imply an edit","prior":"push","expected":"none","prompt":"Can you please explain why this fix failed?"}
{"name":"a compound improvement request remains action work","expected":"push","prompt":"Can you please analyze this and improve the test?"}
{"name":"a mid-task commit boundary narrows publication","prior":"pr","expected":"commit","prompt":"Fix it, then stop after the commit."}
{"name":"an affirmative instruction is not a status question","expected":"pr","prompt":"Do this. Draft PR."}
{"name":"a short confirmation can explicitly name the next stop","expected":"pr","prompt":"OK, draft PR."}
{"name":"a compound fix may end in a direct draft request","expected":"pr","prompt":"Fix the broken link and draft PR."}
{"name":"drafting a title is not a draft PR","prior":"pr","expected":"none","prompt":"Draft a PR title for the fix."}
{"name":"PR summary copy is not a source write","prior":"push","expected":"none","prompt":"Write a PR summary for this change."}
{"name":"a polite request can name a new description","expected":"none","prompt":"Can you please create a new pull request description?"}
{"name":"a commit message is text, not a commit","prior":"commit","expected":"none","prompt":"Draft a commit message for this fix."}
{"name":"a user asking for a PR body does not authorize publication","prior":"pr","expected":"none","prompt":"Draft PR body. Mention the missing-case fix."}
{"name":"an implementation can also request PR text","expected":"push","prompt":"Fix the stale filter and draft a PR description."}
{"name":"mentioning the review experience does not create a PR","expected":"push","prompt":"Fix the demo to make PR review easier."}
{"name":"publishing separately from drafting the copy remains explicit","expected":"pr","prompt":"Write a PR summary, then open a draft PR."}
{"name":"editing validation is still implementation","expected":"push","prompt":"Fix the commit message validation."}
{"name":"a read-only interruption can narrow pending work to local","prior":"pr","pause":"Status only. Keep it local.","expected":"local","prompt":"Fix CI."}
{"name":"a paused local-only instruction binds after a review","prior":"push","pause":"Review this patch. Local only.","expected":"local","prompt":"Rebase."}
{"name":"improve in command position requests implementation","expected":"push","prompt":"Improve the review guidance."}
{"name":"improve in a statement is not a new command","expected":"none","prompt":"These changes improve the review experience."}
{"name":"a negative publication flag on a delivery command requests only the branch","expected":"push","prompt":"/commit-push-pr --no-pr"}
{"name":"an immediate rebase question stays read-only","expected":"none","prompt":"Do you think we should rebase?"}
ENDPOINT_TRANSITIONS
_transition_cases=$(jq -er --arg sid "$_transition_sid" '
  def event: {hook_event_name:"UserPromptSubmit", session_id:$sid, prompt:.} | tojson;
  [(.prior // "-"), .expected, .name, (if .pause then .pause | event else "-" end), (.prompt | event)]
  | join("\t")
' <<< "$_transition_input")
while IFS=$'\t' read -r _prior _expected _name _pause _event; do
  rm -rf "$_transition_dir"
  mkdir -p "$_transition_dir"
  [ "$_prior" = "-" ] || printf '%s\n' "$_prior" > "$_transition_dir/task-endpoint"
  if [ "$_pause" != "-" ]; then
    CLAUDE_SESSION_ID="" CODEX_SESSION_ID="$_transition_sid" "$INTENT_SCRIPT" <<< "$_pause" >/dev/null
    if [ -s "$_transition_dir/task-endpoint" ]; then
      echo "  FAIL  $_name (action endpoint still active during interruption)"
      FAIL=$((FAIL + 1)); ERRORS="$ERRORS\n  FAIL: $_name"
      continue
    fi
  fi
  CLAUDE_SESSION_ID="" CODEX_SESSION_ID="$_transition_sid" "$INTENT_SCRIPT" <<< "$_event" >/dev/null
  _actual=none
  if [ -s "$_transition_dir/task-endpoint" ]; then
    IFS= read -r _actual < "$_transition_dir/task-endpoint" || true
  fi
  if [ "$_actual" = "$_expected" ]; then
    echo "  PASS  $_name"
    PASS=$((PASS + 1))
  else
    echo "  FAIL  $_name (expected $_expected, got $_actual)"
    FAIL=$((FAIL + 1)); ERRORS="$ERRORS\n  FAIL: $_name"
  fi
done <<< "$_transition_cases"
unset _transition_cases _transition_input
rm -rf "$_transition_dir"

# Pasted logs must not interrupt first-line detection under pipefail.
mkdir -p "$_transition_dir"
printf 'pr\n' > "$_transition_dir/task-endpoint"
jq -nc --arg sid "$_transition_sid" \
  '{hook_event_name:"UserPromptSubmit",session_id:$sid,prompt:("Explain why this fails\n" + ("context\n" * 16384))}' \
  | CLAUDE_SESSION_ID="" CODEX_SESSION_ID="$_transition_sid" "$INTENT_SCRIPT" >/dev/null
if [ ! -s "$_transition_dir/task-endpoint" ]; then
  echo "  PASS  long read-only context clears stale delivery without an early pipe exit"
  PASS=$((PASS + 1))
else
  echo "  FAIL  long read-only context retains stale delivery"
  FAIL=$((FAIL + 1)); ERRORS="$ERRORS\n  FAIL: long prompt endpoint transition"
fi
rm -rf "$_transition_dir"

run_hook_eval "$INTENT_SCRIPT" \
  '{"hook_event_name":"PostToolUse","prompt":"fix the bug"}' 0 \
  "non-UserPromptSubmit event exits cleanly"

rm -rf "$_dir" "$_rebase_dir" "$_upgrade_dir" "$_standing_dir" "$_override_negative_dir" "$_override_review_dir" "$_pr_dir" "/tmp/hook-session-${_artifact_sid}"

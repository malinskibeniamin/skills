# Check the published instructions and handoffs. Endpoint behavior lives in test-intent-detect.sh.
tutor="$REPO_ROOT/socratic-tutor"
run_content_eval "$REPO_ROOT/.claude-plugin/plugin.json" '"\./socratic-tutor/"' \
  "the tutor is registered, not just a loose skill directory"
run_content_eval "$REPO_ROOT/codex-skills/socratic-tutor/SKILL.md" '^description: .*teach me.*quiz me.*one-off' \
  "discovery distinguishes tutoring requests from one-off explanations"
run_content_eval "$REPO_ROOT/teach/SKILL.md" '^disable-model-invocation: true$' \
  "workspace lessons still require explicit invocation"
for entry in ask-ben/SKILL.md teach/SKILL.md shared/POTETO-NATIVE.md; do
  run_content_eval "$REPO_ROOT/$entry" '\(\.\./socratic-tutor/SKILL\.md\)' \
    "$entry routes practice to the canonical tutor"
done
run_content_eval "$tutor/SKILL.md" 'one question at a time' "tutor waits for the learner"
run_content_eval "$tutor/SKILL.md" 'independent checks.*recall' "promotion requires recall, not coverage"
run_content_eval "$tutor/SKILL.md" 'resume from: socratic-tutor' "saved state uses the read-only resume marker"
run_content_eval "$tutor/SKILL.md" 'janestreet/agent_skills/blob/[0-9a-f]{40}/socratic-tutor/SKILL.md' \
  "adaptation identifies the reviewed source"
run_content_eval "$tutor/LICENSE" 'Copyright \(c\) 2026 Jane Street Group, LLC' \
  "the MIT notice ships with the tutor"

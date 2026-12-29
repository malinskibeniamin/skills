# Public CLI contracts plus the shipped snapshot and discoverable host guidance.

if python3 "$REPO_ROOT/evals/test-tstack-sync.py" &&
   python3 "$REPO_ROOT/evals/test-tstack-routing.py" &&
   python3 "$REPO_ROOT/scripts/vendor-tstack.py" --check &&
   bash "$REPO_ROOT/scripts/generate-skill-catalog.sh" --check; then
  echo "  PASS  tstack pin, resources, owner preservation and discovery"
  PASS=$((PASS + 1))
else
  echo "  FAIL  tstack vendoring contract"
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: tstack vendoring contract"
fi

# These are public prompt-byte contracts, not claims about model adherence.
run_content_eval "$REPO_ROOT/shared/TSTACK.md" 'Honor requested drafts' 'tstack preserves draft-only requests'
run_content_eval "$REPO_ROOT/shared/TSTACK.md" 'Pushback alone does not authorize changing the title or draft state' 'full-stop keeps PR metadata intact on pushback'
run_content_eval "$REPO_ROOT/shared/TSTACK.md" 'Delegation requires an explicit user request' 'tstack review delegation stays opt-in'
run_content_eval "$REPO_ROOT/shared/TSTACK.md" 'not a readiness gate' 'tstack watcher cannot certify merge readiness'
run_content_eval "$REPO_ROOT/shared/TSTACK.md" 'feedback freshness' 'tstack monitoring uses the host finding-freshness contract'
run_content_eval "$REPO_ROOT/resolve-pr-feedback/REFERENCE.md" 'timestamp alone cannot' 'older unresolved findings remain actionable'
run_content_eval "$REPO_ROOT/shared/TSTACK.md" 'do not replace native watch' 'native watcher failure cannot select background polling'
run_content_eval "$REPO_ROOT/commit-push-pr/REFERENCE.md" 'git range-diff' 'owned rebases compare preserved intent before publication'
run_content_eval "$REPO_ROOT/full-send/SKILL.md" 'TSTACK.md#full-send' 'full-send retains its owner and composes tstack'
run_content_eval "$REPO_ROOT/shared/TSTACK.md" 'A catch-up is read-only' 'catch-up does not authorize delivery or cleanup'
run_content_eval "$REPO_ROOT/tstack-skills/catch-up/SKILL.md" 'provenance only' 'catch-up does not inherit upstream write authorization'
run_content_eval "$REPO_ROOT/ask-ben/SKILL.md" 'tstack-skills/catch-up/SKILL.md' 'the skill router loads the catch-up adapter'
run_content_eval "$REPO_ROOT/commit-push-pr/SKILL.md" 'alternate entry.*not a prerequisite' 'ordinary publication does not recurse into its adapter'

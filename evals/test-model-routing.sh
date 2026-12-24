# Eval-backed model routing and Codex mechanics.

ROUTING="$REPO_ROOT/config/model-routing.json"

run_file_eval "$ROUTING" "model-routing config exists"
run_file_eval "$REPO_ROOT/codex/SKILL.md" "codex skill exists"
run_content_eval "$REPO_ROOT/CLAUDE.md" "config/model-routing.json" "ambient context points to routing data"
run_content_eval "$REPO_ROOT/efficient-frontier/SKILL.md" "config/model-routing.json" "efficient-frontier reads the routing source"
run_content_eval "$REPO_ROOT/efficient-frontier/SKILL.md" "context-ablation" "routing promotion is eval-backed"

if jq -e '.policy == "quality-first"
  and .quality_first.default == {"model": "claude-opus-5-6", "effort": "xhigh"}
  and .quality_first.secondary.model == "gpt-6.3-astra"
  and .quality_first.secondary.effort == "xhigh"
  and .quality_first.hard.model == "gpt-6.3-astra"
  and .quality_first.hard.efforts == ["persistent", "xhigh"]
  and .quality_first.chores.model == "claude-opus-5-6"
  and .quality_first.chores.effort == "xhigh"
  and .quality_first.review.primary == {"model": "gpt-6.3-astra", "effort": "xhigh"}
  and .quality_first.review.secondary == {"model": "claude-opus-5-6", "effort": "xhigh"}
  and (.quality_first.review | has("escalation") | not)
  and .selection.preferred_models == ["claude-opus-5-6", "gpt-6.3-astra"]
  and (.models | keys) == ["claude-opus-5-6", "gpt-6.3-astra"]
  and .models["claude-opus-5-6"].efforts == ["high", "xhigh"]
  and .models["gpt-6.3-astra"].efforts == ["xhigh", "persistent"]
  and (.models as $models | [.quality_first | .. | objects | select(has("model"))
    | . as $route | (.efforts // [.effort])[] | . as $effort
    | $models[$route.model].efforts | index($effort)] | all(. != null))
  and .quality_first.ui_owners == ["claude-opus-5-6"]
  and (.quality_first.ui_policy | has("non_claude_fallback") | not)
  and .efforts.never == ["max"]
  and ([.. | strings | select(. == "max")] | length == 1)
  and .models["claude-opus-5-6"].status == "primary"
  and .models["claude-opus-5-6"].starting_effort == "xhigh"
  and .models["gpt-6.3-astra"].status == "secondary"
  and .models["gpt-6.3-astra"].starting_effort == "xhigh"
  and (.models["gpt-6.3-astra"].work | index("review"))
  and (.models["gpt-6.3-astra"].unavailable | contains("claude-opus-5-6"))
  and ([.models[] | select(.status == "primary")] | length == 1)
  and ([.models[] | .scores | has("cost") and has("intelligence") and has("speed") and has("taste") and has("allowance")] | all)
  and ([.models[].scores[]] | all(. == null))
  and (.scoring.allowance | contains("$200"))
  and .quality_first.ultra.requires_explicit_delegation
  and .model_switch.deny_statuses == ["retired", "unsupported"]
  and .model_switch.warm_cache_confirmation_usd == 1
  and .selection.single_owner
  and (.selection.cross_family_review_for_non_trivial_pr | not)' "$ROUTING" >/dev/null; then
  echo "  PASS  Opus and Astra own every route at permitted efforts, without inherited scores"
  PASS=$((PASS + 1))
else
  echo "  FAIL  Opus and Astra own every route at permitted efforts, without inherited scores"
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: owner-selected model routing"
fi

if jq -e '.selection.allowed_models == ["gemini-4-neon"]
  and (.models | keys) == ["gemini-4-neon"]
  and ([.defaults[] | .model] == ["gemini-4-neon"])
  and .defaults.primary.efforts == ["xhigh", "high"]' \
  "$REPO_ROOT/config/antigravity-model-routing.json" >/dev/null; then
  echo "  PASS  Antigravity permits only Gemini 4 Neon at high or xhigh"
  PASS=$((PASS + 1))
else
  echo "  FAIL  Antigravity permits only Gemini 4 Neon at high or xhigh"
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: Antigravity model allowlist"
fi

if jq -e '.quality_first.hard.owner_named as $named
  | ($named | contains("the owner names GPT-6.3 Astra"))
  and ($named | contains("outside these triggers"))
  and ($named | contains("not consent for more"))' "$ROUTING" >/dev/null; then
  echo "  PASS  owner-named Astra lanes run outside the hard-task triggers"
  PASS=$((PASS + 1))
else
  echo "  FAIL  owner-named Astra lanes run outside the hard-task triggers"
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: owner-named Astra lane permission"
fi

# Live guidance may name only permitted models. Release history, pinned vendor
# snapshots, archived docs, the external article corpus and tests that prove
# denial keep their original names.
_retired_models=$(git -C "$REPO_ROOT" grep -nIiE \
  '(^|[^a-z0-9])(claude-)?(fable|sonnet|haiku|mythos)([^a-z0-9]|$)|opus[ -][0-4]|opus[ -]5([^.0-9-]|[.-][0-5]([^0-9]|$))|gpt-?[ ]?[1-5]([^0-9]|$)|gpt-6([^.0-9]|[.][0-2])|gpt[ -][0-9.-]*[ -]?(sol|luna|terra)|(^|[^a-z0-9/])sol([^a-z0-9]|$)|gemini[ -][0-3]([^0-9]|$)|gemini[ -]4[ -](carbon|hydrogen)|grok[ -][0-9]' \
  -- . ':!vendor' ':!CHANGELOG.md' ':!*plugin.json' ':!*marketplace.json' ':!plugins/frontend-skills' \
  ':!docs-site/content/v4.*' ':!docs-site/public' ':!docs/harness-audit-2026-07-07.md' \
  ':!postgresql/references' ':!bun.lock' ':!full-send/SOURCES.md' ':!*.svg' \
  ':!evals/test-*' ':!scripts/test-*' ':!*.test.ts' ':!docs-site/e2e' ':!.claude/settings.json' \
  | grep -vE '^(shared/TSTACK.md|scripts/vendor-tstack.py):.*sol-loop' \
  | grep -vE '^scripts/generate-hook-configs.sh:.*ANTHROPIC_DEFAULT_HAIKU_MODEL: \$routing' || true)
if [ -z "$_retired_models" ]; then
  echo "  PASS  live guidance names only permitted models"
  PASS=$((PASS + 1))
else
  echo "  FAIL  live guidance names a removed model: $_retired_models"
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: removed model named in live guidance"
fi

if jq -e 'has("review") | not' "$ROUTING" >/dev/null; then
  echo "  PASS  routing config does not encode a review panel"
  PASS=$((PASS + 1))
else
  echo "  FAIL  routing config does not encode a review panel"
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: review panel remains in model routing"
fi

run_content_eval "$REPO_ROOT/review/SKILL.md" "do not add automatic agents" "review keeps one owner"
run_content_eval "$REPO_ROOT/efficient-frontier/SKILL.md" "explicitly authorizes a different-family pass" "cross-family work requires user authorization"

if ! grep -qE '1/10/9|5/8/9|8/9/6|Rank cost/intel/taste' \
  "$REPO_ROOT/CLAUDE.md" "$REPO_ROOT/efficient-frontier/SKILL.md"; then
  echo "  PASS  routing omits subjective score tables"
  PASS=$((PASS + 1))
else
  echo "  FAIL  routing omits subjective score tables"
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: subjective model scores remain"
fi

run_content_eval "$REPO_ROOT/codex/SKILL.md" "codex exec" "codex skill uses codex exec"
run_content_eval "$REPO_ROOT/codex/SKILL.md" "-s read-only" "codex documents read-only mode"
run_content_eval "$REPO_ROOT/codex/SKILL.md" "self-contained" "codex requires self-contained prompts"
run_content_eval "$REPO_ROOT/codex/SKILL.md" 'gpt-6.3-astra -c .model_reasoning_effort="xhigh"' "codex gives an executable Astra xhigh command"
run_content_eval "$REPO_ROOT/codex/SKILL.md" "never .max." "codex never routes max effort"
run_content_eval "$REPO_ROOT/efficient-frontier/SKILL.md" "never .max." "efficient-frontier never routes max effort"
run_content_eval "$REPO_ROOT/codex/SKILL.md" "Codex models do not own user-facing" "codex leaves visible work to Claude"
run_content_eval "$REPO_ROOT/codex/SKILL.md" "Only Opus 5.6 and GPT-6.3 Astra, in configured roles" "codex follows the configured roles"
run_content_eval "$REPO_ROOT/codex/SKILL.md" "Review:.*Astra.*xhigh" "codex reviews with Astra xhigh"
run_content_eval "$REPO_ROOT/efficient-frontier/SKILL.md" "Astra .xhigh. reviews" "efficient-frontier routes PR review to Astra xhigh"
run_content_eval "$REPO_ROOT/agents/code-reviewer.md" "Astra .xhigh." "reviewer routing names Astra xhigh"
run_content_eval "$REPO_ROOT/efficient-frontier/SKILL.md" "Opus owns UI/copy/API design" "efficient-frontier keeps UI with Opus"
run_content_eval "$REPO_ROOT/efficient-frontier/SKILL.md" "Opus 5.6 .xhigh." "efficient-frontier names the primary driver"
run_content_eval "$REPO_ROOT/codex/REFERENCE.md" "ultra.*explicit delegation" "ultra requires delegation"
run_content_eval "$REPO_ROOT/codex/REFERENCE.md" "API-only" "API-only features are labeled"
run_content_eval "$REPO_ROOT/review/SKILL.md" "inspect -> verify -> classify -> synthesize" "review stays with one evidence loop"
run_content_eval "$REPO_ROOT/shared/delivery-workflow.md" "different model.*explicit user authorization" "shipping does not silently change models"
run_content_eval "$REPO_ROOT/agents/code-reviewer.md" "never starts a recursive model call" "reviewer leaves model dispatch to coordinator"

# No agent definition may use the retired cheap reviewer.
if grep -l "model: haiku" "$REPO_ROOT/agents/"*.md >/dev/null 2>&1; then
  echo "  FAIL  an agent definition still uses haiku"
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: agent definition uses haiku"
else
  echo "  PASS  no agent definition uses haiku"
  PASS=$((PASS + 1))
fi

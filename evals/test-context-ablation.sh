# Context-ablation runner contracts: exact model pins, complete effort cells,
# and a fail-fast Claude Code compatibility check.

RUNNER="$REPO_ROOT/agent-evals/context-ablation/run.sh"

# This checks the published manual-review protocol, not model performance.
if jq -e '
  .manual_metrics == ["first_pass_intent_success", "verified_completion",
    "scope_endpoint_violations", "readability"]
  and (.manual_metrics - .promotion_record.required_fields | length == 0)
  and (.promotion_record.required_fields | index("outcome_contracts"))
  and (.promotion_record.required_fields | index("effort_speed_mode"))
  and ((.manual_metrics - .metrics | length) == (.manual_metrics | length))
' "$REPO_ROOT/agent-evals/context-ablation/manifest.json" >/dev/null 2>&1; then
  echo "  PASS  ablation records intent and completion separately from automated metrics"
  PASS=$((PASS + 1))
else
  echo "  FAIL  ablation is missing the manual intent/completion review contract"
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: manual intent/completion review contract"
fi

_ablation_tmp=$(mktemp -d)
_ablation_bin="$_ablation_tmp/bin"
_ablation_log="$_ablation_tmp/cells.log"
mkdir -p "$_ablation_bin"

cat > "$_ablation_bin/claude" <<'STUB'
#!/bin/bash
printf '%s (Claude Code)\n' "${FAKE_CLAUDE_VERSION:-2.1.354}"
STUB
cat > "$_ablation_bin/bunx" <<'STUB'
#!/bin/bash
printf '%s|%s|%s|%s\n' \
  "${ABLATION_AGENT:-}" "${ABLATION_MODEL:-}" "${ABLATION_EFFORT:-}" "$*" \
  >> "$CELL_LOG"
STUB
chmod +x "$_ablation_bin/claude" "$_ablation_bin/bunx"

: > "$_ablation_log"
_ablation_output="$_ablation_tmp/output"
if PATH="$_ablation_bin:$PATH" CELL_LOG="$_ablation_log" \
  FAKE_CLAUDE_VERSION=2.1.354 "$RUNNER" --dry >"$_ablation_output" 2>&1; then
  echo "  PASS  context-ablation runner accepts a supported Claude Code"
  PASS=$((PASS + 1))
else
  echo "  FAIL  context-ablation runner rejected compatible Claude Code: $(cat "$_ablation_output")"
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: compatible context-ablation preflight"
fi

_expected_cells="$_ablation_tmp/expected.log"
: > "$_expected_cells"
for _variant in bare guardrails lean current; do
  for _effort in xhigh; do
    printf 'codex|gpt-6.3-astra|%s|@vercel/agent-eval@1.4.0 --dry agent-evals/context-ablation/%s.ts\n' \
      "$_effort" "$_variant" >> "$_expected_cells"
  done
  for _effort in high xhigh; do
    printf 'claude-code|claude-opus-5-6|%s|@vercel/agent-eval@1.4.0 --dry agent-evals/context-ablation/%s.ts\n' \
      "$_effort" "$_variant" >> "$_expected_cells"
  done
done

if diff -u <(sort "$_expected_cells") <(sort "$_ablation_log") >/dev/null 2>&1; then
  echo "  PASS  context-ablation executes every pinned model/effort cell exactly once"
  PASS=$((PASS + 1))
else
  echo "  FAIL  context-ablation model/effort matrix is incomplete or aliased"
  diff -u <(sort "$_expected_cells") <(sort "$_ablation_log") || true
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: context-ablation matrix"
fi

: > "$_ablation_log"
_ablation_rc=0
PATH="$_ablation_bin:$PATH" CELL_LOG="$_ablation_log" \
  FAKE_CLAUDE_VERSION=2.1.353 "$RUNNER" --dry >"$_ablation_output" 2>&1 || _ablation_rc=$?
if [ "$_ablation_rc" -ne 0 ] && [ ! -s "$_ablation_log" ] \
  && grep -q 'Claude Code 2.1.354 or newer' "$_ablation_output"; then
  echo "  PASS  context-ablation fails before any cell on an incompatible Claude Code"
  PASS=$((PASS + 1))
else
  echo "  FAIL  context-ablation did not fail fast for Claude Code 2.1.353"
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: context-ablation version preflight"
fi

if ABLATION_AGENT=claude-code ABLATION_MODEL=claude-opus-5-6 \
  ABLATION_EFFORT=xhigh bun -e '
    const { createExperiment } = await import("./agent-evals/context-ablation/create-experiment.ts");
    const config = createExperiment(null);
    if (config.model !== "claude-opus-5-6" || config.agentOptions?.effort !== "xhigh") process.exit(1);
  ' >/dev/null 2>&1; then
  echo "  PASS  experiment receives the runner's exact Claude model and effort"
  PASS=$((PASS + 1))
else
  echo "  FAIL  experiment drops the runner's exact Claude model or effort"
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: context-ablation experiment model propagation"
fi

if ABLATION_AGENT=codex ABLATION_MODEL=gpt-6.3-astra \
  ABLATION_EFFORT=xhigh bun -e '
    const { createExperiment } = await import("./agent-evals/context-ablation/create-experiment.ts");
    const config = createExperiment(null);
    if (config.model !== "gpt-6.3-astra?reasoningEffort=xhigh") process.exit(1);
  ' >/dev/null 2>&1; then
  echo "  PASS  experiment preserves the exact GPT-6.3 Astra model and effort"
  PASS=$((PASS + 1))
else
  echo "  FAIL  experiment drops the GPT-6.3 Astra model or effort"
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: GPT-6.3 Astra experiment model propagation"
fi

if env -u ABLATION_MODEL -u ABLATION_EFFORT ABLATION_AGENT=codex bun -e '
    const { createExperiment: ablation } = await import("./agent-evals/context-ablation/create-experiment.ts");
    const { createExperiment: retrieval } = await import("./agent-evals/retrieval-policy/create-experiment.ts");
    const { strict: assert } = await import("node:assert");
    assert.equal(ablation(null).model, "gpt-6.3-astra?reasoningEffort=xhigh");
    process.env.ABLATION_AGENT = "claude-code";
    const owner = ablation(null);
    assert.equal(owner.model, "claude-opus-5-6");
    assert.equal(owner.agentOptions?.effort, "xhigh");
    for (const variant of ["baseline", "selective"]) {
      assert.equal(retrieval(variant).model, "gpt-6.3-astra?reasoningEffort=xhigh");
    }
  ' >/dev/null 2>&1; then
  echo "  PASS  experiment defaults preserve the owner's Opus/Astra xhigh choices"
  PASS=$((PASS + 1))
else
  echo "  FAIL  experiment defaults lower the owner's Opus/Astra xhigh choices"
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: owner-selected experiment defaults"
fi

rm -rf "$_ablation_tmp"

for _route in 'claude-code|claude-opus-5-6|high' 'codex|gpt-6.3-astra|persistent'; do
  IFS='|' read -r _agent _model _effort <<< "$_route"
  if ABLATION_AGENT="$_agent" ABLATION_MODEL="$_model" ABLATION_EFFORT="$_effort" bun -e '
      const { createExperiment } = await import("./agent-evals/context-ablation/create-experiment.ts");
      const { model, agentOptions } = createExperiment(null);
      const { ABLATION_AGENT: agent, ABLATION_MODEL: id, ABLATION_EFFORT: effort } = process.env;
      const ok = agent === "codex" ? model === `${id}?reasoningEffort=${effort}` : model === id && agentOptions?.effort === effort;
      if (!ok) process.exit(1);
    ' >/dev/null 2>&1; then
    echo "  PASS  permitted alternate effort reaches the experiment: $_route"
    PASS=$((PASS + 1))
  else
    echo "  FAIL  permitted alternate effort cannot reach the experiment: $_route"
    FAIL=$((FAIL + 1))
    ERRORS="$ERRORS\n  FAIL: alternate effort route $_route"
  fi
done

# Reject overrides before creating a model-backed experiment; no inference runs here.
for _case in 'codex|gpt-6.1-sol|xhigh' 'codex|gpt-6.2-astra|xhigh' 'codex|gpt-6.3-astra|high' 'codex|gpt-6.3-astra|max' 'claude-code|claude-sonnet-5-6|xhigh' 'claude-code|claude-fable-5-2|xhigh' 'claude-code|claude-opus-5-5|xhigh' 'claude-code|claude-opus-5-6|medium' 'claude-code|claude-opus-5-6|persistent' 'codex|claude-opus-5-6|xhigh' 'claude-code|gpt-6.3-astra|xhigh'; do
  IFS='|' read -r _agent _model _effort <<< "$_case"
  if ABLATION_AGENT="$_agent" ABLATION_MODEL="$_model" ABLATION_EFFORT="$_effort" bun -e '
    try { const {createExperiment}=await import("./agent-evals/context-ablation/create-experiment.ts"); createExperiment(null); process.exit(1); }
    catch(error) { if(!String(error).includes("Model policy:")) throw error; }
  ' >/dev/null 2>&1; then
    echo "  PASS  experiment rejects $_agent / $_model / $_effort"
    PASS=$((PASS + 1))
  else
    echo "  FAIL  experiment permits $_agent / $_model / $_effort"
    FAIL=$((FAIL + 1))
    ERRORS="$ERRORS\n  FAIL: disallowed experiment route $_case"
  fi
done

# Codex Delegation Reference

## Cross-provider review gates

- **Authorization:** send code to OpenAI only when the repo opts in through `.codex/` or a
  root `AGENTS.md`. Otherwise use a clean-context Claude review and record the substitution.
- **Minimization:** send the diff, acceptance criteria, and verify commands, never the
  conversation, secrets, or unrelated files.
- **Budget:** Claude and Codex quotas are separate. Unknown capacity is not a reason to
  guess or lower the quality gate; never substitute `ccusage` or session tokens.
- **Diversity:** for an authorized independent review, prefer Astra for Opus work and Opus
  for Astra work. Label clean-context fallbacks and disclose missing different-family coverage.

## Background execution

```bash
codex exec -s read-only "<prompt>. Write the report to <path>." </dev/null &
```

Always `</dev/null` on background runs. Poll the report through the host monitor rather
than sleeping.

## Claude wrapper

Use a thin wrapper inheriting the configured Claude owner and its `xhigh` effort only when a workflow
needs structured results:

1. Compose the self-contained prompt.
2. Run `codex exec`.
3. Map the report into the requested schema.

Label wrappers `gpt-6.3-astra: <task>`; label unavailable-family review fallbacks
`claude-opus-5-6: <task>`. Parallel implementation requires
`isolation: "worktree"`. Workflow budgets count Claude wrapper tokens; Codex work is
invisible to them.

## PR report and posting

Use the existing authorized review flow and model route. Preparing or posting a report
does not authorize another-model execution. Keep the report local unless the user explicitly requests publishing.

Record HEAD/base SHAs before reviewing. Label uncommitted scope and keep WIP reports local;
do not commit user work merely to publish a review. Verify and deduplicate findings before
counting them. Incomplete, empty, or failed reviews are not clean reviews; report the failure
instead of publishing zero findings. A completed review with no actionable findings has all counts zero.

Save this report in a private, untracked local file (`$REPORT`); repeat the finding block
for each verified finding, or omit it when none remain:

```markdown
## 🤖 Codex review

Model: `<model>` · Effort: `<effort>` · HEAD: `<sha>` · Base: `<sha>`
**Findings:** P0=<n> · P1=<n> · P2=<n> · P3=<n>

<summary and review limits>

### [P<n>] <title>
`<file>:<line>`: <evidence, impact, correction, verification>

AI-generated advisory review; test claims unverified unless reproduced. Not merge approval.
```

When publishing is explicitly requested, resolve the intended `$REPO`/`$PR` and inspect
`gh pr view "$PR" --repo "$REPO" --json state,headRefOid,baseRefOid,url`.
The PR must be OPEN and its head/base SHAs must match the report. Recheck local HEAD/base
and a clean worktree immediately before posting; changes invalidate the report, so reconcile
and review again within the authorized scope. Post one consolidated comment with
`gh pr comment "$PR" --repo "$REPO" --body-file "$REPORT"`. After an uncertain write,
inspect existing comments before retrying. GitHub comments have no atomic HEAD guard;
the report's SHAs identify the reviewed snapshot. Keep the original task endpoint;
publishing a report grants no approval, merge, or future polling authority.

## Routing notes

Read `config/model-routing.json`. Opus 5.6 is the daily/UI owner at `high` or `xhigh`; Astra `xhigh`
is the preferred reviewer and explicitly selected Codex execution lane. Keep chores on
Opus. If Astra is unavailable, use a labeled clean-context Opus `xhigh` review and disclose
missing different-family coverage. If Opus is unavailable for UI, report the lane blocked.
Astra `persistent` owns the authorized long-running role in `quality_first.hard`, not
reviews: it can work up to 24 hours, so give it one bounded task and a check it can run.
Pass `-c 'model_reasoning_effort="persistent"'` only when the installed CLI's model catalog
lists it; otherwise use `xhigh` and say so. Route only Opus/Astra; never silently lower
effort or substitute another model. Report unavailable role-specific lanes. The owner's preference does not authorize delegation.

`ultra` is an agent team, so it needs explicit delegation. Programmatic tool
calling and explicit cache controls are API-only unless the current harness exposes them.

## Adversarial exchange

Adversarial exchange uses a different family whenever authorized. The fallback is a
labeled clean-context pass within the Opus/Astra pair, with missing different-family coverage disclosed.

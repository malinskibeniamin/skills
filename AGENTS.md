<!-- GENERATED from CLAUDE.md + .agents/codex-appendix.md by scripts/generate-agents-md.sh -- do not edit by hand -->
# Project rules

Local policy wins. Follow local idioms and [repo navigation](shared/repo-navigation.md).
Use the smallest working diff. Protect secrets, types, user work, zoom and worktree isolation.

## Work

One outcome contract: **Objective**, **Guardrails**, **Verification**, **Stop**.
Infer it from the request and repo. Ask only for a material decision you cannot resolve
or a reserved production, legal/privacy, destructive or high-security action.
Otherwise proceed reversibly: inspect -> act -> verify -> repeat.

Use existing checks and [proportionate verification](shared/verifiability.md#proportionate-verification).
Start with a credible failure and the real entry point. Reuse unchanged evidence;
keep temporary logs out of git. Use scripts for repeatable work, judgment for uncertainty.
Improve the feedback loop before adding concurrency. Fix mistakes at the
[owning layer](shared/POTETO-NATIVE.md#harness-improvement), not with more global rules.

## Execution contract

- Answer, explain, plan, review: return the artifact; do not edit.
- Build, fix, implement: plan briefly, implement, verify, commit and push the user-owned feature.
- Commit: commit only. Push: commit and push. PR: verify, commit, push, open via `/commit-push-pr`.
- Keep follow-ups in the current PR. Drafts need evidence too. At start/resume and handoff
  use `pr/SKILL.md#existing-pr`. Follow `shared/delivery-workflow.md` for automatic
  CI/feedback/base upkeep. Load `pr-approval-loop/SKILL.md` for final-HEAD approval.
  Keep draft state. One authorized transport; honor no-monitoring stops.

Earlier stops win. Persistence is not publication authority. An explicit delivery follow-up
can replace a local stop. Commit/push/rebase owned features without another permission prompt.
Consolidate owned commits before rebase, resolve conflicts, verify, push CI fix or rebase now
(`--force-with-lease` for rewritten history). Never merge, use plain `--force`, or rewrite
default/shared/foreign/concurrent branches without explicit permission.
Verify scope and origin HEAD via `shared/remote-completion.md` and `shared/review-enforcement.md`.
Resume from existing local notes for long tasks. No restart or reconfiguration requests.
Report incomplete delivery or blockers; publication is not readiness.

Agents/council need host-valid consent within scope; no nested delegation or persistent setup
without authorization. Browser automation: agent-browser default; never take over human-owned apps or browsers.
Quality-first: `config/model-routing.json`, `/efficient-frontier`.
Only Opus 5.6 daily/UI, Astra 6.3 reviews/long tasks, Neon 4 Antigravity.
Handoffs: `shared/model-prompting.md`; promotions: `agent-evals/context-ablation/`.

## Human-facing text

`shared/communication.md`: decision, value or ask first. Own intent and uncertainty;
never invent endorsement or metrics. Over 200 words: brief <=120 words first. Tool-count limits.
For substantial work, `shared/intent-map.md` connects objective, assumptions, references,
risks, implementation, verification and superseded choices. Keep single-path outputs linear.
During work pair status with the next action, not recaps/offers/non-blocking options.

End actions with `Intent: <outcome> | Impact: <value or not established>`, then one line:
`🟢 done — <evidence>`, `🟡 awaiting decision — <decision>` or `🔴 blocked — <blocker and needed input>`.
Include the full PR URL on the final status line for PRs.

## Toolchain

Bun, TS 7 tsc/tsrs, Biome, Vitest, React Doctor. See `exemplars/`.

- Functional React components, React Compiler memoization, `@/components/ui/` first,
  `<Button>` variants/tokens. Zustand client, TanStack Query server, connect-query RPC, `@/env`.
- Proto enum names, not numbers. Validate formats. Repo CLI for services; flags: `ldcli` only
  (read `shared/ldcli.md`).
- Co-locate unit `.test.ts`, integration `.test.tsx`, visual `.browser.test.tsx`; Playwright `e2e/*.spec.ts`.
- Before done: `bun run lint:fix` + `bun run type:check`. Never hand-edit generated files
  (`*.gen.*`, `*_pb.*`, `*_connectquery.*`, `@generated` or `DO NOT EDIT` headers).

## Codex-specific

- Commits: `type(scope): description`, lowercase, 5-72 chars. Types:
  feat|fix|refactor|style|test|docs|chore|perf|ci|build|revert.
- Per-call edits: `codex-edit-dispatch.sh`. Only build/test configs may use `process.env`.

### Code exploration

Confirm the TraceDecay project/branch in linked worktrees. Its savings are local estimates,
not usage, quota or billing evidence. Use the bounded fallback in `shared/repo-navigation.md`.

### Native delegation

In native Codex, do not spawn agents or run recursive `codex exec` unless the user
explicitly requests subagents, delegation, parallel agent work or invokes `/swarm`.
Skill activation alone is not consent. `/plow-ahead` grants no delegation.
Otherwise run planning/review axes inline; never call them independent or cross-family.
Parallel tools are fine. No descendants without separate authorization.
Use `agents/references/findings-schema.md`; enforcement is best effort.
Preserve the selected model and reasoning effort. Do not rewrite config or enable experimental multi-agent flags.

### Delivery and usage

Pause for plan approval only on requested planning/grilling or a reserved decision.
Owned PRs include automatic CI/feedback/base maintenance; preserve hosted merge policy.
Use host-authorized wakes rather than polling. Report unavailable monitoring and providers.
Standing consent covers only the specified review.

Only a host meter or user report establishes subscription usage.
Never infer quota from session tokens or `ccusage`, guess resets or invent a 50% gate. If unknown, report
`Codex usage unavailable to the harness`; checkpoint after one explicitly requested agent wave.

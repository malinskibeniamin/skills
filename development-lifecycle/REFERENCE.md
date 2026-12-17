# Development lifecycle reference

Use this only when the compact execution loop needs a concrete branch. The primary model
owns the work inline. Agents, recursive model calls, and persistent background processes
require explicit user authorization.

## Outcome evidence by task

| Task | First useful evidence | Completion evidence |
|---|---|---|
| Feature | Existing public seam and nearest example | Requested behavior at the real entrypoint plus repository checks |
| Bug | [Reproduction and competing explanations](#bug-branch) | Original path works; regression check fails before the fix and passes after |
| Performance | [Identify the user's wait](../shared/POTETO-NATIVE.md#measurement) and measure it before edits | Same workload, improvement beyond noise and no omitted work |
| Refactor | Preserved public contract and named verification, ownership or performance goal | Contract checks remain green; focused evidence proves the stated gain, not a size/complexity reduction |
| Test-only | Missing behavior proof | New test fails against the faulty behavior and passes against the intended behavior |
| Docs/config | Consumer or validator for the artifact | Render, parser, generator check, or representative invocation |
| PR/ship | Diff and requested endpoint | Delivery evidence in the endpoint table below |

Do not invent a test solely because a file changed. Static wiring, copy, styles, and
behavior-preserving deletion may be better verified by an existing parser, renderer,
type checker, or representative invocation.

## Choosing the next action

Resolve the unknown most likely to invalidate the approach:

- **Lookup**: inspect source, current docs, generated types, logs, or history.
- **Executable probe**: run the smallest command that distinguishes competing causes.
- **Disposable prototype**: build only enough to answer an unresolved behavior or visual
  question, then discard or deliberately adopt it.
- **Reversible assumption**: state it briefly and proceed.
- **Pause trigger**: ask only for a material product, architecture, legal/privacy,
  destructive, high-security, or other user-reserved decision.

When assumptions conflict, name the conflict and the consequence. Do not convert routine
implementation detail into a user decision.

## Bug branch

1. Reproduce the user's example at the narrowest public seam.
2. Compare a working case and trace the first divergence to its source.
3. Predict what would distinguish the likely causes. Probe before editing; for
   repeated failures, [challenge the premise](../shared/POTETO-NATIVE.md#review-and-diagnosis).
4. Reuse the reproduction or add a missing public-contract regression.
5. Fix at the source. Keep defense in depth only at real trust boundaries.
6. Replay both the reproduction and one adjacent recovery path.

If a feedback loop is slow or noisy, improve it before expanding the fix.

## Refactor branch

1. Capture intended behavior and a credible failure/recovery case at the public interface before edits; reuse existing checks.
2. Use [change locality](../codebase-design/DEEPENING.md#change-locality) to identify the coordination problem; group symptoms under the smallest requirement-led fix in existing task notes.
3. Migrate callers before removing superseded internals. Remove a workaround only when the replacement meets its requirement; retain external constraints and useful invariants.
4. Keep broad comment/test pruning outside the refactor unless explicitly requested; use [test audit](../test-audit/SKILL.md) for pruning. Necessary test updates must preserve coverage, not erase regressions.
5. Replay contract checks after each slice. Under behavior-preserving scope, report newly discovered bugs separately rather than silently changing behavior.
6. Finish when the scoped structural problem is resolved and verification passes; justified exceptions and unrelated opportunities need no further cleanup loop.

## Meaningful behavior branch

Use RED -> GREEN -> REFACTOR:

1. Add one test that fails for the intended reason.
2. Make the smallest behavior change that passes it.
3. Preserve test integrity; never weaken the assertion to reach green.
4. Refactor only while the public proof stays green.
5. Exercise the increment through the interface a real consumer uses.

Test suffixes follow repository convention:

| Suffix | Purpose |
|---|---|
| `.test.ts` | Unit behavior without DOM |
| `.test.tsx` | Integrated component behavior |
| `.browser.test.tsx` | Rendered visual or browser behavior |
| `e2e/*.spec.ts` | End-to-end workflow |

## Review depth

Review the complete diff once after applicable checks pass. Add depth only when evidence
demands it:

- Trust boundary, data loss, privacy, irreversible action, or broken contract: inspect the
  failure path and add the smallest guard with contract evidence.
- Customer-facing surface: inspect rendered output, interaction states, accessibility,
  and console behavior.
- New dependency or external API: verify current primary documentation and compatibility.
- Security-sensitive change: run the repository's SAST/SCA checks and inspect secrets,
  injection, unsafe HTML, and permission boundaries.

Classify findings by consequence, fix actionable issues, then rerun affected checks. Do not
schedule fixed review rounds or invoke other skills just to satisfy ceremony.

## Endpoint evidence

The [author delivery workflow](../shared/delivery-workflow.md#exit-contract) owns endpoint
selection, self-review, publication, CI/feedback follow-through and authorized merge. Reuse
its table for PR upkeep and narrower stops. Merge still requires explicit authorization.

## Isolation and long runs

- On `main`, `master`, or `develop` before code, create an isolated worktree with
  `scripts/mux-worktree.sh <type>/<branch-name>`.
- Use isolated browser automation; never take over a human-owned browser or desktop.
- Stream a long-running check only while actively supervising it. Stop it before handoff
  unless persistence was explicitly requested.
- Keep deviations, current evidence, and pause triggers in
  `.context/implementation-notes.md` only for long or high-unknown work.

## Selective workflow branches

Keep ordinary tickets on the lifecycle -> TDD -> inline review -> requested delivery path. Suggest `/implement-spec` only for an approved multi-ticket spec with real blocker edges and independently verifiable work; the human must explicitly request delegation. Skill graduation and loading do not authorize parallel agents.

Suggest `/retro` to the human when a review-heavy session exposes an environment gap, not as an automatic completion step. Trial one session: identify one missing or broken check, navigation pointer, or tool-access problem. On the next similar task, compare the same concrete failure or recovery steps; claim no improvement until observed. Existing checks win over new steering prose.


## Durable learning

Add a path-scoped rule or regression eval only for a recurring, repository-specific
failure that is not already inferable or mechanically enforced. One-off fixes and generic
knowledge do not justify more ambient context.

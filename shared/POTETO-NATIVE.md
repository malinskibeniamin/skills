# Native Poteto composition

Existing skills load only their linked section below, automatically within their
own task. Apply these host adaptations under [compatibility](POTETO-COMPATIBILITY.md).
Source links record provenance, not instructions to invoke explicit-only workflows.
Load a full upstream workflow through its namespaced adapter only when the user
requests it. Preserve the selected model, endpoint, read-only scope and permission
boundaries; no section grants delegation, setup, tool installation or background work.

The [lock](../vendor/pstack.lock.json) owns the current revision. Run
`python3 scripts/vendor-poteto.py --check-routing` to verify source coverage,
registered owners and their links, not model adherence. Reuse loaded guidance.

## Framing

Owners: [lifecycle](../development-lifecycle/SKILL.md), [grilling](../grilling/SKILL.md),
[domain modeling](../domain-modeling/SKILL.md), [review](../review/SKILL.md).

Start from the user's words and a concrete example, failing input or caller. Separate
the desired result from the proposed mechanism. For nontrivial work, put the problem,
who it affects and the observable sign of success in the existing objective, plan or
review hypothesis. Skip a separate recap, questionnaire or approval step.

- **Clear goal:** keep the user's terms. If asked only for your understanding,
  restate the goal and obstacle plainly and stop there.
- **Ambiguous goal:** when different readings would change what gets built, name
  the plausible meanings and one observation that distinguishes them. Check the
  source or run a safe probe. Use the best-supported reading, labeling assumptions;
  ask only about unresolved choices the user owns.
- **Missing vocabulary:** introduce a term only if it changes the decision or the
  user asks. Pair it with their words and show what it rules in or out. For a
  requested reframe, explain the distinction and return the rewritten brief.
  Verify external examples and say where a borrowed analogy breaks.
- **Weak brief:** sharpen the success condition with a real input, constraint and
  decisive check, not more deliverables. A request to improve a brief is not a
  request to execute it.

Example: "fix duplicate orders" could mean two clicks or a retry after a lost
reply. Compare click, request and commit traces. Two submissions before either
reply suggest a UI guard; one click followed by a commit, timeout and replay
requires **idempotency**: retrying the same operation must not create another
order. Disabling the button alone cannot fix that case.

Carry that example into design, tests and review: replay the same operation
after a lost reply and observe one order; a new operation must still place another.
If the interpretation changes, reconcile it with the original request before
revising the [expected behavior](verifiability.md#verify-against-the-original-contract).

Sources: [in your own words](../vendor/pstack/skills/in-your-own-words/SKILL.md),
[reframe](../vendor/pstack/skills/reframe/SKILL.md),
[sharpen](../vendor/pstack/skills/sharpen/SKILL.md).

## Execution

Owners: [lifecycle](../development-lifecycle/SKILL.md), [publication](../commit-push-pr/SKILL.md).

For multi-step implementation, use the smallest independently verifiable unit.
Choose [evidence by task](../development-lifecycle/REFERENCE.md#outcome-evidence-by-task)
before edits. For an unfamiliar task, find a working example, state what would
disprove the approach and try the cheapest discriminating step first. On an agent
mistake, use the [correction tree](#harness-improvement) before repairing.
Delete superseded work before adding scaffolding; use a repeatable tool when it
does or proves the work more reliably than manual edits. Verify each unit before the
next. For migrations, converge on the target without throwaway internal compatibility;
preserve public contracts and a usable delivery sequence. Continue reversible choices
within the requested endpoint. On a long run, keep the decision, evidence and
next check in the [existing checkpoint](progress-evidence.md#continuation).
On resume, reuse still-valid results and recheck what changed. No second log or
approval gate. For publication, follow [author delivery](delivery-workflow.md#exit-contract).

Sources: [mode](../vendor/pstack/skills/poteto-mode/SKILL.md),
[figure it out](../vendor/pstack/skills/figure-it-out/SKILL.md),
[decision trail](../vendor/pstack/skills/show-me-your-work/SKILL.md),
[build the lever](../vendor/pstack/skills/principle-build-the-lever/SKILL.md),
[outcome-oriented execution](../vendor/pstack/skills/principle-outcome-oriented-execution/SKILL.md),
[verifiable units](../vendor/pstack/skills/principle-sequence-verifiable-units/SKILL.md),
[subtract first](../vendor/pstack/skills/principle-subtract-before-you-add/SKILL.md),
[reversible decisions](../vendor/pstack/skills/principle-never-block-on-the-human/SKILL.md).

## Design

Owners: [codebase design](../codebase-design/SKILL.md), [domain modeling](../domain-modeling/SKILL.md),
[frontend invariants](../frontend-invariants/SKILL.md), [resilience review](../resilience-review/SKILL.md).

When interfaces, types or shared state change, sketch caller success and failure before
implementation. Ask what the API would look like if this requirement had always
existed. Encode legal states in the owning type, parse external data at the seam
and trust validated internal values. For example, narrow a TypeScript union by
status instead of asserting an optional result exists. Prefer deletion and
[fewer layers](POTETO-ENGINEERING.md#minimize-reader-load) over a new wrapper.
Migrate internal callers before deleting the old API; preserve required public
compatibility.

Isolate independent writers before introducing locks. For retryable writes,
derive the next action from observed state; probe a second run and recovery after a
meaningful partial write. Leftover locks, claimed jobs and temporary files need a stale-state
test that remains valid wherever the prior run stopped; their presence alone proves neither
liveness nor completion. Verify reconciliation preserves completed effects without duplicates.
Use the [curated structural probe](POTETO-ENGINEERING.md#probe-the-shortest-wrong-edit)
on the relevant invariant. Preserve useful rationale and external constraints in comments;
encode recurring enforceable rules instead of blindly deleting their explanation.
For a correction, choose its owning layer with the [correction tree](#harness-improvement).

Sources: [architect](../vendor/pstack/skills/architect/SKILL.md),
[comments and constraints](../vendor/pstack/skills/no-comments/SKILL.md),
[foundations](../vendor/pstack/skills/principle-foundational-thinking/SKILL.md),
[domain model](../vendor/pstack/skills/principle-model-the-domain/SKILL.md),
[boundary discipline](../vendor/pstack/skills/principle-boundary-discipline/SKILL.md),
[type discipline](../vendor/pstack/skills/principle-type-system-discipline/SKILL.md),
[TypeScript](../vendor/pstack/skills/typescript-best-practices/SKILL.md),
[laziness](../vendor/pstack/skills/principle-laziness-protocol/SKILL.md),
[reader load](../vendor/pstack/skills/principle-minimize-reader-load/SKILL.md),
[first principles](../vendor/pstack/skills/principle-redesign-from-first-principles/SKILL.md),
[migrate callers](../vendor/pstack/skills/principle-migrate-callers-then-delete-legacy-apis/SKILL.md),
[separate shared state](../vendor/pstack/skills/principle-separate-before-serializing-shared-state/SKILL.md),
[idempotency](../vendor/pstack/skills/principle-make-operations-idempotent/SKILL.md).

## Product and planning

Owners: [product](../product/SKILL.md), [grilling](../grilling/SKILL.md), [prototype](../prototype/SKILL.md).

For a material product or design fork, use [framing](#framing) to name the beneficiary
and the question that changes the decision. For UI, apply [UI decisions](change-evidence.md#ui-decisions)
before proposing options or asking preference questions. Include the resulting behavior
and boundary case in the plan, not a separate research report.

Resolve observable facts with the cheapest faithful probe. For a novel interaction
or architecture, compare distinct sketches or disposable prototypes against the
same user journey and failure case. Recommend the smallest option that works,
citing the difference you observed.
Keep scope fixed. Reserve preferences and irreversible decisions for their owner;
a resolved reversible assumption needs no planning pause.

Sources: [experience first](../vendor/pstack/skills/principle-experience-first/SKILL.md),
[design space](../vendor/pstack/skills/principle-exhaust-the-design-space/SKILL.md).

## Verification

Owners: [TDD](../tdd/SKILL.md), [test audit](../test-audit/SKILL.md), [dogfood](../dogfood/SKILL.md),
[blast radius](../blast-radius/SKILL.md), [create verifier](../create-verification-skill/SKILL.md),
[maintain verifier](../maintain-verification-skill/SKILL.md), [formal laws](../bend-laws/SKILL.md).

Apply [proportionate verification](verifiability.md#proportionate-verification): reuse
existing checks, adding a public-contract regression only for a credible uncovered risk.
When added, it must fail for the intended reason and survive internal refactoring.
Replay the user's example and the nearest case that should behave differently.
For retries, exercise [recovery after a partial write](#design), not just a clean rerun.
Prove the result at the relevant entrypoint. If safety depends on an unchanged
consumer, [test the decisive fact](POTETO-ENGINEERING.md#prove-the-decisive-fact)
there. Prefer the project verifier and [replay](verification-replay.md#verifier-capability)
its existing fixtures. If the route or model has drifted, distinguish product failure
from stale proof before changing either. Missing prerequisites are coverage gaps.
Keep output temporary unless it has a concrete maintenance purpose.
When verification exposes an agent mistake, apply the [correction tree](#harness-improvement)
before adding another test, warning or instruction.

On feature work, check whether an important invariant spans more inputs than the
existing tests can cover. If it does and the rule can be modeled faithfully,
apply [Lean proofs](#lean-proofs) without a separate skill invocation. Keep a
project's existing verification strategy. Use TLC for bounded event ordering,
Bend for existing Bend laws, and tests for behavior best observed at runtime.
For a failed invariant, reduce the counterexample to a short sequence of public
actions. Replay it against shipped code before calling it a product bug.

Sources: [TDD](../vendor/pstack/skills/tdd/SKILL.md),
[blast radius](../vendor/pstack/skills/blast-radius/SKILL.md),
[create verifier](../vendor/pstack/skills/create-verification-skill/SKILL.md),
[maintain verifier](../vendor/pstack/skills/maintain-verification-skill/SKILL.md),
[create formal verifier](../vendor/pstack/skills/create-formal-verification-skill/SKILL.md),
[maintain formal verifier](../vendor/pstack/skills/maintain-formal-verification-skill/SKILL.md),
[statechart](../vendor/pstack/skills/statechart/SKILL.md),
[prove it works](../vendor/pstack/skills/principle-prove-it-works/SKILL.md),
[behavior tests](../vendor/pstack/skills/principle-test-behavior-not-implementation/SKILL.md).

### Lean proofs

Use for stable invariants with material consequences: valid state transitions,
idempotency, permission decisions, resource conservation, or boundaries in
integer rules. Pick one invariant and state it independently of implementation.
Routine UI, wiring and I/O work keep normal verification.

1. **Choose the checker.** Follow the target project's existing pin and check command.
   For a standalone theorem, write a scratch `.lean` file and run
   `bash <harness-root>/scripts/harness-lean.sh check <scratch-file.lean>`.
   Resolve the [bundled helper](../scripts/harness-lean.sh) from this guide, not from the target.
   It uses a verified per-user cache and fetches the pinned toolchain if absent.
   It does not create a toolchain file, run Lake, or change the target's setup.
   Respect host install/network policy. If unavailable, keep the decisive
   executable test and report the proof gap rather than claiming verification.
2. **Audit the statement.** Prove the invariant under named assumptions; use
   `#print axioms` on the theorem and review its output. No admitted proofs or
   unreviewed axioms. Run an intentionally broken model against the same claim
   and confirm it fails, then restore and recheck. Execute only trusted proof
   sources and imports; treat Lean macros and Lake configuration as executable.
3. **Check the shipped behavior.** Reuse or add a focused conformance/regression
   test at a real entrypoint; replay a counterexample or mutation. Report the
   theorem, assumptions, checker result and implementation evidence separately.
   Keep scratch work temporary unless the project wants a maintained verifier.

A model proof does not prove implementation equivalence. For an explicitly
requested proof diagram, use `/poteto-statechart` with an already available
compatible toolchain and authorized rendering tools.

## Review and diagnosis

Owners: [review](../review/SKILL.md), [diagnosis](../diagnosing-bugs/SKILL.md).

For a bug report, preserve the original input, environment and observed failure.
Group reports only when evidence supports a common cause. A request to diagnose
or triage ends with the finding, not a patch, ticket or message.

For a supplied trace, use the capture's own symbols to map the first divergence
or hot path to source. Compare with a working capture when available; a lone
profile suggests a cause, not a measured regression. Instrument a live process
only when authorized and needed to distinguish the remaining explanations.

For a changed invariant with a proof, verify that the theorem matches the intended
behavior and that the conformance test reaches shipped code. See [Lean proofs](#lean-proofs).
For a suspected defect, check the [intended result](#framing) against a working
case and construct a counterexample through the real interface. Execute the check
when safe and available; distinguish source-grounded findings from unexecuted
hypotheses under the review owner's evidence rules. Deduplicate
root causes and retain exact commands/results. Review stays read-only; fixes need author
scope. Debug from the first incorrect transition rather than adding symptom guards.
After two failed repairs sharing a premise, write it down and predict an observation that
would differ if it were false. Run that probe before another repair; compare which cases
fail, not only failure size. Follow the result back to the cause rather than adding cleanup
that repeatedly compensates for it. Adversarial axes run inline unless delegation was
explicitly requested; do not import upstream's automatic worktrees, reviewer panel or agents.
For authorized repairs, use the [correction tree](#harness-improvement); a passing
regression is not permission to keep the same mistake available in an unchecked caller.

Sources: [interrogate](../vendor/pstack/skills/interrogate/SKILL.md),
[trace analysis](../vendor/pstack/skills/poteto-mode/playbooks/trace-forensics.md),
[runtime diagnosis](../vendor/pstack/skills/poteto-mode/playbooks/runtime-forensics.md),
[report triage](../vendor/pstack/automations/benny/skills/triage-issue-reports/SKILL.md),
[reproduction](../vendor/pstack/automations/benny/skills/reproduce-and-fix-issues/SKILL.md),
[root causes](../vendor/pstack/skills/principle-fix-root-causes/SKILL.md),
[attack the premise](../vendor/pstack/skills/principle-attack-the-premise/SKILL.md).

## Measurement

Owners: [quantify impact](../quantify-impact/SKILL.md), [diagnosis](../diagnosing-bugs/SKILL.md).

For "make it faster", [identify the wait](#framing) before choosing a metric:
time until the user can act may differ from total job time. Before measuring or
reporting a number, write the decision it could change and the noise floor.
Identify the limiter with a profile or runtime counters, not a source-reading guess.
Time equivalent, completed work. Count successes and errors, check the actual
outputs, and separate profiling from [paired runs](../quantify-impact/REFERENCE.md#runtime-or-noisy).
Check cache state, tuning and load-generator limits. If a step takes 10% of the
journey, removing it alone cannot halve the wait. Investigate the discrepancy.
Keep run count, spread and limiter with the result. For model/eval claims, freeze
the inputs and checks, include a negative control and repeat representative trials.
Keep the impact owner's worthwhile-delta and suppression rules.

Sources: [benchmark checklist](../vendor/pstack/skills/benchmark-checklist/SKILL.md),
[explain the number](../vendor/pstack/skills/principle-explain-the-number/SKILL.md).

## Orientation and explanation

Owners: [prime](../prime/SKILL.md), [research](../research/SKILL.md), [teach](../teach/SKILL.md),
[Socratic tutor](../socratic-tutor/SKILL.md), [show me](../show-me/SKILL.md).

Answer the question asked; a focused explanation needs no startup report.

- **How or where?** Follow one input from public entrypoint to state owner and
  observable effect. Cite the deciding branch and the check that exercises it.
- **Why?** Trace the choice to the introducing change, discussion or ADR and any
  later reversal. Separate recorded intent from inference; say when unknown.
- **What changed?** Reconcile the current thread with live branch, diff and PR.
  Give the last verified outcome, unresolved decision and next step. On resume,
  use the [continuation](progress-evidence.md#continuation), not unrelated transcripts.
- **Teach me:** for a lesson in chat or a quiz, load `/socratic-tutor`.
  Vary one input in the user's example and wait for their prediction before showing the result.
  Answer one-off questions directly. Keep workspace lessons with explicit `/teach`.

Use bounded reads and durable pointers when context fills; bulk output alone
never grants delegation.
For "what am I trying to solve?" or "what is this called?", answer with
[framing](#framing), not a repository tour, glossary edit or research report.

Sources: [how](../vendor/pstack/skills/how/SKILL.md),
[why](../vendor/pstack/skills/why/SKILL.md),
[recall](../vendor/pstack/skills/recall/SKILL.md),
[ketchup](../vendor/pstack/skills/ketchup/SKILL.md),
[teach](../vendor/pstack/skills/teach/SKILL.md),
[context window](../vendor/pstack/skills/principle-guard-the-context-window/SKILL.md).

## Writing

Owners: [docs](../docs/SKILL.md), [UX copy](../ux-copy/SKILL.md), [agent writing](../writing-for-agents/SKILL.md).

For a brief or a wording question, apply [framing](#framing) to the text, not the
commands it describes. For "say that simply", restate the last answer, preserving
its caveats and next action. Keep intent, facts, uncertainty and exact identifiers
while replacing jargon and filler. Match the document to the reader's task: tutorial, how-to,
reference or explanation. Agent instructions stay executable; UI copy stays accessible.
Follow the existing [reader-attention contract](communication.md), not another reply format.
Only an explicit video-recap request selects the `ketchup-video` adapter: use real captured
evidence, inspect rendered subtitles and holds, and report rendering failure honestly.
Do not generate a video merely because a status or PR was requested.

Sources: [plain language](../vendor/pstack/skills/bro/SKILL.md),
[technical writing](../vendor/pstack/skills/technical-writing/SKILL.md),
[unslop](../vendor/pstack/skills/unslop/SKILL.md),
[video recap](../vendor/pstack/skills/ketchup-video/SKILL.md).

## Harness improvement

When agent instructions grow or a retrospective finds repeated drift, separate
restatements, enforceable claims and judgment. Replace an enforceable claim only
after its owning check passes a valid case and rejects the failure. Preserve
authorization and operational rules that lack an equivalent check. Recommend
`/poteto-no-prose` for an explicitly scoped [prose audit](../vendor/pstack/skills/no-prose/SKILL.md);
without separate authorization, do not run delegated ablations.

Owners: [agent writing](../writing-for-agents/SKILL.md), [hook audit](../hook-audit/SKILL.md),
[harness extension](../extend-harness/SKILL.md), [feedback repair](../resolve-pr-feedback/SKILL.md),
[retrospectives](../retro/SKILL.md), [factory planning](../software-factory/SKILL.md).

### Correction tree

Use on the **first agent correction**, not only after repetition. Name the mistaken
behavior, intended invariant, affected callers and a concrete counterexample. Improve the
environment that produced the mistake, not just the current output. Reuse an existing
enforcement owner; a check that already caught the error needs a repair, not a duplicate.

Choose the earliest effective layer within scope; explain why a stronger layer is unsuitable:

| Layer | Action and proof |
| --- | --- |
| **Design it out** | Remove the invalid choice through the owning API, data shape, state owner or directory seam. Migrate affected callers and old examples; show the shortest wrong use is rejected while valid use works. Avoid an unrelated rewrite. |
| **Check it statically** | Encode a mechanical invariant in existing types, schema, lint, compiler or CI. Give an actionable diagnostic and supported alternative. Replay the known-bad case and valid control through the actual check. |
| **Verify behavior** | For runtime intent, drive the real entrypoint with a representative failure/recovery case. Use existing tests and project verifiers; add coverage only for an uncovered risk. Name what the evidence cannot prove. |
| **Write scoped guidance** | For judgment no check can express, keep one short instruction at its loaded owner, with scope, reason and exceptions. Retire only the prose the new mechanism actually supersedes; preserve rationale, domain constraints and useful documentation. |
| **Human judgment** | Surface unresolved intent, inaccessible evidence or a reserved decision with a precise question. Mandatory review and approval policy still apply at every layer. |

Close the correction in the existing PR, review reply or checkpoint: mistake class,
chosen owner, counterexample, valid result and residual gap. No new mandatory ledger.
Do not lower thresholds, suppress failures or substitute screenshots for speech, side
effects or algorithmic proof. Clear stale in-scope examples so the next agent copies the
supported path rather than a justified workaround. One passing case is not a universal ban.

For runtime verification, use the feature map and driver owned by the existing verifier;
an artifact must demonstrate the requested outcome, not merely show that the app ran.
Formal models and property-based checks are additional tools for suitable invariants.
Name the properties and implementation paths actually linked; a checked model alone
does not establish that the shipped code implements it.

Strengthen this inner loop before recommending more agents, recurring release fuzzing
or a software factory. Human review cost, accepted outcomes and rework matter; token
budgets and merge counts alone establish no trust. Retain explicit merge, deployment,
delegation, spending and persistent-setup permissions. Read-only reflection proposes
corrections; it does not apply them. Missing telemetry stays unknown.

This operationalizes [Lauren Tan's trust pyramid](https://www.youtube.com/watch?v=O_zcc6Xl12g&t=123s)
and [correction principle](https://www.youtube.com/watch?v=O_zcc6Xl12g&t=551s),
without importing team-specific bans or automatic-merge authority.

When the selected improvement deliberately narrows a tool's allowed API or import
edges, recommend the explicit-only [constrain](../constrain/SKILL.md) owner. It
confirms the allowlist and proves a shrinking migration baseline; it is not an
automatic retro action or a replacement for the target's stricter existing checks.

Sources: [correct](../vendor/pstack/skills/correct/SKILL.md),
[reflect](../vendor/pstack/skills/reflect/SKILL.md),
[automate me](../vendor/pstack/skills/automate-me/SKILL.md),
[encode lessons](../vendor/pstack/skills/principle-encode-lessons-in-structure/SKILL.md).

## Delegation

Owners: [swarm](../swarm/SKILL.md), [efficient frontier](../efficient-frontier/SKILL.md).

Only an explicit delegation request enters this branch. Partition independent ownership
for coverage work; use bounded candidates and a common acceptance check for a requested
bakeoff. Review each result, rerun decisive claims and synthesize in the primary context.
Prefer independent end-to-end outcomes over handoffs between frontend/backend layers.
Bound active lanes by operator review/repair capacity as well as verified allowance; finish
or checkpoint a lane before admitting another. A waiting agent or spare subscription
capacity does not outrank the current outcome. Use [priority admission](communication.md#admit-work-by-priority).
Keep the host's model, isolation, tool and lifecycle contracts. No automatic nested agents,
extra provider, background worker or upstream orchestration daemon.

Sources: [swarm](../vendor/pstack/skills/swarm/SKILL.md),
[arena](../vendor/pstack/skills/arena/SKILL.md).

## Setup and automation

Owners: [routine setup](../setup-routines/SKILL.md), [triage](../triage/SKILL.md).

For an explicit pstack/Benny/webhook setup request, select the matching namespaced adapter
and verify host integrations, permitted model roles, secrets delivery, trigger scope and
readiness before enabling anything. Keep triage thread-scoped and deduplicate by cause;
uncertain evidence is not permission to create a ticket or claim a fix. Reproduction
requires a real before/after journey before a bounded draft PR. Missing bot, Slack, tracker
or control tools block only that requested integration. Importing source activates none
of it; do not install Tailscale, expose a server or create a routine as incidental setup.

Sources: [help](../vendor/pstack/skills/poteto-help/SKILL.md),
[pstack setup](../vendor/pstack/skills/setup-pstack/SKILL.md),
[bot UI](../vendor/pstack/skills/make-bot-ui/SKILL.md),
[Benny setup](../vendor/pstack/automations/benny/skills/setup-benny/SKILL.md),
[Benny triage](../vendor/pstack/automations/benny/skills/triage-issue-reports/SKILL.md),
[Benny reproduction](../vendor/pstack/automations/benny/skills/reproduce-and-fix-issues/SKILL.md).

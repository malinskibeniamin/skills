# Change evidence routing

Authoring and review select capabilities from the changed behavior, not file extensions or
how many skills the user named. Load only applicable owners through
[skill mechanics](../writing-for-agents/SKILL-MECHANICS.md#loading-dependencies).
Review collects and evaluates evidence without editing or publishing unless explicitly asked.
An author request owns implementation and publication only through its requested endpoint.
Apply [proportionate verification](verifiability.md#proportionate-verification) before
selecting owners. The table routes relevant expertise, not a checklist of artifacts:
reuse current checks; create output only for a concrete risk, explanation or explicit
requirement. Every consumer/end-user UI PR in every consuming repository requires
[per-PR packaging](../package-my-work/PACKAGING.md#per-pr-delivery), including mixed changes
and follow-up pushes; reuse still-current captures across iterations.

Start with the user's example. If two interpretations would change the fix or the
acceptance check, [distinguish them](POTETO-NATIVE.md#framing) first. Reuse the
same case for the baseline, verification and review, not a new example per owner.

## UI decisions

For a UI task, check what the brief, supplied design, existing flows, accessibility
requirements and prior findings already settle. Keep those choices. Routine fixes,
copy changes and faithful implementations need no survey. In review, check the
agreed behavior against the change; don't start research unless comparison is in scope.

- **What should it do?** When comparing real products could change an open interaction,
  default or flow, load [ui-research](../ui-research/SKILL.md) automatically. Also load
  it for requested comparisons. Research only the gap; reuse current evidence.
  Another product's choice is evidence, not a requirement.
- **Which feels right?** If trying alternatives will settle the remaining question,
  load [prototype](../prototype/SKILL.md) for that question, not another survey.
  Skip straight there for requested runnable variants. A plan or recommendation alone
  does not authorize building them.

Resume the original task with the choice, source and a boundary case in its plan or
acceptance check. If a command menu opens on recent items, what does a first-time
user see? When building, use the matching [verification owners](#verification-owners)
to implement and replay both states. Don't run a second survey at the next phase.

## Verification owners

Web-platform work (HTML, CSS, browser APIs or Baseline compatibility):
load [modern web guidance](../modern-web-guidance/SKILL.md)
before edits; carry its guide/rule assertions through the same verification loop.

| Changed behavior / needed explanation | Owner and completion evidence |
|---|---|
| Product or maintainer improvement | [quantify-impact](../quantify-impact/SKILL.md): value sentence for obvious value; for performance, measure the affected journey before and after under the same conditions |
| Unexplained regression or repeated failed repair | [diagnosing-bugs](../diagnosing-bugs/SKILL.md): compare a working case, locate the first divergence and test the premise before another repair |
| Retryable writes, interrupted jobs or duplicate effects | [Recovery](POTETO-NATIVE.md#design): interrupt after a real effect in an isolated fixture, resume, then distinguish a replay from a legitimate new operation |
| New or changed interface, state owner, or structural invariant | [codebase-design](../codebase-design/SKILL.md): author a caller-first sketch before types; use the [curated structural probe](POTETO-ENGINEERING.md#probe-the-shortest-wrong-edit) in review against paths the diff already permits. Skip relationship-preserving mechanical moves |
| Unused/unreachable code, dead stores, duplication or feature retirement | [Semantic cleanup](verifiability.md#dead-code-and-duplication): diagnose before autofix/deletion, verify intended behavior and entry points; diagnostic clearance alone is not proof |
| Runnable behavior | [dogfood](../dogfood/SKILL.md): actual entrypoint, intended use and a credible failure/recovery path |
| State history, asynchronous completion order, or adding/replacing exploratory tests | [Stateful verification gate](../tdd/PROPERTY-BASED-TESTING.md#stateful-verification-gate): independent law, meaningful histories/faults, reset and replay limits, intended RED plus valid control; distinguish regression protection, discovery and deterministic simulation |
| Protobuf schemas (including deletions/renames), Buf/codegen config, or protobuf runtime/descriptor consumers | [protobuf](../protobuf/SKILL.md): binary, JSON, generated-source and behavioral compatibility through real consumers; validation enforcement and descriptor-driven behavior. AIP stays conditional; capability opportunities stay advisory |
| Effect compositions | [Effect development](../t3code-skills/effect-development/SKILL.md): match affected APIs and patterns to the installed version's guidance; existing application work needs no setup or migration task |
| GitHub Actions jobs, actions, permissions or events | [CI maintenance](../t3code-skills/ci-maintenance/SKILL.md): trigger, checkout, credentials, untrusted inputs and least-privilege checks |
| JavaScript workspace-package registration, exports or publication status | [Package development](../t3code-skills/package-development/SKILL.md): repo-native registration, focused tests and intended packed contents |
| Checked-in third-party code, skills, assets or generated snapshots | [Vendored assets](../t3code-skills/vendored-assets/SKILL.md): pinned provenance, retained licenses, deterministic regeneration and consumer checks |
| Customer-facing surface | [visual-review](../visual-review/SKILL.md): inspect affected rendered behavior; use the [PR evidence procedure](../commit-push-pr/REFERENCE.md#frontendcustomer-facing-detection--screenshot-table-phase-5) when captures/comparisons help review or are required |
| Unexpected geometry changes on load or after interaction | [Layout-shift replay](AGENT-BROWSER.md#layout-shift-replay) through the existing web verifier: compare the same cold load and interaction at two widths; trace moved elements to the cause. Expected user-driven reflow is not a defect |
| Web UI motion changed or requested | [animate](../animate/SKILL.md): inspect purpose, interruption, keyboard/touch and reduced motion; [remove-animations](../remove-animations/SKILL.md) for subtraction-only cleanup, [improve-animations](../improve-animations/SKILL.md) for a prioritized audit/roadmap, [animation-performance](../animation-performance/SKILL.md) for measured frame problems |
| Web drag, swipe, sheet, reorder or hold interaction | [gestures](../gestures/SKILL.md): direct tracking, bounded resistance, signed release velocity, snap/momentum ownership, catch/cancel and non-drag alternatives; reuse existing primitives and report physical-device coverage separately |
| Mobile web viewport, keyboard, touch, safe-area or PWA behavior | [mobile-native](../mobile-native/SKILL.md): reproduce the phone/browser symptom, preserve zoom and native activation; distinguish emulation from physical-device evidence, not a React Native or Swift route |
| Content/layout stress or overflow at valid data bounds | [break-ui](../break-ui/SKILL.md): schema-backed fixtures through the real component; reuse dogfood captures and keep audit requests read-only |
| Sonner toast setup, styling or lifecycle | [ask-sonner](../ask-sonner/SKILL.md): installed types and existing Toaster wrapper, one notification per operation, settled outcome and persistent error path; other toast libraries keep their existing owner |
| Backend/API/Protobuf/frontend-backend contracts, architecture, data flow or workflow changes without explanatory screenshots/video | [excalidraw-diagram](../excalidraw-diagram/SKILL.md) and its [PR comparison](../excalidraw-diagram/PR-WORKFLOW.md): required source-grounded architecture/sequence/flow diagram; Excalidraw preferred, inline Mermaid fallback; captures do not waive unexplained non-UI contracts |
| Logic, ownership or code shape needs a small explanation | [show-me](../show-me/SKILL.md): smallest useful diff sketch, tree or Mermaid; omit visuals that add no understanding |
| Every authored UI change; requested polished demo or shareable recording | [package-my-work](../package-my-work/SKILL.md): capture resolution, correct input cues/movement, detail focus and delivery-size playback; reuse real footage and existing renderers; require a current polished clip before author delivery, with missing capture access reported as blocked or explicitly waived; review-only stays read-only |
| PR creation/update | [pr](../pr/SKILL.md): value, reviewer focus, before/after evidence, risk and rollback; separate core changes from generated/mechanical files |

Prefer a short inline result over an evidence file. For useful visual comparisons,
capture the actual base/candidate without disturbing the active worktree. Reuse a focused
screenshot pair; add annotations only when the delta is hard to find. For authored UI changes,
package a current real clip through `package-my-work`; for other work, record video only
when motion/interaction needs it or it is requested.
Then follow [review-video storytelling](../commit-push-pr/VIDEO.md) and the existing
capture/hosting procedure. Use real product/terminal output, not synthetic proof.

A request to build product motion is different from a request to animate an explanation.
Do not add UI animations, generated images or extra movies merely to decorate a PR.
For an explicitly requested customer demo, `/demo` documents the capture-first browser,
asciinema, narration, and walkthrough stack in [its recording recipes](../demo/RECORDING.md).
It is user-invoked; the recipes do not grant publication permission or replace PR evidence.
When explicitly requested creative media needs installed HyperFrames or image-generation
capabilities, use those available owners; do not assume they ship with this harness. They
cannot replace real captures, tests or measurements. Interactive planning remains with
[visual-plan](../visual-plan/SKILL.md) when the task actually calls for that planning surface.

Refresh retained artifacts after edits or base changes; reuse still-current evidence across
self-review and publication. Missing or inaccessible evidence stays an explicit limit, never
fabricated proof. Excalidraw rendering failures use the required inline Mermaid fallback;
they do not waive eligible changes' visual explanation. Apply the [hosted-body evidence gate
and scoped exceptions](../commit-push-pr/REFERENCE.md#frontendcustomer-facing-detection--screenshot-table-phase-5).
Other explicitly required project/user evidence keeps its blocker/waiver behavior.
Optional media tooling gaps do not block non-UI changes. Missing required UI packaging
uses the blocker/waiver rule above, not an automatic fallback to stills.

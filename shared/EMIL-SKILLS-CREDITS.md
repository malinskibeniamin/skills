# Emil Kowalski skills: selection and provenance

Maintain ten focused web skills from [emilkowalski/skills](https://github.com/emilkowalski/skills),
reviewed at [`ea0f5d899893ac08b4ca2e6d7742366844f86882`](https://github.com/emilkowalski/skills/tree/ea0f5d899893ac08b4ca2e6d7742366844f86882/skills).
They cover interface research, motion, frame diagnosis, terminology, mobile web,
data stress, toasts and direct manipulation. Consolidate overlapping motion workflows;
preserve existing design/prototype owners. Upstream defaults need adaptation to
our accessibility, runtime, and endpoint contracts rather than wholesale installation.

```text
Distinct web capability -> ten canonical skills -> Claude registration + generated Codex proxies
Overlap/stack conflict -> existing owner or defer -> smaller discovery surface
Both paths -> source/license retained -> offline distribution and repository checks
```

## Documentation and local use

[Official documentation](https://aiforui.dev/skills) supplies before/after demos,
example prompts, when-to-use guidance and pairings. Use it for examples,
not as a runtime dependency or an instruction to install the full upstream suite.
The selection table below maps those names to our existing owners; `write-swift`
remains in the source snapshot but is not listed in the new docs.

The docs' symptom-first examples inform [motion triage](../animate/SKILL.md#choose-the-motion-lane):
separate waiting on unnecessary motion, retained motion's timing, dropped frames and
gesture handoffs before choosing a fix. Upstream `choreograph`, `review-animations`
and `find-animation-opportunities` still resolve to `animate`, not new commands.
Pairings load only when the task needs them and retain its read-only/build endpoint.
Compare the same state/input before and after; upstream demos do not verify a consumer's
behavior, frame rate or physical-device feel.

## Selection

Rows refer to `skills/<name>/SKILL.md` at the snapshot revision above, unless a separate revision is linked.

| Upstream skill | Decision | Reason/local owner |
|---|---|---|
| [`ask-emil`](../vendor/emil/skills/ask-emil/SKILL.md) | Consolidate | [Ask Ben](../ask-ben/SKILL.md) and [change evidence](change-evidence.md) select local design owners; no second assistant router |
| [`ui-research`](https://aiforui.dev/skills/ui-research) | Add | Compare real interfaces before building; return one cited recommendation or a requested handoff, not a prototype |
| [`gestures`](https://aiforui.dev/skills/gestures) | Add | Direct tracking, rubber banding, signed release velocity, momentum, snap points and catch/cancel behavior |
| [`choreograph`](https://aiforui.dev/skills/choreograph) | Consolidate | Multi-element timing lives in `animate/REFERENCE.md`; no separate choreography router |
| [`animate`](https://aiforui.dev/skills/animate) | Add | Purpose-first implementation; also owns scoped motion review, audit, and opportunities |
| [`fix-layout-shift`](../vendor/emil/skills/fix-layout-shift/SKILL.md) | Consolidate | [Cold load and interaction replay](AGENT-BROWSER.md#layout-shift-replay) reuse the existing verifier and pinned cause catalog |
| [`interrupt-ui`](../vendor/emil/skills/interrupt-ui/SKILL.md) | Consolidate | [Mid-flight reproduction and replay](../animate/REFERENCE.md#interruption) extend `animate`; `gestures` still owns drag/re-grab physics |
| [`animation-performance`](https://aiforui.dev/skills/animation-performance) | Add | Frame-driver/rendering diagnosis is narrower than general `ux-performance` |
| [`animation-vocabulary`](https://aiforui.dev/skills/animation-vocabulary) | Add | Reverse lookup of motion terms; answer-only, no implementation |
| [`mobile-native`](https://aiforui.dev/skills/mobile-native) | Add | Mobile **web** viewport/touch/keyboard/PWA behavior, not native development |
| [`break-ui`](https://aiforui.dev/skills/break-ui) | Add | Explicit schema-backed fixture/layout stress; complements lifecycle `dogfood` |
| [`ask-sonner`](https://aiforui.dev/skills/ask-sonner) | Add | Sonner-specific operation, styling, and placement guidance; existing UI wrapper wins |
| [`review-animations`](https://aiforui.dev/skills/review-animations) | Consolidate | Read-only review mode in `animate`; general visual findings stay with `visual-review` |
| [`improve-animations`](https://aiforui.dev/skills/improve-animations) | Add | Distinct audit/roadmap entrypoint for retained motion; `animate` owns execution, with no executor dispatch or extra approval gate |
| [`remove-animations`](https://aiforui.dev/skills/remove-animations) | Add | Subtraction-only cleanup with hidden-state, completion, unmount and focus safeguards |
| [`find-animation-opportunities`](https://aiforui.dev/skills/find-animation-opportunities) | Consolidate | Purpose/frequency gate and rejected candidates in `animate`; no forced additions |
| [`emil-design-eng`](https://aiforui.dev/skills/emil-design-eng) | Keep existing owner | Its motion/component craft already appears in `visual-review/REFERENCE.md` |
| [`apple-design`](https://aiforui.dev/skills/apple-design) | Keep existing owner | Continuity, gestures, feedback, and reduced motion overlap `animate`/`visual-review`; avoid another broad taste router |
| [`prototype`](https://aiforui.dev/skills/prototype) | Keep ours | Existing `prototype/UI.md` owns variants; upstream cleanup conflicts with retained evidence |
| [`learn-taste`](https://aiforui.dev/skills/learn-taste) | Keep ours | Existing `learn-taste/SKILL.md` owns scoped, evidence-backed design corrections and project persistence; retain its invocation/endpoint contract |
| [`pick-ui-library`](https://aiforui.dev/skills/pick-ui-library) | Skip | Fixed choices can override the caller's library or registry; use existing primitives and current package evidence |
| [`animate-expo`](https://aiforui.dev/skills/animate-expo) | Defer | Expo/Reanimated is outside this web harness's current stack |
| `write-swift` | Defer | Native Swift requires a separate toolchain/version-aware workflow |

## Posted packaging brief

[`/package-my-work`](../package-my-work/SKILL.md) is a separate local adaptation of
[Emil's packaging brief](https://x.com/emilkowalski/status/2122704498334339368): resolution,
input-specific cues/movement, detail zoom and presentation craft. Its source was not present
in the public repository/catalog on November 17, 2026; [provenance](../package-my-work/PROVENANCE.md)
distinguishes the supplied brief from unpublished course material. No upstream bytes or
new license claims were added to the snapshot for that brief. `/demo` and requested PR videos
reuse its craft layer. The owner requires a polished clip for every authored UI change;
review-only requests stay read-only and publication retains its original scope.

## Adapted files

- [`ui-research/SKILL.md`](../ui-research/SKILL.md): [upstream workflow](../vendor/emil/skills/ui-research/SKILL.md)
  adapted for isolated, read-only research. Distinguish measured values from proposals;
  a requested handoff is a prompt, not authorization to delegate.
- `gestures/SKILL.md` and `REFERENCE.md`: upstream same-name entrypoint; separate
  tracking from release, retain existing primitives, make velocity units/direction explicit,
  and preserve cancellation, zoom, accessible alternatives and physical-device limits.

- `remove-animations/SKILL.md`: upstream same-name entrypoint; preserve essential
  feedback and lifecycle behavior, with no new motion, dependency changes or invented usage counts.
- `improve-animations/SKILL.md`: upstream same-name entrypoint, `AUDIT.md` and
  `PLAN-TEMPLATE.md`; reuse local craft guidance, inline audits, requested plans only.
- `animate/SKILL.md` and `REFERENCE.md`: upstream `animate`, `RECIPES.md`, and the
  review/opportunity entrypoints; broad audits now have the `improve-animations`
  front door. Upstream `choreograph` and its recipes add Together/Overlap/Sequence/Carry
  relationships, bounded timelines and cancellation-safe sequencing here rather than
  another command. Exact timing/curve candidates retained without turning every upstream
  preference into a blocking rule. The vendored `interrupt-ui` guidance informs
  reversal replay and stale-exit checks without changing modal/focus ownership.
- `animation-performance/SKILL.md`: upstream same-name entrypoint, with measured
  diagnosis and browser/version-dependent acceleration instead of blanket GPU claims.
- `animation-vocabulary/SKILL.md` and `GLOSSARY.md`: upstream same-name entrypoint;
  glossary moved behind the naming-only trigger, technical definitions corrected.
- `mobile-native/SKILL.md` and `PLATFORM.md`: upstream same-name entrypoint, scoped
  to symptoms; preserve zoom, native activation, selection, scroll, and keyboard behavior.
- `break-ui/SKILL.md` and `CATALOG.md`: upstream same-name entrypoint and catalog;
  use real fixtures without forcing production edits, a persistent toggle, or a fix gate.
- `ask-sonner/SKILL.md` and `RECIPES.md`: upstream same-name entrypoint;
  installed types/current docs own the API instead of copying a drifting prop table.

## Compatibility decisions

- Remove readiness greetings and wait-for-a-question rituals. Start the requested work.
- All skills inherit the selected model. No automatic agents, worktrees, background
  processes, installs, source rewrites, or external actions arise from loading guidance.
- Explain/review/audit requests return findings; build/fix follows project TDD,
  verification, commit/push, and explicit stop boundaries. Plans are saved only on request.
- Reuse `@/components/ui/`, Button/Link, tokens, React Compiler, env, and routing owners.
  Fix styling at the source instead of promoting global `!important` overrides.
- Treat frequency/timing/blur thresholds as starting heuristics, not measured facts.
  Reduced motion may remove non-essential animation entirely. Keyboard feedback is
  equivalent, not categorically forbidden. Layout changes retain their flow semantics.
- Hardware acceleration is progressive enhancement; Motion can use WAAPI as well as
  main-thread code. Static analysis cannot prove frame rate or perceived feel.
- Gesture tracking is 1:1 only within bounds; resistance is deliberate beyond them.
  Release can use inertia, a velocity-seeded spring or an interruption-safe CSS transition;
  none automatically makes re-grab continuous. Keep a single release driver. Do not copy
  upstream's universal spring/keyframe bans, automatic Vaul adoption or blanket render-cost claims.
- Choreography preserves intentional flow, semantic controls and immediate activation.
  Motion `sync` already permits concurrent exits/enters; `popLayout` changes flow, not
  just timing. Cancel async continuations, not just animation controls. Avoid ref writes
  during render, inertness-free duplicate views and decorative hover completion gates.
- Keep pinch zoom through gesture ownership. `dvh` is not a cross-browser keyboard
  guarantee. Physical-device checks remain explicitly unverified when unavailable.

Corrections were checked against [Motion performance](https://motion.dev/docs/performance),
[MDN touch-action](https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/Properties/touch-action),
and [MDN reduced motion](https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/At-rules/@media/prefers-reduced-motion).
Gesture/choreography adaptations were also checked against [Motion drag](https://motion.dev/docs/react-drag),
[AnimatePresence modes](https://motion.dev/docs/react-animate-presence), and
[MDN pointer capture](https://developer.mozilla.org/en-US/docs/Web/API/Element/setPointerCapture).
Sonner examples require the installed package's types; optional multi-toaster exports
and callback/return semantics are deliberately not frozen here.

## Native workflow handoffs

`/remove-animations` -> `/improve-animations` -> `/animation-performance`: subtract
first, audit retained motion second, profile remaining frame problems last. The sequence
never promotes an audit into source editing or promises measured gains without traces.

Before the November 1 import, `improve-animations` was consolidated into `animate`
and had no separate removal entrypoint. Upstream's new `remove-animations` and the requested sequence
justifies separate subtraction and roadmap triggers without duplicating the craft owner.

Keep the existing front doors and load only the capability the task needs:

- [UI decisions](change-evidence.md#ui-decisions) connects authoring, [product planning](POTETO-NATIVE.md#product-and-planning),
  [visual plans](BUILDER-SKILLS-CREDITS.md#host-compatibility) and [design implementation](INTERFACES.md#build-design).
  [Ask Ben](../ask-ben/SKILL.md), [research](../research/SKILL.md) and [UI prototypes](../prototype/UI.md)
  reach the same model-invoked owners. A research question ends in a recommendation;
  an embedded decision becomes a check in the original workflow. The prompt hook keeps
  questions distinct from delivery requests; skill selection stays with the host.
- `/work` and `/review` use [change evidence](change-evidence.md) to reach motion,
  mobile-web symptoms, data/layout stress and Sonner guidance conditionally.
- [Visual review](../visual-review/REFERENCE.md#motion-decision-framework) uses
  `animate` as the motion owner instead of maintaining a second recipe set;
  naming-only questions use `animation-vocabulary`, not an implementation workflow.
- Direct-manipulation changes reach `gestures` through change evidence, visual review,
  UI prototypes, `animate`, `mobile-native` and Sonner diagnosis. `gestures` owns physics;
  mobile guidance owns browser friction, Sonner owns its driver, and `animate` owns choreography.
- [UI prototypes](../prototype/UI.md#2-generate-radically-different-variants) load
  motion, data-stress or mobile guidance only when it helps answer the prototype question.
- [Layout-shift replay](AGENT-BROWSER.md#layout-shift-replay) uses Emil's cause
  catalog for unexpected geometry; frame drops go to
  [animation performance](../animation-performance/SKILL.md).

These handoffs do not install Emil's whole stack, replace existing components or grant
editing/delivery permission. The adapted skills remain the source of craft guidance;
the local workflow remains the source of scope, evidence and endpoint rules.

## Refresh and verify

The complete upstream `skills/` tree, README, cheatsheets and MIT license are retained
byte-exact in [`vendor/emil`](../vendor/emil), including deferred and consolidated
skills as reference material, not registered commands.
[`vendor/emil.lock.json`](../vendor/emil.lock.json) records the immutable revision and
SHA-256/mode of every file. The selection above accounts for the current source
inventory; only the local owners register as skills. Sonner APIs still come
from installed types/current docs, not the snapshot's prop table. Keep native/fixed-stack
skills deferred and all ten registrations intact; `learn-taste` retains its existing owner.
Instruction checks do not prove rendered behavior, frame rate or perceived feel.

Refresh explicitly from a separate upstream checkout; nothing fetches on skill invocation:

```sh
git clone https://github.com/emilkowalski/skills.git /tmp/emil-skills-upstream
python3 scripts/vendor-emil.py --source /tmp/emil-skills-upstream --revision <reviewed-full-commit-sha>
python3 scripts/vendor-emil.py --check
```

The importer reads committed Git blobs (not a dirty working tree), preserves resource
bytes/modes, copies the upstream license into all ten host skills, and rejects
snapshot/license drift before overwriting managed state. A same-pin rerun produces no
diff. Review source/license changes first, then reconcile adaptations manually outside
the snapshot; do not execute upstream greetings, delegation, worktree, forced feedback,
or automatic plan-writing instructions. Preserve the compatibility decisions above.
Reassess deferred/overlapping skills only if stack or owner boundaries change.

Edit `.claude-plugin/plugin.json` and `scripts/generate-skill-catalog.sh` for discovery;
regenerate rather than editing Codex proxies or router rows manually:

```sh
bash scripts/generate-skill-catalog.sh
bash evals/run.sh emil-vendored-skills
bash evals/run.sh emil-workflow-routing
bash evals/run.sh skill-writing-quality
bash evals/run.sh skill-md-hygiene
bash scripts/generate-skill-catalog.sh --check
bun run lint:fix
bun run type:check
```

Each adapted skill includes the upstream MIT license, copyright 2026 Emil Kowalski,
from [LICENSE at the reviewed revision](https://github.com/emilkowalski/skills/blob/ea0f5d899893ac08b4ca2e6d7742366844f86882/LICENSE).

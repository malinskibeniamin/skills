---
name: animate
description: "Build, review, or plan web UI motion: transitions, easing, springs, choreography, staggers, and view swaps. Fix mid-animation snaps, restarts, or ignored input. Use gestures for direct manipulation."
---

Choose motion that explains a state change without delaying the user's task.
Adapted from Emil Kowalski; [source and selection](../shared/EMIL-SKILLS-CREDITS.md).
Recorded product walkthroughs use the [demo recording stack](../demo/RECORDING.md),
not UI animation. `/demo` remains user-invoked; this pointer grants no publication scope.

## Endpoint

- Build/fix: implement the requested motion through the project's TDD and delivery gates.
- Review: report evidenced defects; leave source unchanged.
- Audit/plan/opportunities: rank improvements or justified additions; leave source unchanged.
  Save plans only when requested. Do not turn an audit into an execution wave.

## Choose the motion lane

Use the symptom, not the word "slow", to select the next step. Inspect the interaction
before prescribing removal, shorter durations or a performance fix.

| Request / observed symptom | Local owner |
|---|---|
| "The app feels slow" because motion makes people wait | [remove-animations](../remove-animations/SKILL.md) for subtraction; this skill for retained motion's timing |
| "The sidebar is janky" / frames visibly stutter | [animation-performance](../animation-performance/SKILL.md): capture a trace before optimizing |
| "The menu snaps when I close it while it is opening" / clicks are ignored until motion settles | This skill's [interruption replay](REFERENCE.md#interruption), adapted from `interrupt-ui` |
| "The drawer jumps when I let go" / a flick ignores direction | [gestures](../gestures/SKILL.md): tracking, release and interruption |
| "The two views fight while the card resizes" | This skill's [choreography](REFERENCE.md#choreography), not another command |
| "Survey the app and plan motion fixes" | [improve-animations](../improve-animations/SKILL.md); audit/plan stays read-only |
| "What should and shouldn't animate here?" / "review this popover" | This skill's review/opportunity mode below; findings, not implementation |
| "What's it called when a popover grows from its button?" | [animation-vocabulary](../animation-vocabulary/SKILL.md); naming alone authorizes no build |

For reduced-motion or top-layer web-platform work, load
[modern web guidance](../modern-web-guidance/SKILL.md) before choosing APIs.
Keep project tokens and this owner's purpose/interruption rules; verify both preferences.

## Decision sequence

1. Inspect the component, existing motion tokens, installed library/version, input paths,
   and product context. Use the existing UI primitives before inventing a component.
2. Name the purpose: feedback, spatial continuity, state indication, explanation,
   or rare delight. Repeated navigation, command palettes, and data-reading surfaces
   favor instant changes. Frequency is a heuristic, not an invented daily-use metric.
   Keyboard users get equivalent feedback without a waiting period.
3. Choose the cheapest faithful driver: CSS transitions for state changes;
   `@starting-style` for supported entry transitions; WAAPI for imperative control;
   an installed spring/motion library for gestures, layout, or exit lifecycles.
   Read installed types and current official docs before using library-specific APIs.
   For drag/swipe/sheet physics, load [gestures](../gestures/SKILL.md); it owns tracking,
   release velocity, resistance, scroll arbitration and re-grab continuity.
4. Prefer explicit `transform`/`opacity` transitions. Apply valid input immediately and
   retarget from the current rendered value. Keep visual exit presence separate from
   logical state; invalidate stale exit work on reversal and cancel pending work on unmount.
   Scale anchored surfaces from their trigger; keep centered dialogs centered.
5. Reuse tokens. For new tokens and component-specific starting points, read
   [REFERENCE.md](REFERENCE.md); profile instead of assuming hardware acceleration.
   For surface/icon motion recipes, read [interface compatibility](../shared/INTERFACES.md#better-ui),
   then [better-ui](../jakubkrehel-skills/better-ui/SKILL.md); its fixed values never override project tokens or instant feedback.
6. Respect reduced motion, hover capability, focus, and cancellation from the start.
   Remove non-essential movement; instant state changes are valid. Keep essential
   meaning available without animation. Gate hover with `(hover: hover) and (pointer: fine)`.
7. Use the [interruption replay](REFERENCE.md#interruption) for reversible motion.
   Exercise enter/exit, keyboard, reduced motion and touch at the real entrypoint;
   record what was observed and what needs a device.

For multiple elements responding to one event, read
[choreography](REFERENCE.md#choreography): choose what stays still, run related parts
together, and sequence only meaningful dependencies. Keep interaction immediate;
prevent stale async continuations from restarting a canceled sequence.

## Review and planning

For subtraction-only cleanup, load [remove-animations](../remove-animations/SKILL.md).
For a codebase-wide audit or prioritized roadmap, load
[improve-animations](../improve-animations/SKILL.md); this skill remains the craft owner.

Review purpose/frequency, easing/timing, origin, interruption, frame cost, accessibility,
and cohesion. Cite `file:line` plus visible or trace evidence; distinguish craft suggestions
from reproducible defects. Existing deliberate tradeoffs are context, not automatic findings.
Describe a finding as observed behavior -> proposed behavior -> why it helps. Compare the
same state/input at normal speed; a source demo is a reference, not proof of this app's result.

For opportunity searches, show the eligible location, purpose, expected frequency,
recipe, and rejected candidates. No surviving opportunity is a valid result.
For a roadmap, rank confirmed findings by user impact and effort; include exact target
values, existing tokens, scope, rollback, and a real feel-check in each requested plan.

Report the decision, ingredients, verification, and limits briefly. A code-only review
cannot approve perceived feel or claim measured smoothness. For measured frame problems,
load [animation-performance](../animation-performance/SKILL.md); for general visual critique,
load [visual-review](../visual-review/SKILL.md) per the
[dependency-loading contract](../writing-for-agents/SKILL-MECHANICS.md#loading-dependencies).

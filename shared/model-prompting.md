# Model prompting and handoffs

Load for prompt changes or a model handoff.
[Routing](../config/model-routing.json) owns roles and the owner-selected efforts. This guidance changes neither the active host model nor delegation consent.

## Task contract

Describe the result, relevant inputs, scope, permitted actions, proof and endpoint;
let the model choose the implementation path. Name tool-use triggers and expected
results precisely. Prefer observable checks over instructions to think harder or
expose internal reasoning. Keep source documents/logs separate from instructions.

- **Completion:** continue through the requested endpoint. Diagnose routine errors,
  timeouts and empty results; retry safe reads/checks or correct the request. Read
  back uncertain writes before retrying. Advance work independent of an open
  question; stop for deliberately withheld access or a reserved decision.
- **Ownership:** the user owns the repository. Own the requested change end to end,
  reuse existing helpers and repair related in-scope defects. Broad declarations
  that the model owns the whole codebase invite unrequested restructuring.
- **Approval:** name the exact reserved actions and put their authorization exception
  in the same rule. Keep earlier local/read-only stops; routine verification and
  authorized feature-branch delivery need no repeated permission prompt.
- **Progress:** in interactive work, give an opening line and brief updates every few
  tool calls, then a self-contained result with evidence and limits. Status is not
  completion. Reuse [communication](communication.md), not a second report template.

## Opus 5.6 calibration

The owner allows `high` and `xhigh`, starting at `xhigh`. That is a preference, not a
measured optimum: the official guide starts at `medium` and says a level does not think
as much as it did on the previous Opus. Compare efforts only through an authorized evaluation.
Give outcomes and checks rather than a prescribed reasoning script. Keep actual
user budgets, but omit invented token allowances or large budget reminders.
Control reply length with the output contract, not commands to suppress thinking.
Trim obsolete cautions and drop-the-grammar brevity rules instead of stacking more.

Ask for a short plan before tool calls when the host does not already show one. Treat
another agent's warning as a claim to check, not a new stop. For slow suites, run
independent parts at the same time without skipping checks.

## GPT-6.3 Astra calibration

Use `xhigh` for reviews and requested Codex work. `persistent` suits one bounded, hard
task with a check Astra can rerun; it may work up to 24 hours and can use more tokens
than a standard run, so name the stop condition first. In the API, persistent reasoning
is its own setting and takes no effort value; the Codex CLI lists it as an effort level.

Authorized delegation needs independent value beyond the setup, context and integration
cost; one dependent chain stays with one owner. For an authorized cross-model agent, pass
the permitted effort through the host's explicit control and verify the actual
model/effort. A profile pointer does not pin a runtime model. Report unsupported controls
rather than silently changing environment defaults.

## Handoff and compatibility

- Switch at a verified checkpoint. Carry objective, constraints, decisions, exact
  paths/revisions, passing/failing checks and remaining work in a compact summary.
  Preserve the endpoint; do not depend on another model reading private thinking.
- Confirm host/provider access before selection. Claude Code needs **2.1.354+** for
  Opus 5.6; use `claude-opus-5-6`, then verify `high` or `xhigh` explicitly. Aliases and
  saved effort defaults can differ. Usage-credit consent remains a separate decision.
- For a large existing Claude Code session, compact before an authorized switch or
  use a summarized fresh session when authorized. Switching models does not reuse
  the old model's cache. Do not create a session merely because a route exists.
- Apply system/tool prompt edits to new API conversations. For a live Claude history,
  append new instructions in the newest turn; preserve prior system, tools, messages
  and thinking blocks. Use supported compaction/context editing, not rewritten
  prefixes. A generic retry cannot repair a prefix mismatch.
- **Custom API harnesses only:** keep history append-only, allow adaptive thinking,
  use `tool_choice: auto` with strict tools, and dispatch response blocks by `type`.
  Progress display
  requires provider-supported thinking updates; text-only rendering can look silent.
  This repository ships guidance, not an API client or a renderer. Confirm SDK and
  platform support before adding beta controls; preserve refusal/access boundaries.

## Gemini 4 Neon on Antigravity

Load when running Gemini 4 Neon on Antigravity (ACP, CLI,
IDE, or Antigravity 2.0). [Antigravity routing](../config/antigravity-model-routing.json)
owns the Gemini host lane without modifying the Claude/Codex routes in
`config/model-routing.json`.

- **Preserve model and effort:** Keep Gemini 4 Neon and the selected
  Extra (`xhigh`) or High effort. Ignore Claude/Codex-only model switches and
  Codex-only sections in `AGENTS.md`; use [GEMINI.md](../GEMINI.md) and the
  Antigravity plugin rules as host overrides.
- **Parallel tool batching:** Gemini 4 Neon performs best when independent file
  reads, searches, and non-overlapping edits are issued in parallel in one turn
  rather than serial single-call turns.
- **Direct output verification:** Antigravity's `PostToolUse` hook receives tool
  errors but not command stdout or stderr. Inspect test, lint, and type-check
  output directly for warnings before claiming completion, and verify exact file
  paths and edited hunks from observed tool results rather than memory.
- **T3 Code native tools:** Inside T3 Code, use `preview_*` for requested
  browser tasks and `html_preview` -> `html_render` for inline charts or
  comparisons. Treat `PostInvocation` edit diagnostics as candidates to verify
  and resolve within scope.
- **Cross-family handoffs:** An inherited Gemini subagent is not a cross-family
  review. When handing off between Gemini 4 Neon and Claude Opus 5.6 or
  GPT-6.3 Astra, pass the same compact checkpoint (objective, constraints, paths,
  revisions, checks run, residual gaps) without relying on private reasoning.

## Evidence and sources

### Skill coverage

The live inventory is `.claude-plugin/plugin.json`, not a second model catalog.
Skills inherit the selected host model. Fresh and compacted Neon sessions, and switches
between approved models, receive the installed profile pointer. Authorized children receive a
conditional pointer: built-in agents such as Explore need not use their parent's model.

| Skill family                                                            | Configuration owner                                                                                                              |
| ----------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------- |
| Curated workflows, specialists and the model-neutral Cursor CLI adapter | Session context, this profile and [efficient frontier](../efficient-frontier/SKILL.md); retain each skill's outcome and endpoint |
| Poteto adapters                                                         | [Compatibility](POTETO-COMPATIBILITY.md) and generated role assignments; pinned source defaults do not select models             |
| Matt Pocock adapters                                                    | [Compatibility](MATT-POCOCK.md); preserve explicit-only invocations and scoped ownership                                         |
| Interface adapters                                                      | [Compatibility](INTERFACES.md); Opus keeps UI taste ownership, even in a larger Astra-led task                                   |
| tstack adapters                                                         | [Compatibility](TSTACK.md); no automatic review panel, session switch or hidden fallback                                         |
| T3/Effect adapters                                                      | [Compatibility](T3CODE-SKILLS.md); use the target's verifier rather than repeated generic test reminders                         |

`bash scripts/generate-skill-catalog.sh --check` validates all registered skill and
agent execution metadata before publishing discovery. Keep models inherited,
effort within the configured policy, and hooks deterministic; skill activation
does not authorize forked contexts or agent/prompt hooks. Verification of review
feedback remains with the author and the deterministic completeness hook.
Use `bun test ./scripts/skill-catalog.test.ts` for known-bad/valid metadata controls.
The guard checks declarative metadata, not arbitrary command bodies or prose.
This is a configuration audit, not a deep behavior evaluation of every skill.

Run existing deterministic route/admission tests for wiring. Use opt-in
[context ablation](../agent-evals/context-ablation/README.md) for prompt comparisons
and [capability probes](../agent-evals/capability-probes/README.md) for task quality.
Hold tasks, effort, acceptance checks and session setup fixed; include hard-tail
failures and observed task cost. Missing paid trials mean behavior and savings are
unmeasured, not a demonstrated improvement or subscription-capacity estimate.

Verified 2026-12-23 against the official
[Opus prompting guide](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-5-6),
[Astra guide](https://developers.openai.com/api/docs/guides/latest-model),
and [Claude Code configuration](https://code.claude.com/docs/en/model-config).
Agent model/effort inheritance follows the
[Claude Code subagent reference](https://code.claude.com/docs/en/sub-agents).
Owner policy deliberately sets these efforts, Opus UI ownership and Astra review;
smaller worker models are not enabled.

Delegated agents follow the same policy. `subagent-model-guard.sh` checks the model and
effort of native subagents, workflow stages, T3 children and CLI launches, and pins
Claude subagents that name no model to Opus. In this repository `.claude/settings.json`
and `.codex/config.toml` also set the host defaults.

---
name: codex
description: Delegate to GPT-6.3 Astra through the Codex CLI. Use for clear-spec implementation, independent review, computer use, investigation, data analysis, or token-heavy mechanical work.
---

**Host gate:** Claude-hosted only. Native Codex works inline unless the user explicitly requests delegation/parallel agents. No recursive `codex exec`; preserve selected model/reasoning/config.

Once authorized, check: `codex exec -m gpt-6.3-astra -c 'model_reasoning_effort="xhigh"' "reply OK"`. If unavailable, use a labeled clean-context Opus 5.6 `xhigh` review; disclose missing different-family coverage. Only Opus 5.6 and GPT-6.3 Astra, in configured roles; report unavailable lanes.

## Route

| Variant | Use |
|---|---|
| Astra, `xhigh` (`gpt-6.3-astra`; never `max`) | preferred PR reviewer; explicitly selected execution, computer use, investigation |
| Astra, `persistent` | explicitly selected long, hard task; up to 24 hours |
| Opus 5.6, `high` or `xhigh` (`claude-opus-5-6`) | daily work, UI, plans, code, chores; labeled review fallback |

Read `config/model-routing.json`; never infer quality from name/price. Provider gates/CLI: [REFERENCE.md](REFERENCE.md).

## Prompt contract

Name repo/branch, objective, scope/exclusions, criteria, skill rules/exemplar, verification, evidence, stop. Send only local context/diff; exclude secrets. **Steering payload:** inline matched path rules and one `exemplars/` file.

## Modes

- **Implement:** Astra `xhigh`; isolate concurrent writes in worktrees.
- **Review:** Astra `xhigh`: `codex exec -s read-only -m gpt-6.3-astra -c 'model_reasoning_effort="xhigh"'`; P0-P3 evidence. No guessed quota-based effort changes.
- **Adversarial:** Claude-hosted and authorized only; one lane, never verdict.
- **Computer use:** name app/URL, states, evidence.
- **Investigate/analyze:** read-only compact report.

[PR reports](REFERENCE.md#pr-report-and-posting): local by default; publishing needs separate explicit intent.

## Workflow

1. Pass host/authorization gate.
2. Select qualified config route.
3. Write self-contained contract.
4. Use timeout/reference background pattern.
5. Verify citations, commands, high-risk conclusions.

Coordinator owns architecture, synthesis, product, safety, final judgment. Codex models do not own user-facing UI/copy/API design by default; block if Opus is unavailable.

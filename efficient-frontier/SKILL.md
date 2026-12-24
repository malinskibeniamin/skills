---
name: efficient-frontier
description: Select Opus for daily work and Astra for reviews and long hard tasks; preserve selected models and explicit delegation.
---

Delegation: read [Poteto](../shared/POTETO-NATIVE.md#delegation).
Use [tool choice](../shared/communication.md#protect-attention-while-working).

Roles: `config/model-routing.json`; omit subjective prompt scores.

1. Opus 5.6 `xhigh` (or `high`): daily/plans/code/UI. Authorized Astra `persistent`: `quality_first.hard`; otherwise Opus `xhigh` inline. Fix context/tools/checks first; length or a failed test alone is not escalation.
2. Astra `xhigh` reviews via `/codex`; unavailable: labeled clean-context Opus `xhigh`, disclose missing different-family coverage.
3. Opus owns UI/copy/API design; unavailable: report blocked.
4. Chores: inline Opus; user-selected Codex execution/computer use/investigation: Astra.
5. Only Opus 5.6 and GPT-6.3 Astra; Antigravity: Gemini 4 Neon; never `max`. Report unavailable.
6. User explicitly authorizes a different-family pass; routing is not consent.
7. `ultra`: explicit delegation or `/swarm`; API-only features: [reference](../codex/REFERENCE.md#routing-notes).

Preserve selected model/endpoint; discover IDs/access. Routing grants no recursion, threads, credits or silent switches. Without delegation, work inline. Briefs bound objective, inputs, exclusions, evidence, stop; owner keeps acceptance.
Handoffs/prompt edits: read [model prompting](../shared/model-prompting.md).

## Capacity

`/stay-within-limits`: host meter, else unknown; never infer from tokens/cost or lower quality.

## Promotion

Owner-selected efforts are not eval wins. Unrequested changes: `agent-evals/context-ablation/`; vary one context group, fix tasks/scoring, prefer cost only at equal quality; record winner in routing config.

Delegation [packet](references/builder-upstream.md).

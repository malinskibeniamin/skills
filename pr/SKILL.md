---
name: pr
description: "Use when writing a PR body or keeping an open session PR's scope, business value, and evidence current."
metadata:
  credits:
    skill: show-me
    author: Dex Horthy
    organisation: Humanlayer
    url: "https://github.com/humanlayer/skills/blob/main/plugins/show-me/skills/show-me/SKILL.md"
---

Read [the reader-attention contract](../shared/communication.md). The complete [Matt Pocock source](../vendor/mattpocock/upstream/skills/engineering/pr/SKILL.md) and [original credits](../vendor/mattpocock/upstream/skills/engineering/pr/CREDITS.md) are pinned with the full skill suite. This local adaptation retains the PR body, evidence and existing-session ownership rules below.

## Existing PR

At start/resume, after material scope, implementation, or evidence changes, and before handoff:

1. Find this session's open PR through host tools (or `gh pr view` where allowed). Verify repository/head/base and ownership. A failed lookup is not an absent PR. Never select an unrelated PR or implicitly create a replacement.
2. Compare the published body with the **full PR diff**, original objective and current verification, not the latest turn/commit; compare stack layers with their parents. Check the [deploy preview](#deploy-previews) for the current head and check visual captures, callouts, and legend for staleness per [visual annotations](../commit-push-pr/REFERENCE.md#visual-annotations).
3. Load [quantify-impact](../quantify-impact/SKILL.md) separately; reassess business value and product/codebase impact. Reuse valid evidence, rerun invalid comparisons, remove unsupported claims; unknown value is `not established`.
4. For authorized write/delivery work, refresh affected captures, callouts, and legend together; preserve the human opening (flag stale intent for author editing), refresh agent-drafted openings and replace stale agent bullets in place with concise beneficiary, value, decisive evidence and material risks. Refresh the [human-review handoff](../shared/review-contract.md#human-review-handoff), including review routing, recovery and detection gaps. Preserve human intent/required evidence; link detail, skip accurate descriptions, omit session logs.
5. Re-read edited hosted bodies against the published head. Read-only: report drift, no edit. Local/no-push: defer publication; unpublished work is not delivered.

## Deploy previews

On PR creation, updates and handoff, lead with a verified deep link to the changed
screen on the current PR head. Follow [preview entry points](SUMMARY-VIEWS.md#deploy-preview-entry-points).
Use `**Deploy preview (<app/provider>):**` and `[Start testing here: <scenario>](<verified-preview-URL>)`.
When an expected preview is pending, failed or unavailable, lead with its state and reason
instead. If the target cannot be verified, give a labeled fallback with steps or state
what blocked verification. Recheck after pushes, deployment completion and before handoff;
replace stale entries rather than appending duplicates. Omit the preview only when
there is neither an existing nor an expected preview.

## Body template

Use a concise, human-readable outcome title, following repository title conventions.
The title and change/why line belong to the human author: preserve supplied wording.
When drafting for them, label the title/line as agent-drafted pending human editing;
never claim human authorship or endorsement. Authorized draft publication can proceed.
On upkeep, preserve human text and flag changed intent rather than silently rewriting it.

Draft or ready, [show the evidence](../package-my-work/PACKAGING.md#per-pr-delivery) above the fold.
UI: use a standalone native attachment URL, the player below or `<video src="...">`.
Non-UI: replace the player and table with a diagram and result. If no behavior or
contract changed, a visible `Evidence: <example or observed result>` line suffices.
Omit unused slots; keep one packaging declaration in the receipt:

```markdown
**Deploy preview (<app/provider>):** <verified deep link, labeled fallback, or explicit state/reason; omit when inapplicable>

<one human-authored line about the change and why, or an explicitly labeled agent draft>

![](<hosted-recording-url>)

| Before | After |
| --- | --- |
| ![Previous state](<hosted-before-image>) | ![New state](<hosted-after-image>) |

[Try the prototype](<reviewer-accessible-url>) - <states/variants; access requirement>

<details>
<summary>Agent-generated description</summary>

- Lane / Review: <beneficiary, scope, closest-review paths and owner routing/gaps>

UI packaging: <same hosted recording URL, or explicit non-UI reason/owner waiver per package-my-work>

- Testing: <commands, observed results, real-entrypoint evidence and gaps>
- Risk / Rollback: <failure modes, blast radius, recovery, detection and gaps>

<verified model/harness attribution when required>

</details>
```

Put a short **visible warning** before the details for failed/blocked verification,
material risks, costly rollback or detection gaps; collapse routine receipts, not blockers.
Assess all five [human-review handoff](../shared/review-contract.md#human-review-handoff)
criteria inside the agent description without adding five boilerplate headings.
Keep required references, acceptance criteria and repository-specific fields.

Use comparable [real base/candidate captures](../commit-push-pr/REFERENCE.md#frontendcustomer-facing-detection--screenshot-table-phase-5).
Explain gaps; never invent a before state. Prototypes supplement proof. Index longer clips by edge case.

### Clickable review prototypes

When interaction, hard-to-reach states or alternatives benefit from hands-on review,
follow [prototype hosting and verification](SUMMARY-VIEWS.md#prototype-hosting-and-verification).

## Description and risk

Before writing/updating the body, read [supporting description](SUMMARY-VIEWS.md#supporting-description) for evidence, changed decisions and risk.
For consequential agent choices the request/plan did not settle, apply [decision deltas](../shared/decision-deltas.md), including on direct PR invocations.
Use the PR body as the operator digest; recap artifacts need an explicit request.
When `BRANCH.md` exists, reuse its `Goal`, `Decisions`, `Status`, `Known gaps`, and `Verify` in the PR body and keep `BRANCH.md` out of the merge diff unless `--track` was requested.
Eligible non-UI contracts need [backend diagrams](../excalidraw-diagram/PR-WORKFLOW.md); UI recordings remain mandatory per `package-my-work`.
Name the rollback path and classify the change as a one-way or two-way door.
Name affected users, callers, contracts, and credible failure modes, including shared consumers.

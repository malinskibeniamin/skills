<!-- Use a concise, human-readable PR title. Human-authored title/line preferred;
agent drafts must be labeled for human editing, never claimed as human-written. -->

<!-- When a deploy preview exists or is expected: lead with the verified Start testing
here link to the changed screen, a labeled fallback with steps, or the preview status.
See ../pr/SKILL.md#deploy-previews. -->

<!-- One line: what changes and why. Preserve the author's wording on updates. -->

<!-- Draft or ready: put the captioned UI recording here, outside details.
End with the same state in light and dark where supported. For non-UI contracts
use a short source-grounded diagram instead. If no behavior or contract changed,
show "Evidence: <concrete example or observed result>" here. Omit unused slots. -->

<!-- UI changes: replace cells with comparable hosted screenshots; otherwise remove.
If a before state cannot be captured, explain why instead of inventing one. -->
| Before | After |
| --- | --- |
| <!-- Before screenshot --> | <!-- After screenshot --> |

<!-- When useful: link a clickable prototype and relevant states/variants here.
Use real app components/tokens on an approved SSO-gated lightweight review website.
No localhost/placeholder links, public fallback, or full-app setup required for reviewers.
Omit when not applicable; report unavailable hosting without claiming a deployment. -->

<!-- Keep failed/blocked checks, material risks, costly rollback or detection gaps
visible here. Routine receipts belong below. Remove unused sections/comments. -->

<details>
<summary>Agent-generated description</summary>

- Review: <!-- Beneficiary, scope/focus and owner routing; omit if none. -->

UI packaging: <!-- Same hosted recording URL; or not applicable - non-UI reason; or waived - reason; approval: actual owner reference. -->

- Testing: <!-- Commands/results, failure/recovery evidence and gaps. -->
- Risk / Rollback: <!-- Consumers, failure modes, rollout/recovery, detection and gaps. -->

<!-- Required refs, acceptance criteria and verified model/harness attribution. -->

</details>

---
name: bloat-detector
description: "Find evidence-backed cuts that preserve a PR's product outcome, correctness and performance. Use before opening a PR in the authoring session, or when asked to audit a diff for bloat."
---

# Bloat Detector

Find the smallest **supported** change that delivers the intended outcome. Bloat is
avoidable cost, not a large diff or evidence of who wrote it.

1. **Fix the scope.** Read the original request and inspect the complete proposed PR
   against its actual merge base (stack parent for a layer). Include staged, unstaged
   and relevant untracked work intended for publication. Name the beneficiary, reachable
   outcome and contracts that must hold. Reuse current product, review and test evidence.
2. **Try taking something away.** For costly or unrelated hunks, name what breaks if
   they are removed. Trace consumers and compare the best credible smaller option:
   delete, defer, use an existing owner, or change the real call site directly.
   Look for speculative abstractions, duplicate state or fetches, new dependencies,
   redundant tests or docs, and unrelated churn. Compare ongoing ownership and runtime
   cost, not lines changed. Preserve required tests, compatibility, rollout, safety and
   generated changes that are necessary to deliver or verify the outcome.
3. **Test the trade-off.** Use the cheapest decisive check for the alternative: a trace
   to the relevant contract or a focused behavioral check. If performance justifies
   added complexity or is at risk from a cut, compare the same representative workload
   using [quantify-impact](../quantify-impact/SKILL.md) or show a decisive structural
   bound. Keep complexity that demonstrably earns its cost. Unmeasured claims are
   unverified, not proof of either value or bloat. Avoid optimization unrelated to the goal.

Report only material cuts: changed location, smaller alternative, cost removed and
evidence that the outcome and guardrails hold. If the evidence is incomplete, name
the gap instead of recommending removal. If nothing earns a finding, say
`no supported cut`, not `optimal`. Keep results inline; fold material trade-offs into
existing PR evidence rather than adding a report.

## PR author pass

The session opening a new PR, including a draft, runs this pass itself before
publication. For a stack, check each new PR against its parent. Apply supported
in-scope cuts under existing authoring authorization, rerun affected checks and
revisit the assessment if the proposed diff or base changes materially before
creation. This is advisory, not a merge gate. Do not delegate it, start a new
session, post a separate finding, or rerun it just for an update to an open PR.
A standalone audit reports findings without editing or publishing.

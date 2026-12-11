# Give each rule its own attention

Read for an initial rule audit, rule/preset/config change, custom-rule promotion or
package-update sweep. The unit of assessment is one rule ID with its actual options and
file scope, not an engine, preset or severity category. Review includes defaults and
inherited rules, not just rules explicitly named in local configuration.

## Inventory and assess

Enumerate effective rules after all presets/overrides. For every rule in the assessment
scope, inspect its current documentation/implementation and relevant project code:

- **Purpose and applicability:** the concrete invariant and why this code needs it.
  Check language/framework/compiler versions, parser/type information and file contexts.
  Separate demonstrated defects from opinionated conventions or speculative performance.
- **Exact behavior:** rule/version, options, severity, effective paths and exceptions.
  Read edge cases and diagnostics; similar names or a recommended label are not a contract.
- **Ownership and collisions:** the existing type/compiler/framework/lint/format owner.
  Compare actual guarantees using the hierarchy before retaining, replacing or deduplicating.
- **False positives and omissions:** a representative violation, valid alternative and
  legitimate near miss/exception. Identify aliases, dynamic behavior or unsupported syntax
  the rule does not cover; an empty result is not proof of correct analysis.
- **Fix semantics:** if a fix exists, inspect its evaluation order, side effects and output.
  Prove safe behavior and combined fix convergence; a fixable label alone is insufficient.
- **Decision:** enable, retain, configure, replace/deduplicate, exclude or defer, with a
  rule-specific reason and evidence. Missing evidence stays unresolved, not auto-approved.

Give every candidate a disposition. Recommended, nursery, all-rules and framework presets
are candidate sources, never evidence that every included rule suits the project.
Maximize the compatible rules that survive assessment; do not trade this review for a rule
count target, blanket severity promotion or blanket disable. Preserve established gates
while investigating uncertainty rather than silently switching them off.

## Prove the individual decision

For a new, newly enabled or materially changed rule/options/scope, run its bad, valid and
applicable exception cases through the real lint/type/test entrypoint. Observe the intended
rule diagnostic and failure, valid acceptance and effective config/plugin loading. For an
exclusion or duplicate replacement, show the conflicting owner, failed valid control,
unsupported requirement or genuinely irrelevant contract instead of inventing a failure.
Keep the [promotion](rule-promotion.md) and [collision](rule-hierarchy.md) proofs.

A shared fixture or invocation can cover several rules only if each rule's relevant case,
expected diagnostic and observed result remain identifiable. One rule firing does not prove
its neighbors ran; a green repository scan does not prove that any rule catches a bad case.
Reuse adequate existing rule tests rather than writing one test file or job per rule.

Record compact per-rule decisions in the existing config/rule tests/PR evidence, for example:

`rule ID + options/scope -> invariant -> owner/conflict -> bad/valid evidence -> decision`

Do not create a mandatory parallel ledger. A preset-level 'enabled strict mode' statement
cannot substitute for those individually traceable decisions.

## Revisit without starting over blindly

An initial audit considers every effective rule. After package/config updates, compare the
effective rule inventories and individually assess new, changed, newly applicable and
previously disabled candidates. Recheck inherited defaults and existing exceptions; preserve
proven coverage. Reuse an unchanged rule's current assessment only when its implementation,
options, scope, relevant dependencies and project contract remain valid. Name the reused
proof; shared provenance alone does not establish validity. Changed assumptions invalidate
only the affected evidence, not every unrelated rule's review.

Batch installations and test runs are fine; batching decisions is not. Automation should
surface each rule's evidence and unresolved questions, not silently approve a whole preset.

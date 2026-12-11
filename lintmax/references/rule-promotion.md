# Promote feedback into checks

Use for every validated review correction, especially a recurring class. The default
outcome is implemented prevention within task scope, not a list of future suggestions.
Reuse the [correction tree](../../shared/POTETO-NATIVE.md#correction-tree).

## Choose the owner

Apply the [rule hierarchy](rule-hierarchy.md) before enabling or replacing a check;
verify combined diagnostics and fix convergence, not just isolated rule success.
Give [each candidate rule its own assessment](per-rule-review.md), including upstream
replacements; a shared preset or similar rule name does not establish equivalent coverage.

1. Extract the invariant, evidenced scope, original bad example, valid alternative,
   exceptions and source comment locator. Validate against authoritative contracts;
   a bot comment or repeated preference is not automatically correct.
2. Check whether an API/type/schema can remove the invalid choice without unrelated
   redesign. Otherwise search installed and current upstream rules and configurable
   restrictions. Repair an already-effective check or its integration instead of
   adding a second implementation. If a released upgrade closes the gap, prefer it.
3. For an uncovered mechanical invariant, add a custom rule in the existing lint
   extension point. Prefer AST/symbol-aware analysis when meaning depends on imports,
   aliases, scope, types or control flow. Text matching is suitable only when the
   contract is truly textual. Runtime invariants belong in behavioral tests; contextual
   intent belongs in a [decision model](decision-models.md).
4. Keep a stable rule ID, narrow applicability and actionable diagnostic: name the
   violated invariant, explain the consequence and show the supported alternative.
   Derive options from real project contracts, not speculative configurability.

## Prove real enforcement

- Run the original bad case through the actual lint/type/test command and observe the
  expected diagnostic/nonzero exit. Add representative renamed/aliased/nested variants
  only where the rule claims to handle them. A plugin unit test alone misses loading,
  parser support, file inclusion, config ordering and script wiring.
- Run a valid control and the closest legitimate exception through the same command.
  They must pass for the right reason, not because the rule/plugin never ran. Keep
  reusable fixtures in the established rule-test suite. Do not test documentation wording
  instead of a real check, or claim coverage of unexercised syntax/languages.
- For autofixes, compare expected behavior/output and run the rule again to prove a
  stable result. Limit fixes to safe semantics; preserve evaluation order, side effects,
  receiver binding and comments. Offer a diagnostic rather than a speculative rewrite.
- Run the real project scripts on the repaired candidate; verify the rule remains
  enabled after all presets and overrides. Audit exclusions and warning thresholds.
  Prove a deliberately reintroduced violation still fails before calling it enforced.
- Wire it into the existing local/CI entrypoint when authorized. If policy, missing tool
  support, inaccessible source or a reserved workflow change blocks enforcement, state
  the exact gap. Avoid an unapproved migration or blanket suppression as a workaround.

## Concrete example

A validated comment says application modules must read environment values through the
project's typed env module, while build/test configs may use `process.env`.

Prefer an existing restricted-access rule with scoped overrides. If it cannot express
the policy, a custom rule should reject an app's `process.env.API_URL`, accept the
approved env import, and accept the documented build-config exception. Test computed
access/aliases only if supported; otherwise name that blind spot. Do not ban every
identifier named `env`, rewrite build tooling or add fake reads to silence diagnostics.

## Close the loop

In the existing review reply/PR, retain:

`feedback locator -> invariant/scope -> owner/rule ID -> bad fails + valid passes -> gaps`

Disposition every actionable comment, including duplicate/rejected/blocked findings.
Do not resolve a thread solely because a rule was added: repair the current violation,
replay the original counterexample and follow the feedback owner's reply/resolution rules.
Replace only redundant prose/review checklist items actually covered by the new check;
retain rationale, semantic review and mandatory approvals. A duplicate report means fix
coverage or repair behavior, not pay for another adversarial rediscovery round.

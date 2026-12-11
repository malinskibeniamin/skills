# Rule hierarchy and collision control

Read before adding/enabling/upgrading checks, changing presets or running a package-update
sweep. Optimize distinct verified invariant coverage, not the number of enabled rule IDs.
Apply [individual rule review](per-rule-review.md); an engine, preset or category never
receives a blanket verdict in place of its constituent rules.

## Authority before engine

1. Honor explicit task/project contracts, approved exceptions and safety requirements.
   A new preset, model opinion or newer package cannot silently rewrite them. Surface a
   genuine contradiction for its owner instead of letting engines alternate decisions.
2. Prefer the strongest applicable proof: design/type/schema constraints, then semantic
   framework checks, then general AST checks, then lexical/style conventions. Keep runtime
   tests and judgment rubrics for what static analysis cannot prove. This ranks evidence,
   not permission to discard a narrower rule that covers a different invariant.
3. Preserve an explicit project owner. Where none exists, choose the most precise supported
   checker that covers the required cases with actionable diagnostics. Prefer an existing
   maintained upstream rule over a custom duplicate when coverage is equivalent.

## Default ownership, not a universal engine ranking

| Invariant | Default owner and fallback |
| --- | --- |
| Whole-program types | Project compiler: established `tsc` or proven-compatible tsrs; a lint backend is not a replacement |
| Formatting/import organization | One configured formatter/organizer per file; other engines stay check-only for distinct invariants |
| React/compiler-specific behavior | Existing framework owner, commonly React Doctor; another engine fills proven gaps only |
| General JS/TS syntax, safety and accessibility | Existing primary linter, commonly Biome or Oxlint; choose by actual rule coverage, not brand |
| Shared policy presets | Ultracite configures its selected engine; it is not a second diagnostic owner |
| Specialized low-evidence patterns | Anti-slop/custom plugin only where native/primary rules leave a verified gap |
| Known dependency bugs | Landmines supplies version-bound hypotheses; a reachable regression gets a real check |
| Irreducible intent/trade-offs | Evidence-based decision model; it cannot vote away a valid deterministic failure |

For each overlap, identify the invariant, file scope, winning engine/rule and reason at the
existing config/nearby policy owner. Reuse that mapping on later updates; do not add a
mandatory parallel registry. Different file scopes or genuinely different guarantees may
justify multiple checks; identical diagnostics with identical coverage do not.

## Configuration precedence

Treat vendor/core presets as defaults, framework presets as specialization, project policy
as the intended final authority, and narrow approved path overrides as scoped exceptions.
That is the intended precedence, not a claim that every engine merges files in that order.
Inspect the installed engine's actual extends/merge order, nested configs, domains/plugins,
CLI flags and overrides; validate effective values on representative files. Project options
must take effect after inherited defaults. New defaults never silently restore a duplicate
or override a safety rule. A lower-priority rule must not 'fix' code into violating its owner.

## Resolve and prove collisions

1. Group reports by violated invariant, including competing fixes and options. Trace
   effective configs before blaming source. Do not repeatedly rewrite code between tools.
2. Compare the candidate owners against the original bad case, valid alternative and
   legitimate exception. Keep the rule with adequate scope/semantics; combine disjoint
   coverage only when options/scopes agree. A check that passes by never loading is invalid.
3. Configure only the redundant/conflicting rule or fixer off in the losing scope, with
   the winning owner and proof recorded. This is deduplication, not a suppression escape.
   Retain every required invariant; if no safe winner exists, leave the conflict visible
   and request the missing policy decision rather than weakening both gates.
4. Run all real check scripts on the same candidate/fixtures. Require bad cases to fail
   for the intended owner and valid/exception cases to pass the combined checks. Confirm
   equivalent duplicate diagnostics disappeared, not just that one command became green.
5. Run the normal combined fix pipeline, then each relevant checker/fixer again. Require
   the second complete fix cycle to make no changes and the resulting code to pass all
   applicable checks. Reject A->B->A rewrites, flip-flopping diagnostics and order-dependent
   acceptance. Diagnose overlaps instead of retrying an adversarial review loop.

When an update adds upstream coverage, re-run these proofs before retiring a custom rule;
keep its regression fixtures against the replacement owner. Keep overrides narrow and
revisit them on every update. Semantic adjudication handles uncertain policy, not routine
formatter/linter disagreements. A rule count increase is never proof of stricter coverage.

# Toolchain hardening

Read when installing/upgrading tools or changing enforcement. Resolve exact versions,
release notes, schemas, rule inventories and CLI flags from current primary sources and
installed binaries; do not copy an old version number or assume every tool has lints.
Use the repository's package manager and [upgrade owner](../../upgrade-dependency/SKILL.md).

## Upgrade and configure

- Inventory workspace engines, peer/plugin compatibility and every effective override.
  Prefer latest stable; if newest is incompatible, explain the constraint and upgrade
  to the newest compatible version. Never silently downgrade a stricter existing setup.
- For upstream tools distributed only as prereleases, identify the official channel and
  compatibility target explicitly. Honor project prerelease policy; seek a decision if
  adoption crosses it. Do not describe a prerelease as stable or guess SemVer ordering.
- Resolve once, pin exact reviewed versions/revisions, update coupled plugins together,
  and generate the lockfile with the native manager. Keep install-script/integrity and
  supply-chain checks. A requested age-only override follows [release-age policy](../../shared/dependency-release-age.md).
- Use official migrations without replacing local policy. Inspect config diffs, exercise
  bad and valid controls, run a frozen/clean install and native checks. For each newly
  available rule, choose an existing owner, enable it, or explain concrete non-applicability.
  Evaluate unstable rules against fixtures before promotion; an upstream label alone is
  neither a defect nor a reason to exclude a useful check.
- Preserve the formatter/engine split. Reconcile conflicting rules with the actual project
  contract, not whichever preset is newest. Put version decisions and gaps in existing PR
  evidence; no scheduled updater, new service or global configuration is implied.

## Package-update rule sweep

Every direct or transitive dependency update, including a lockfile-only refresh or an
application/framework update, triggers a sweep against the final resolved package set.
Batch updates may share one sweep when it covers every changed package and version;
changed inputs invalidate prior conclusions. Read-only upgrade plans propose the sweep.

1. Compare old/new package versions, peer support, rule inventories, presets and effective
   configs. Inspect newly available, newly applicable, previously disabled and nursery
   rules across the installed relevant tools; ordinary package updates can unlock rules
   without changing a linter. Refresh approved dependency-bug context when relevant.
2. Apply the [hierarchy](rule-hierarchy.md), then [assess each rule](per-rule-review.md)
   separately, including changes inherited from presets. Attempt every compatible
   applicable rule as an error; recommended/all-rules membership is not an approval.
   Reassess old incompatibilities and custom-rule workarounds; retain all proven coverage.
3. For each rejected/deferred candidate, show the conflicting owner, unsupported version,
   failed valid control, irrelevant contract or unresolved evidence. A stale exclusion,
   generic 'too noisy', or an unchanged preset is not a sufficient reason to skip it.
4. Test bad/valid/exception cases and combined check/fix convergence before promotion.
   Replace local/custom rules only after the selected upstream rule proves equivalent
   required coverage. Never enable duplicate rules merely to inflate the rule count.
5. Record enabled/replaced rules, remaining exclusions and convergence proof in the
   existing upgrade PR. If no candidates became applicable, say what was inspected.
   A successful install or clean lint alone does not establish that the sweep happened.

The trigger authorizes in-scope configuration work, not unrelated package upgrades,
formatter migrations, paid model calls, or persistent/global setup. Existing approval
boundaries still apply; missing capability remains a visible coverage gap.

## React Doctor

Upgrade the project-local `react-doctor`; inspect its effective rule list and explanations.
Enable applicable optional rules explicitly and set their severities to error. Audit
categories, tag exclusions, ignored rules/files, inline disables and CI surface filters;
include tests/stories where they contain covered invariants. Fail on warning diagnostics,
not a rounded score. Whole-project graph rules need whole-project evidence; a partial scan
cannot establish reachability. Keep external sharing/score/supply-chain requests within
approved data boundaries. Verify supported controls against the current
[configuration docs](https://www.react.doctor/docs/configuration/config-files) and
[rule catalogue](https://www.react.doctor/docs/rules), not a blanket category switch.

## Oxlint

Upgrade `oxlint` and compatible JS/type-aware plugins as a unit. Enable applicable native
plugins and strict rules, including type-aware checks when supported by this project's
compiler. Use the effective-config/rule inventory available in the installed version;
category defaults alone are not exhaustive. Configure warning failure in the real script.
Use supported JS plugins for custom AST rules; verify plugin load and diagnostics in the
native runner. Consult [configuration](https://oxc.rs/docs/guide/usage/linter/config) and
[type-aware linting](https://oxc.rs/docs/guide/usage/linter/type-aware) for current support.
Keep a separate whole-project compiler check; linted files are not the whole program.

## Ultracite

Upgrade `ultracite` with its selected engine and peer-compatible presets. It is a
configuration/runner layer, not an extra independent linter. Preserve the current provider;
merge core and applicable framework/type-aware presets, then inspect inherited overrides
and add justified stricter options. Its initializer can remove configs/dependencies, so
review migration effects before running it. Keep Biome's formatter when Biome owns those
files; adding Oxlint gap coverage does not authorize a formatter migration. See the
[provider model](https://www.ultracite.ai/docs/faq),
[Biome](https://www.ultracite.ai/providers/biome) and
[Oxlint](https://www.ultracite.ai/providers/oxlint) integrations.

## Biome

Upgrade `@biomejs/biome` and migrate its schema/config with the installed migration tool.
Audit recommended, nonrecommended, nursery, stack/domain and plugin rules from the
[current catalogue](https://biomejs.dev/linter/rules/); enable each applicable compatible
rule as an error. Validate any all-rules preset against that version's schema and resolve
contradictory options rather than guessing a universal `all` setting. Enable supported
project analysis where required. Use warning-failing, non-mutating CI checks; safe fixes
are local, unsafe fixes need behavioral evidence. See [lint configuration](https://biomejs.dev/guides/linter/).

## Landmines

Use [devanshranjan10/landmines](https://github.com/devanshranjan10/landmines). Check its
latest release and exact dependency-version matching; refresh approved repository-local
bug context after dependency changes. Read findings as upstream bug hypotheses and verify
reachability/version applicability before deriving a regression or lint. It supplies
context/hooks/MCP, not a universal lint ruleset; fail-open hook behavior is not a gate.
Use existing approved installation surfaces; persistent plugin/hook/MCP setup or upgrades
retain host approval. Check scan network/data behavior before sending private manifests.
If unavailable or unapproved, disclose missing coverage and continue other checks.

## tsrs

Use [oxc-project/tsrs](https://github.com/oxc-project/tsrs), a compiler/checker, not a lint
plugin. Resolve the newest compatible official release/channel and TypeScript target;
inspect conformance gaps before replacing the established checker. Verify the full
project graph with `--noEmit` or the project's equivalent; retain the existing compiler
when compatibility is unproven. Enable supported `strict`, `exactOptionalPropertyTypes`,
`noUncheckedIndexedAccess`, `noImplicitOverride`, `noImplicitReturns`, unused checks,
fallthrough and index-signature access checks where consistent with the project contract.
Keep `noCheck` false; test `skipLibCheck: false` rather than masking dependency errors.
Performance presets are not strictness. Oxlint's tsrs backend, where supported, still
checks only linted files; it does not replace a whole-program check.

## Anti-slop

Use [dmmulroy/anti-slop](https://github.com/dmmulroy/anti-slop) and the existing
[evidence guide](../../shared/anti-slop.md). Verify its current distribution: do not install
an unofficial similarly named package. For vendored source, pin provenance, preserve MIT
notices/local customizations, and stage updates for a three-way merge. Match required
Oxlint/plugin versions exactly. Upstream recommends Cloudflare's config for overlapping
coverage; compare existing rules first, not an unrequested wholesale migration. Enable
all applicable generic rules, Effect-only rules only for Effect, and prove legitimate
validation/assertion/test-seam controls still pass. Opinionated AST checks are not proof
of intent, type safety or measured performance.

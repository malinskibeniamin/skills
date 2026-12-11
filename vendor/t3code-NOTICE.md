# T3 Code and Effect skill snapshot

All 18 skills and every file inside their skill directories are copied unchanged
from [pingdotgg/t3code at cfd39ab](https://github.com/pingdotgg/t3code/tree/cfd39ab7a62cbb4fac6a7daa531af73b0b6a5030).
The [lock](t3code-skills.lock.json) records full revision, file digests, executable
modes and the complete skill inventory. This is a skill snapshot, not a runnable
T3 or Effect checkout. The local [compatibility contract](../shared/T3CODE-SKILLS.md)
adapts it without editing upstream bytes.

## Sources and licenses

- Five T3 skills: four under `.agents/skills` and the host-facing
  `skills/t3-workflows`. Retain the
  [T3 MIT license](t3code/LICENSE), copyright 2026 T3 Tools Inc.
- Thirteen reference skills: `.repos/effect/.agents/skills` in the same T3
  revision. T3's [reference configuration](https://github.com/pingdotgg/t3code/blob/cfd39ab7a62cbb4fac6a7daa531af73b0b6a5030/scripts/lib/reference-repos.ts)
  identifies [Effect-TS/effect](https://github.com/Effect-TS/effect) as their origin.
  Retain the [Effect MIT license](t3code/.repos/effect/LICENSE), copyright
  2023 Effectful Technologies Inc. The T3 commit pins these exact copied bytes;
  it is not a claim about Effect's current main branch.
- Launch-video fonts retain their separate SIL OFL 1.1 terms:
  [Inter](t3code-inter-OFL.txt) and
  [JetBrains Mono](stack-diagram/skills/stack-diagram/assets/fonts/OFL-JetBrainsMono.txt).
- The snapshot also carries the contribution skill's directly linked T3 policy/support
  documents. Markdown originals retain a `.upstream` suffix; the readable copies
  rebase relative links to that same commit rather than importing the full app.
  They are historical reference, not authority for a live moderation run.
  Resolve current trusted policy as required by the compatibility contract.

T3-specific helper scripts and agent metadata are source evidence. Vendoring them
does not install a Browser panel, Device panel, server, mobile client or automation.

## Usefulness ranking

Marginal usefulness for this harness, judged by portability, missing coverage and
overlap with existing owners; not measured effectiveness or invocation frequency.
Rank guides selection, not availability. Launch video and durable workflows
are separate explicit-only capabilities.

| Rank | Skill | Why |
|---:|---|---|
| 1 | `ci-maintenance` | Dedicated Actions trust-boundary auditing. |
| 2 | `vendored-assets` | Provenance and reproducible imports fit this harness. |
| 3 | `test-development` | Adds compiler-contract testing to existing TDD. |
| 4 | `bundle-analysis` | Separates composition questions from size measurements. |
| 5 | `changesets` | Useful release-note discipline where Changesets exists. |
| 6 | `package-development` | Export, registration and dry-pack checks for libraries. |
| 7 | `performance-analysis` | Compiler-cost testing; runtime work overlaps current owners. |
| 8 | `dependency-maintenance` | Coordinated compatibility beyond a single upgrade. |
| 9 | `jsdocs` | Checked public-API examples, not another prose workflow. |
| 10 | `contribution-triage` | Reusable policy safeguards; moderation policy is repository-specific. |
| 11 | `test-t3-app` | Concrete verifier example requiring T3 Browser tools. |
| 12 | `test-t3-mobile` | Native isolation/pairing example requiring T3 Device tools. |
| 13 | `effect-development` | Useful pointer; overlaps installed-version Effect guidance. |
| 14 | `migration-guidance` | Effect's own generator, not application upgrades. |
| 15 | `ai-docs` | Effect's own generated-documentation pipeline. |
| 16 | `pull-requests` | Finalization checklist; existing delivery and draft rules retain ownership. |

## Refresh

Use a separate T3 Git checkout containing the reviewed full commit. The importer
reads committed objects, not dirty working-tree files. It supports the current
`.repos/effect` root and legacy `.repos/effect-smol` snapshots, requiring the matching
Effect license and exactly one complete reference skill root. It copies both complete
skill roots, licenses and directly linked policy documents; unknown skills require an
explicit host metadata/compatibility review before import.

```sh
python3 scripts/vendor-t3code-skills.py \
  --source /path/to/t3code \
  --revision cfd39ab7a62cbb4fac6a7daa531af73b0b6a5030
bash scripts/generate-skill-catalog.sh
python3 scripts/vendor-t3code-skills.py --check
bash evals/run.sh t3code-vendored-skills
bash evals/run.sh packaging-integrity
bun run lint:fix
bun run type:check
```

The importer owns `vendor/t3code`, its lock, `t3code-skills` adapters and their
Claude registrations. Catalog generation owns Codex proxies and router discovery.
The compatibility contract stays hand-maintained. Refresh refuses modified or
unmanaged output rather than overwriting local work. Do not refresh from inside
the managed snapshot. A clean repeated import must produce identical files.

## Upstream monitoring

The [T3 harness watcher](../shared/T3CODE-HARNESS-WATCH.md) detects broader harness changes
and proposes draft reviews. Its baseline is not an import pin; adoption still uses the
trusted importer above. Automatic publication needs explicit authentication setup.

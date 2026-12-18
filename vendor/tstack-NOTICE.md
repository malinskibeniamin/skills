# tstack skill snapshot

All ten skills, every skill-local helper and agent metadata, README and MIT
license are copied unchanged from [t3dotgg/tstack at b4260d88](https://github.com/t3dotgg/tstack/tree/b4260d887cf22bd26617cdf86847138577d46414).
The [lock](tstack.lock.json) records the full revision, source paths, SHA-256
digests, executable modes and host registration for each skill.
Retain the [MIT license](tstack/LICENSE), copyright 2026 Theo Browne.

The [compatibility contract](../shared/TSTACK.md) owns local adaptations.
Nine adapters extend discovery in Claude and Codex; `full-send` composes
the existing `full-send` owner. This snapshot supersedes the earlier absence of
canonical tstack sources, not the host's permissions or delivery endpoints.
It does not install reviewers, watchers, credentials or a T3 runtime.

The shared [prompt hook](../.claude/hooks/intent-detect.sh) selects one installed
entry point for recognized requests. Workflow owners load later phases directly;
they do not depend on a hook firing. Catch-up uses the host's read-only procedure,
not the upstream actions. [Routing tests](../evals/test-tstack-routing.py) exercise
the packaged hooks and check owner links against every locked skill.

## Refresh

Use a separate upstream Git checkout containing the reviewed full commit. The
importer reads committed objects, never dirty working-tree bytes. Review new
instructions, dependencies and license changes before selecting another pin.
Unknown or missing skills fail before writes; modified managed output blocks
refresh rather than erasing local work.

```sh
python3 scripts/vendor-tstack.py \
  --source /path/to/tstack \
  --revision b4260d887cf22bd26617cdf86847138577d46414
bash scripts/generate-skill-catalog.sh
bash scripts/generate-hook-configs.sh
python3 scripts/vendor-tstack.py --check
python3 scripts/vendor-tstack.py --check --source /path/to/tstack
bash evals/run.sh tstack-vendored-skills
bash evals/run.sh packaging-integrity
bun run lint:fix
bun run type:check
```

A repeated import at the same pin must be byte- and mode-identical. The importer
preserves existing registration order and manifest formatting. Verify the locked
revision directly against committed source with `--check --source`; it ignores
source HEAD and dirty files, makes no writes and does not fetch. Without `--source`,
checks establish local lock consistency only. Hydrate incomplete upstream clones
before import or verification; missing objects fail rather than fetching on demand.
Resolve a trusted upstream checkout before making an upstream-integrity claim.
The importer owns `vendor/tstack`, its lock, nine `tstack-skills` adapters and their Claude
registrations. Catalog generation owns Codex proxies/metadata and router discovery;
hook-config generation owns derived manifest counts. Keep host composition and
this notice outside the immutable snapshot.

The `pr-wait` helper is an opt-in POSIX event watcher, not a merge/readiness gate;
its limitations and native T3 watcher preference live in compatibility. Import
integrity and deterministic prompt checks do not prove model adherence or review
quality. No performance or reviewer-accuracy improvement is claimed.

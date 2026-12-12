# Setup Quality Gate
## What This Sets Up

- `quality:gate` script -- lint + type check + related tests
- GitHub Actions workflow w/ formatting integrity (`git diff --exit-code`)
- Stop hook: the project's `type:check` (`tsc` or tsrs) + related tests before finish
- Bundle guard hook: warn on heavy deps (moment, lodash, jquery, core-js, classnames)
- Test perf audit hook: surface duration regressions >30%
- CI status check + `@claude review` trigger
- Optional: `/codex:review` cross-model review

## Steps

### 1. Package.json scripts
```json
{
  "scripts": {
    "lint": "biome check .",
    "lint:fix": "biome check --write .",
    "type:check": "tsc",
    "test": "vitest --run",
    "test:related": "vitest related --run --passWithNoTests",
    "quality:gate": "biome check . && tsc && vitest run --changed HEAD --passWithNoTests"
  }
}
```

### 2. Asset type declarations
Create `src/types/assets.d.ts` from [REFERENCE.md](REFERENCE.md) -- `tsc` needs declarations for .svg/.css/.png imports.

### 3. GitHub Actions
Write `.github/workflows/quality-gate.yml` from [REFERENCE.md](REFERENCE.md). Run on PR + push to main.

### 4. Hook scripts
For a standalone install, copy the scripts **and** their helpers as regular
files. From the plugin root, set `project` to the consumer root:

```sh
hooks="${project:?set project to the consumer root}/.claude/hooks"
kit=frontend-starter-kit/references/quality-gate/scripts
mkdir -p "$hooks"
cp "$kit/typecheck-stop.sh" "$kit/test-perf-stop.sh" "$hooks/"
cp .claude/hooks/source-hook-lib.sh .claude/hooks/_hook-lib.sh "$hooks/"
chmod +x "$hooks/typecheck-stop.sh" "$hooks/test-perf-stop.sh"
```

Register `typecheck-stop.sh` and `test-perf-stop.sh` for Stop. Skip duplicate
registration if the plugin dispatcher already runs them. A failing check blocks
directly; a separate findings aggregator is not required.

### 5. Verify
- [ ] `bun run quality:gate` work
- [ ] `.github/workflows/quality-gate.yml` exist
- [ ] `src/types/assets.d.ts` exist
- [ ] All hook scripts executable + configured

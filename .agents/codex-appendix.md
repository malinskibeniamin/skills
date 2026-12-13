## Codex-specific

- Commits: `type(scope): description`, lowercase, 5-72 chars. Types:
  feat|fix|refactor|style|test|docs|chore|perf|ci|build|revert.
- Per-call edits: `codex-edit-dispatch.sh`. Only build/test configs may use `process.env`.

### Code exploration

Confirm the TraceDecay project/branch in linked worktrees. Its savings are local estimates,
not usage, quota or billing evidence. Use the bounded fallback in `shared/repo-navigation.md`.

### Native delegation

In native Codex, do not spawn agents or run recursive `codex exec` unless the user
explicitly requests subagents, delegation, parallel agent work or invokes `/swarm`.
Skill activation alone is not consent. `/plow-ahead` grants no delegation.
Otherwise run planning/review axes inline; never call them independent or cross-family.
Parallel tools are fine. No descendants without separate authorization.
Use `agents/references/findings-schema.md`; enforcement is best effort.
Preserve the selected model and reasoning effort. Do not rewrite config or enable experimental multi-agent flags.

### Delivery and usage

Pause for plan approval only on requested planning/grilling or a reserved decision.
Owned PRs include automatic CI/feedback/base maintenance; preserve hosted merge policy.
Use host-authorized wakes rather than polling. Report unavailable monitoring and providers.
Standing consent covers only the specified review.

Only a host meter or user report establishes subscription usage.
Never infer quota from session tokens or `ccusage`, guess resets or invent a 50% gate. If unknown, report
`Codex usage unavailable to the harness`; checkpoint after one explicitly requested agent wave.

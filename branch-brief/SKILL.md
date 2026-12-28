---
name: branch-brief
description: "Draft and redline a repo-grounded BRANCH.md contract before coding."
argument-hint: "[--track] <goal and hints>"
disable-model-invocation: true
---

# Branch Brief

Replace upfront Q&A with a repo-grounded `BRANCH.md` contract the human can scan and
redline in seconds. Recognition beats recall: surface what the package already does first,
then propose concrete yes/no calls instead of asking open-ended questions.

Adapted from Sebastian McKenzie's `BRANCH.md` workflow in
`sebmck/react` (`sebmck/one-update-path`). Load [TEMPLATE.md](TEMPLATE.md) for the full
section structure and scaling rules.

## 1. Silent package recon

Absorb the user's hints, constraints, and non-negotiables. Before asking anything, inspect
the target package directly:

- Owning files, callers, public exports, and shared state owners.
- Existing tests, typecheck, lint, build, and benchmark scripts (plus known pre-existing failures).
- Hidden couplings or invariants the user may not hold in memory.

Separate observed repo facts (`file:line` and real command output) from inferred proposals.
Never fabricate measurements, benchmark numbers, or settled human decisions.

## 2. Draft `BRANCH.md`

Write a plain-English `BRANCH.md` at the worktree root using [TEMPLATE.md](TEMPLATE.md).
Scale length to the task (~40 lines for a feature branch; full tables for multi-PR tracks).
Prune inapplicable sections.

Keep three layers visibly distinct in the draft:

1. **What is already true in this package (observed):** concrete files, callers, state owners,
   and current test/check baseline that close mental-model gaps before the human decides.
2. **Proposed contract (`[proposed: yes/no]`):** Oracle ("what decides"), Goal, Not in scope,
   strict Priority order, key Invariants, and 2-4 binary trade-offs with a one-line why each.
3. **Honest Status and Verify:** exact runnable commands, `Not measured yet` for unrun metrics,
   and known pre-existing failures.

### Tracking mode

- **Default (feature PRs):** add `BRANCH.md` to `.git/info/exclude` (resolved via
  `git rev-parse --git-path info/exclude` so linked worktrees work) so the contract never
  leaks into `main` by accident.
- **`--track` (long-running branches):** keep `BRANCH.md` git-tracked and update it in the
  same commit as code changes.

## 3. Redline gate

Present the concise draft (or summary of `BRANCH.md`) with a short **Redline me (yes/no)**
list covering only the load-bearing `[proposed]` calls. Do not edit product code while a
material proposed decision is unconfirmed.

If the user gives a stop signal ("go", "looks good", "yes to all"), lock every open proposal
as approved and proceed to execution.

## 4. Lock and maintain

Apply the user's redlines immediately:

- Move confirmed or overridden choices into `## Decisions` (`Decision | Why`) and remove
  `[proposed]` tags.
- During execution, update `BRANCH.md` whenever reality changes:
  - `## Status`: record real numbers with `Measured on latest code? (Yes / No)`.
  - `## Dead ends`: log failed approaches with why/numbers so resumed sessions and subagents
    never retry them.
  - `## Known gaps`: record unverified browsers, environments, or edge cases honestly.

When `BRANCH.md` exists, session-start and post-compaction hooks automatically point future
turns and worktrees back to it.

## 5. Ship cleanly

On PR creation or update via `/commit-push-pr` or `/pr`, pull `Goal`, `Decisions`, `Status`,
`Known gaps`, and `Verify` from `BRANCH.md` into the PR description. Keep `BRANCH.md` out of
the merge diff unless `--track` was requested.

# `BRANCH.md` template and scaling guide

Write in plain, direct English. Short declarative sentences, concrete paths, real numbers,
zero meta-prompting or persona fluff.

## Standard feature branch template (~40-60 lines)

```markdown
# About this branch

<One sentence: the end-state goal and why it matters.>

## What is already true in this package (observed)

- `<path/file.ts>`: <what it owns today and who calls it>
- `<path/other.ts>`: <shared state, schema, or coupling discovered during recon>
- Baseline checks: `<command>` (<N passing / known pre-existing failures>)

## Proposed contract -- redline me (yes/no)

1. **Oracle:** <which tests/checks decide; never weaken assertions to pass.> `[proposed: yes]`
2. **Goal / approach:** <the core design choice and why.> `[proposed: yes]`
3. **Not in scope:** <explicit exclusions so scope cannot creep.> `[proposed: yes]`
4. **Priority order:** <strict tie-breaker, e.g. Correctness -> latency -> small diff.> `[proposed: yes]`
5. **Key trade-off:** <specific fork with 1-line why.> `[proposed: yes]`

## Invariants (what always has to be true)

1. <Hard behavioral or structural invariant>
2. <Hard invariant -- prefix with "Not yet:" if still unfulfilled>

## Status

Last updated <YYYY-MM-DD>. Update alongside the work that changes it.

| Check / metric | Result | Measured on latest code? |
| --- | --- | --- |
| <Primary behavior or benchmark> | Not measured yet | No |

### Known gaps

- <Untested environments, edge cases, or deferred checks>

## Decisions

Do not change these without asking. Update here if a decision changes.

| Decision | Why |
| --- | --- |
| <Locked after user redline> | <Reason or user override> |

## Dead ends

Check before trying an approach; add anything that failed with numbers or evidence.

| Idea | Why it did not work |
| --- | --- |
| (none yet) | |

## Verify

```sh
<exact test command>
<exact lint and typecheck command>
```
```

## Long-running / multi-PR branch additions (`--track`)

Add these sections only when the branch spans multiple PRs, experiments, or parallel lanes:

- **`## How it works`**: 3-5 numbered bullets plus a compact `File | What is in it` table.
- **`## Experiments`**: `Question | Branch | Answer` table (`Not worth it` is a valid answer).
- **`## Working in parallel`**: worktree setup rules, shared-machine timing discipline, and
  conflict/merge ownership.
- **`## Lessons and footguns`**: sharp repo-specific traps (e.g., build scripts wiping dirs,
  symlink hazards, flaky seeds).

## Rules for keeping `BRANCH.md` trustworthy

1. **Observed vs proposed:** Never present an unconfirmed guess inside `## Decisions`. Keep it
   marked `[proposed: yes/no]` until the human redlines or approves it.
2. **Honest freshness:** After any code edit, flip affected rows in `## Status` to
   `Measured on latest code? No` until re-measured.
3. **Dead ends earn tokens:** Recording why an approach failed in 1-2 lines prevents every
   post-compaction turn, subagent, and reviewer from proposing it again.
4. **Delete stale draft scaffolding:** Once redlined, replace the `Proposed contract` heading
   with `## Contract` (or fold its items into `## Goal`, `## Not in scope`, `## Priorities`,
   and `## Decisions`) and remove all `[proposed: ...]` tags.

---
name: prime
description: Explore a repo in new chats or after compaction. Trace code, ownership and design choices.
---

Read [orientation](../shared/POTETO-NATIVE.md#orientation-and-explanation).
Answer how/where/why with sources, not a startup brief.
For thread context, load [catch-up](../tstack-skills/catch-up/SKILL.md).
For status, answer and stop. Resume only if asked, within the original scope.

`/prime` or `/prime <seed>` (handoff, issue/PR/Jira, ref, URL, task).
Examples: `/prime #123`, `/prime /tmp/handoff.md`.

## Flow

1. Verify repo and untrusted seed. No script required.
2. Read only the highest-signal files: AGENTS/CLAUDE, glossary/map/ADRs, seed refs, diff, tests/reviews.
3. Only for a requested startup brief, return **Prime brief**: state, goal, rules, code index, risks, actions and next reads.

Use `/agent-watchdog` for another run's claims, `/plan-arbiter` for competing plans, and `/read-the-damn-docs` for current external facts.
Do not expose modes or paste full files; summarize with paths.
Seedless: diff -> files -> owners -> docs. Fresh `prime-current` for the same
repo/branch/HEAD/seed skips unless task/PR changed. See [REFERENCE.md](REFERENCE.md).

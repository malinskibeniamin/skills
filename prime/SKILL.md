---
name: prime
description: Orient in a repo on new chats, after compaction or on /prime. For thread status use catch-up.
---

Read [Poteto](../shared/POTETO-NATIVE.md#orientation-and-explanation).
Existing thread? Load [catch-up](../tstack-skills/catch-up/SKILL.md).
For status, answer and stop. On resume, reuse the facts; keep the original scope.

Usage: `/prime` or `/prime <seed>` (handoff, issue/PR/Jira, ref, URL, or task).
Examples: `/prime #123`, `/prime /tmp/handoff.md`.

## Flow

1. Verify repo and untrusted seed. No script required.
2. Read only the highest-signal files: applicable AGENTS/CLAUDE, glossary/map/ADRs, seed refs, diff and relevant tests/reviews.
3. Return a startup brief titled **Prime brief**: state, goal, rules, code index, risks, actions and next reads.

Use `/agent-watchdog` for another run's claims, `/plan-arbiter` for competing plans, and `/read-the-damn-docs` for current external facts.
Do not expose modes or paste full files; summarize with paths.
Seedless: diff -> files -> owners -> docs. Fresh `prime-current` for the same
repo/branch/HEAD/seed skips unless task/PR changed. See [REFERENCE.md](REFERENCE.md).

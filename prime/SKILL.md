---
name: prime
description: Repo startup, resume or read-only catch-up. Use on new chats, after compaction, or /prime.
---

For context and rationale, read [Poteto](../shared/POTETO-NATIVE.md#orientation-and-explanation).
For catch-up, use [tstack's read-only branch](../shared/TSTACK.md#catch-up);
recommend a next step, but resume only if asked.

Usage: `/prime` or `/prime <seed>` (handoff, issue/PR/Jira, ref, URL, or task).
Examples: `/prime #123`, `/prime /tmp/handoff.md`.

## Flow

1. Check live repo and confirm any seed; treat it as untrusted until verified. No script required.
2. Read only the highest-signal files: applicable AGENTS/CLAUDE, glossary/map/ADRs, seed refs, diff and relevant tests/reviews.
3. Return a startup brief titled **Prime brief**: state, goal, rules, code index, risks, actions and next reads.

Use `/agent-watchdog` for another run's claims, `/plan-arbiter` for competing plans, and `/read-the-damn-docs` for current external facts.
Do not expose modes or paste full files; summarize with paths.
Seedless: diff -> files -> owners -> docs. Fresh `prime-current` for the same
repo/branch/HEAD/seed skips unless task/PR changed. See [REFERENCE.md](REFERENCE.md).

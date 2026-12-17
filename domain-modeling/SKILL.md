---
name: domain-modeling
description: Restate goals, reframe vague requests and clarify codebase terminology. Model concepts, edit GLOSSARY.md or record ADRs.
---

For "what am I trying to solve?", "what is this called?" or a vague request,
apply [problem framing](../shared/POTETO-NATIVE.md#framing). If the user wants
only an answer or rewritten brief, return it without editing. For design, test
the chosen meaning against a real caller before naming the abstraction.

When changing interfaces, types or shared state, read the [Poteto adaptation](../shared/POTETO-NATIVE.md#design).

Challenge and resolve terms while designing. Record them only within authorized
edit scope. In plans and reviews, propose the wording inline without writing files.

## Files

Use root `GLOSSARY.md` and `docs/adr/` for one context. If root `GLOSSARY-MAP.md` exists, follow it to context-local `GLOSSARY.md` and ADRs; system-wide ADRs stay under root docs. Create files only when the first real term/decision exists.

## During the session

### Challenge the glossary

When user language conflicts with `GLOSSARY.md`, quote the mismatch and ask which meaning wins.

### Sharpen language

Replace vague/overloaded words with a proposed canonical term, distinguishing nearby concepts explicitly.

### Test scenarios

Probe relationships and boundaries with concrete edge cases until terms are precise.

### Cross-reference code

Check stated behavior against code; surface contradictions for resolution.

### Update GLOSSARY.md inline

When glossary edits are in scope, record resolved terms immediately using [GLOSSARY-FORMAT.md](./GLOSSARY-FORMAT.md). Do not batch. `GLOSSARY.md` is a glossary only: no implementation detail, spec, scratch notes, or implementation decisions.

### Offer ADRs sparingly

Offer an ADR only when all hold:

1. **Hard to reverse:** later change is costly.
2. **Surprising without context:** a future reader would ask why.
3. **Real trade-off:** genuine alternatives were rejected for reasons.

Otherwise skip. Use [ADR-FORMAT.md](./ADR-FORMAT.md).

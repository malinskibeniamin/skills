---
name: ux-copy
description: Write or review product UI copy. Use when changing buttons, labels, headings, dialogs, errors, empty states, toasts, help, i18n or terminology.
---

Good UI copy lets someone predict what each control will do. A shorter version that
changes their prediction is worse.

## Write

1. Read the handler. If copy and code disagree, describe what the code does and report
   the mismatch; the code may be the bug.
2. Write controls first. Each label names what will happen: "Request access", not
   "Join", when an admin must approve.
3. Add body text only for what someone could still get wrong, using the
   [decision facts](REFERENCE.md#facts-that-change-the-decision). Leave good copy alone.

Read [REFERENCE.md](REFERENCE.md) for wording, capitalization, length and examples.
Use the project glossary and canonical product names; [GLOSSARY.md](GLOSSARY.md) is
product-specific. For localization and vocabulary, load
[better-writing](../jakubkrehel-skills/better-writing/SKILL.md); this skill's rules win.

Never invent behavior, permissions, causes, or recovery; flag gaps outside the UI.
Make only requested changes. Do not imply human approval.

## Review

Read changed strings in context. Give location, exact quote, named pattern, and rewrite
or removal. A clean review names files read and distinct UI strings checked.
Do not claim visual checks from source. Review does not edit.

## Scope and checks

Covers TSX/JSX, i18n and chat UI, not docs or replies. For prose, read [Poteto](../shared/POTETO-NATIVE.md#writing).

Hooks: install `ux-copy-check.sh`, `prose-style-check.sh` and `_hook-lib.sh` from `scripts/`
on PostToolUse `Edit|Write`; verify activation. Escapes need reasons:
`// allow: ux-copy [reason]`, `<!-- allow: prose-style [reason] -->`.
[Tone evals](evals/RUBRIC.md).

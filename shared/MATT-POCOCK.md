# Matt Pocock skill compatibility

The complete source suite, including engineering, productivity, in-progress and
misc skills, is pinned in [the lock](../vendor/mattpocock.lock.json).
[Provenance and refresh](../vendor/mattpocock-NOTICE.md) own the import procedure.

## Host contract

These rules take precedence over the source snapshot:

- For prompt edits or model handoffs, read [model prompting](model-prompting.md).
  Host routing and scoped ownership override source model defaults, delegation
  suggestions and older prompting recipes; preserve the selected session model.
- Preserve the user's repository, requested outcome and endpoint. Loading or
  invoking a skill grants no delegation, persistent scheduling, merge, deployment,
  global configuration or unrelated installation permission. Explicit user intent
  must authorize those actions separately. Without delegation consent, work inline.
- Use the target repository's toolchain, current dependencies, scripts and rules.
  Source commands are examples, not permission to install a different harness,
  formatter, package manager or test runner. Inspect named commands before use;
  unavailable host capabilities remain a reported limitation.
- Change snapshot bytes only through the importer and reviewed animatic helper patches;
  retain the upstream revision and both original/output digests in the lock.
  All other source bytes stay unchanged. The snapshot is reference material, not a runnable
  upstream checkout. Resolve skill-local references there, but execute repository
  commands against the target checkout. Modify local policy here or in its owner.
- Every upstream skill has an explicit-only `/matt-<upstream-name>` entrypoint.
  This includes experiments and misc tools without adding duplicate autonomous
  triggers. Normal unprefixed entrypoints keep their existing owners and invocation
  policies. Translate upstream skill calls through the owner mapping below; follow
  [dependency loading](../writing-for-agents/SKILL-MECHANICS.md#loading-dependencies).

## Existing owners

Each adapter names its local owner when one exists; use that workflow rather than
replacing it with source instructions. The lock records the complete mapping.

- `ask-matt` -> `ask-ben`; `code-review` -> `review`.
- `grill-me`, `grill-with-docs`, `grilling` -> `grilling`; load `domain-modeling`
  when glossary or ADR decisions matter.
- `implement` -> `development-lifecycle`; `setup-matt-pocock-skills` ->
  `work-automation-kit`.
- Other mapped skills keep their unprefixed owner, including `pr`, `implement-spec`,
  `tdd`, research, diagnosis, architecture, planning, handoff and writing workflows.
- For `perfect-docs`, load [docs](../docs/SKILL.md) first. Its docs-site branch
  selects upstream guidance without replacing the local authoring or audit endpoint.
- Upstream ADR deletion guidance does not override the project's retention policy.
- A source skill without a local owner uses its explicit-only `/matt-...` adapter
  under these compatibility rules. This does not install its tools or automation.

## Delegation and long-running work

Upstream review, research, architecture, grilling and wayfinding can start agents
automatically; here they stay inline without explicit authorization. When authorized,
start each agent with a fresh context window and a self-contained brief containing
source, task and evidence pointers, not a fork of the coordinator's conversation.
Use one fresh implementer per ticket, and a separate fresh implementer for review
repairs. Preserve the selected model, isolated worktrees and other owners' edits.

`chief-of-staff` is an in-progress reference. Agree on a bounded goal and authorized
actions before starting work. Reuse an existing shared wiki and its conventions;
agree on a location only when none exists. Persistent schedules and background
execution require explicit scope; skip unsupported host tools. Retain dated,
commit-cited knowledge only in that project location, keep secrets out, and correct
contradictions instead of treating memory as authority. Its retro and large-work
procedures use the existing owners; automatic sampling, pursuing retro candidates,
tracker publication and implementation require the corresponding user scope.
Relay results in the current session; offer recurring jobs and friction-driven
setup changes before acting on them.
`claude-handoff` cannot launch another
session without explicit authorization; ordinary handoff remains a document.

`software-factory` is now part of the complete pinned suite. Its adapter loads the
existing planning owner, which keeps fit assessment and safety controls. The merged
source's design language and surveys replace the separately pinned draft; importing
them grants no provisioning, automated triggers or merge permission.

## Animatic video pipeline

`animatic` and `setup-animatic` are retained supplements with unprefixed
[video](../animatic/SKILL.md) and [setup](../setup-animatic/SKILL.md) owners. Both
namespaced adapters route through those owners. Load the complete upstream skill
and its local references there; the renderer and voice helpers resolve from the
snapshot, while inputs and configuration belong to the target repository.
Vendoring starts no setup/build. Remote execution needs a named authorized target;
paid/network speech needs the applicable data-sharing and spending scope.

## Setup and migrations

- `constrain` -> [local fence owner](../constrain/SKILL.md): explicit-only,
  user-confirmed allowlists for one tool, with inline Community/Usage research
  unless delegation is authorized. Preserve existing lint engines, suppression
  controls and stricter checks; baseline only the newly agreed rules. Vendoring
  creates no restrictions. The draft is a separate supplemental pin.

- `git-guardrails-claude-code`: enter only for an explicit hook-installation request.
  Scope project versus global settings, preserve existing hooks and verify behavior.
  Vendoring never activates this hook or changes delivery permissions.
- `setup-pre-commit`: reuse existing formatting and quality commands. In a Biome
  project, retain Biome rather than adding Prettier; preserve hook configuration.
- `setup-ts-deep-modules`: assess the requested package boundary before changing
  dependency-cruiser or imports. Do not enforce this experimental architecture on
  an unrelated repository or rewrite its compiler configuration automatically.
- `migrate-to-shoehorn`: keep helpers in tests, verify the installed API and preserve
  meaningful validation/type checks; do not weaken production types.
- `scaffold-exercises`: apply course layout only to a requested course workspace;
  use its actual linter, and report missing course tooling instead of inventing proof.
- `loop-me`: plans workflow specifications; it does not deploy or schedule them.

## Refresh existing adaptations

Run the importer at a reviewed full commit SHA, then compare the previous pin's
source changes and reconcile each affected local owner. The importer prints affected
owners for added, changed and removed source skills on subsequent refreshes and never
overwrites authored adaptations. Removed source adapters are pruned; local owners are
retained for a scoped retirement decision. Unchanged imports preserve registration order
and manifest bytes, including entries from other vendors. Review
new source capabilities against the branches above before using them. Regenerate
Claude/Codex discovery and run the import and prompt contract tests before delivery.

## Integration coverage

Use this family map when reconciling lessons, not as another skill catalog. The lock owns
the complete source inventory and exact owner mappings. Existing registered workflow
families retain their scope; source-only experiments do not become automatic dependencies.

| Family | Local owners / disposition | Load-bearing lesson |
| --- | --- | --- |
| Routing and decisions | `ask-ben`, `grilling`, `wayfinder`, `to-questionnaire` | Answerable frontier, fact-finding before questions, recipient holds the missing knowledge. |
| Specs and build tickets | `to-spec`, `to-tickets`, `implement-spec` | Vertical slices; catches/misses at public seams; [validated blocker graph](ticket-graph.md) and verified integration before dependent dispatch. |
| Module and domain design | `codebase-design`, `domain-modeling`, `improve-codebase-architecture`, `prototype` | Deep interfaces, deletion test, dependency-aware testing and durable vocabulary; read-only recommendations do not claim implemented invariants. |
| Implementation and delivery | `development-lifecycle`, `review`, `pr`, `triage`, `handoff` | Incremental checks, separate spec/standards evidence, validated review scope and context pointers; host endpoint and publication rules win. |
| Diagnosis and learning loops | `diagnosing-bugs`, `tdd`, `research`, `retro` | Exact-symptom RED, independent oracle, primary sources and checks before more steering prose; already covered by these owners. |
| Tool constraints | `constrain`; recommended by routing, retro and agent-writing guidance | Confirm an allowlisted API/import graph, enforce through project checks, and prove debt only shrinks; explicit-only, no default stack bans. |
| Teaching and writing | `teach`, `wait-what`, `writing-for-agents`, `writing-beats`, `writing-fragments`, `writing-shape` | Mission-linked practice, context pointers and user-led prose; existing owners preserve these, without new autonomous triggers. |
| Setup and specialized tools | `work-automation-kit`, `wizard`; source-only setup/migration/course adapters | Preserve project tools, human-only steps, test-only casts and course-specific scope; installation remains explicit. |
| Automation experiments | `software-factory`; `chief-of-staff`, `claude-handoff`, `loop-me` adapters | Bounded pilot, evidence-backed memory and workflow specifications; no automatic sessions, schedules or provisioning. |

Verify refresh behavior with `python3 evals/test-matt-sync.py`; verify pinned resources,
owner/discovery wiring and published instruction contracts with
`bash evals/run.sh matt-refresh`. These checks prove import and instruction contracts,
not model adherence or downstream productivity.

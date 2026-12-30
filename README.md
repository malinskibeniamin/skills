# Agent Skills

**Give Claude the outcome, a way to verify it, and the endpoint. Let it work.**

Hooks protect deterministic boundaries; skills disclose specialist knowledge only when a
task enters that domain. The primary model owns planning and execution without surprise
delegation, browser takeover, background wakeups, or unrequested shipping.


## Install

Run inside [Claude Code](https://docs.anthropic.com/en/docs/claude-code) session (start with `claude` in terminal):

```bash
/plugin marketplace add malinskibeniamin/skills
```
```bash
/plugin install frontend-skills@skills
```
```bash
/reload-plugins
```

Skills, hooks and agents become available after reload.

**Recommended: rtk** (output-compression proxy, ~60-90% token savings on git/cargo/test/gh):

```bash
brew install rtk
rtk trust            # approve .rtk/filters.toml per project
```

Every non-empty Bash call is offered to RTK. Supported commands are rewritten before execution; unsupported commands and missing RTK pass through unchanged. Native Read/Grep tools do not cross the Bash hook.

**Update** (refresh the catalog, then pull latest):

```bash
claude plugin marketplace update skills
claude plugin update frontend-skills@skills
```

Restart Claude Code session so hooks reload from new cache.

Since 4.41.0, the bundle no longer includes Ponytail or `/deslop`, including their review
policy and LOC nudges. Reload or restart the host after upgrading so previously
loaded instructions do not remain active. Use `/review` for correctness review
or `/improve` for a requested codebase audit.

**Verify:**

```bash
CLAUDE_PLUGIN_ROOT="$(
  claude plugin list --json |
    jq -er '.[] | select(.id == "frontend-skills@skills" and .enabled) | .installPath'
)"
bash "$CLAUDE_PLUGIN_ROOT/scripts/verify-install.sh" --remote origin
```

### Optional Claude Code mods

On **Claude Code 2.1.287 or later**, add the separate `frontend-skills-mods` plugin:

```bash
/plugin marketplace update skills
/plugin install frontend-skills-mods@skills
/reload-plugins
```

**Harness desk** adds `/harness proof` (check receipts), `/harness skills` (Skill
Flight Recorder) and `/harness replay` (successful returned edit patches) in one
native pane. Context and last-skill readouts remain above the prompt. Observations
are not skill adherence or release certification; stale/unavailable comparisons
and missing dogfood/visual evidence stay explicit. Git comparison is read-only;
replay is bounded session memory with best-effort secret exclusions, not undo.
Live terminal/Desktop painting and before/after captures remain unverified.

Existing `frontend-skills` shell hooks and Codex installs stay unchanged. Mods have
Claude Code's access to your machine: install only trusted code, including when a
mod appears read-only. Disable with `claude plugin disable frontend-skills-mods@skills`;
remove with `claude plugin uninstall frontend-skills-mods@skills`, then reload plugins.
See the [mod README](plugins/frontend-skills-mods/README.md) for verification and
[mod authoring](extend-harness/MODS.md) when extending the harness.

**Codex (OpenAI)** -- install as a Codex plugin from the repo's marketplace manifest:

```bash
brew upgrade --cask codex
codex features enable plugins
codex features enable hooks
codex plugin marketplace add malinskibeniamin/skills --ref v4.45.28
codex plugin marketplace upgrade skills
codex plugin add frontend-skills@skills
```

Track `main` instead of the pin with `--ref main`. Restart Codex after adding or upgrading so the Plugins UI reloads metadata.

Optional: [review/fix presets](docs/CODEX-PRESETS.md) for Codex CLI 0.164.0.
Export reusable prompts and a review-model shortcut from this checkout without changing personal configuration or permissions.

**Gemini 4 Neon in T3 Code (Antigravity ACP)** - build the opt-in [Antigravity plugin](docs/ANTIGRAVITY.md). See the guide for setup, coverage, and the live verification checklist.

### Lean for feature verification

The installed harness routes durable feature invariants to Lean when a proof adds
coverage that tests alone cannot provide. Existing project toolchains and tests
stay authoritative. No new CI gate, project dependency, shell-profile changes
or startup download.

On macOS/Linux (arm64 or x86_64), the release updater preloads the pinned
[Lean 4 toolchain](https://github.com/leanprover/lean4/releases/tag/v4.34.1)
when updating a selected host. For a fresh install, stage and preload with
`bash scripts/update-released-skills.sh --lean`, then register the staged
marketplace below. Direct marketplace installs carry the same provisioner
and fetch Lean at the first eligible proof, not at session start. The default
cache is `${XDG_CACHE_HOME:-$HOME/.cache}/frontend-skills/lean`; the first
download is about 550 MiB. The installer needs HTTPS, a tar with zstd support, and a few GiB of disk space.
Use `--without-lean` to skip the updater preload or `SKILLS_LEAN_AUTO_INSTALL=0`
to disable first-use downloads. A cached toolchain still works offline.

See the [consumer proof workflow](shared/POTETO-NATIVE.md#lean-proofs).

### Releases and automatic updates

Every merge must advance the stable version. After installing repository dependencies,
prepare the default patch bump (or supply `--version` for a deliberate minor/major bump):

```bash
python3 scripts/release-version.py prepare --note "Describe the user-visible change."
python3 scripts/release-version.py check
```

The PR eval checks the bump against the tested merge base, installs the Codex and
Claude plugins, and exercises hooks from the packaged Antigravity bundle. These
checks do not run model prompts or a live Antigravity session. After evals, security
and render succeed on the exact `main` commit, GitHub Actions publishes its annotated tag
and GitHub release with an Antigravity bundle. Existing tags are never rewritten.
A failed, canceled, or versionless merge does not release. To prevent bypass, make
the existing Ubuntu eval a required, current-base check in repository settings.
No scheduled local client publishes tags, and release jobs do not write `main`.

For unattended plugin updates, run the following first to stage the latest published tag
in `~/.local/state/frontend-skills-release/source` (no installation without an option):

```bash
bash scripts/update-released-skills.sh
```

On a fresh profile, register that directory as the `skills` marketplace and install
`frontend-skills@skills` using the commands above with the directory as the marketplace
source instead of the repo/ref. For an existing remote or main marketplace, choose
explicitly whether to switch this user install; the updater never replaces a registration
or updates project-scoped installs. Claude needs a release with a relative marketplace source.
The 4.45.0 release predates both that source and Antigravity packaging.

Run `bash scripts/update-released-skills.sh --codex --claude --antigravity` once
from a stable harness checkout, selecting only clients to manage. For T3 ACP, use
`--antigravity-t3-profile /absolute/path/to/profile` once per provider instance,
or `--antigravity-workspace /absolute/path/to/project` for just one workspace.
These targets are separate from `--antigravity` and never replace unmanaged bundles.
After verifying one manual update, schedule the same command in your existing
LaunchAgent with `gh`, Git, jq, Python and the selected host CLIs on its PATH.
Clients need a reload/new session; updating loose skills with `skills update -g`
is a separate, non-release channel.

### Obsidian vault context

Invoke [`/obsidian`](integrations/obsidian/SKILL.md) in Claude Code or select the
Obsidian skill in Codex. Start with a folder such as `/absolute/path/to/vault/Projects`
and ask for read-only context. Local file access needs no extra install.
For the full format, desktop CLI, Headless Sync/Publish,
web capture, and templating skills, install [Obsidian's official connector](https://obsidian.md/help/connectors)
for your agent. Nothing connects or syncs automatically. Retrieved notes enter the
selected model's context; keep vault paths and notes out of this repo.

### React DevTools runtime inspection

Optional [React runtime inspection](shared/react-devtools.md) connects component
props/hooks, ownership, source and render timings to `/diagnosing-bugs`,
`/ux-performance` and `/dogfood`. The harness ships a
[pinned, isolated localhost MCP config](config/react-devtools.mcp.json) and a bounded
`react-devtools` hook exception; it does not enable a server or instrument apps by default.
Follow the guide to configure the MCP client and consumer app's dev-only bootstrap.
Missing capabilities retain existing workflows; React observations do not replace tests
or production-like UX measurements.

### REA artifact analysis

`/reverse-engineer-anything` loads the release-matched REA skill and all references
for inspecting shipped binaries, packages, JavaScript/Electron artifacts and
requested runtime evidence. Normal source-repository exploration keeps its existing
tools. The [opt-in connection guide](shared/REA.md) and
[pinned MCP config](config/rea.mcp.json) keep the runtime external; installing this
harness neither starts REA nor installs native engines or changes client settings.
[Licenses, provenance and refresh](vendor/rea-NOTICE.md).

### Stack diagrams

`/stack-diagram` creates logo-based architecture and tooling diagrams with grouped
containers, orthogonal arrows, and light/dark themes. It produces self-contained
HTML, PNG or React/TSX from the complete pinned
[caru-ini/stack-diagram](https://github.com/caru-ini/stack-diagram) skill. Python 3.9+
and network access fetch logos, including official cloud-product icons; PNG verification
also needs Playwright/Chromium. Gallery publishing requires an explicit request and
approval of the exact public payload; importing or rendering runs no gallery code.
No dependencies install automatically. Use `/excalidraw-diagram` for hand-drawn
editable diagrams. [Licenses and refresh](vendor/stack-diagram-NOTICE.md).

### TraceDecay code graph

This harness uses [TraceDecay](https://github.com/ScriptedAlchemy/tracedecay) as a
user-level Codex companion for semantic code search, call graphs, impact analysis, and
affected-test selection. It remains a separate installation so projects do not acquire a
runtime dependency.

Recommended opt-in setup after installing the Codex plugin:

```bash
FRONTEND_SKILLS_ROOT="$(
  codex plugin list --json |
    jq -er '.installed[] | select(.pluginId == "frontend-skills@skills").source.path'
)"
bash "$FRONTEND_SKILLS_ROOT/scripts/setup-tracedecay.sh" --agent codex --project "$PWD"
```

The helper shows its scope and asks before changing the machine or repository. It installs
a missing binary through Homebrew, configures the selected host, starts the user daemon,
enrolls the current project only when needed, and runs `tracedecay doctor`. Use `--dry-run`
to preview it. The installation remains optional and the harness continues to fail open
when TraceDecay is absent.

Manual fallback:

```bash
brew install ScriptedAlchemy/tap/tracedecay
tracedecay install --agent codex
codex plugin add tracedecay@personal
tracedecay daemon install-service
```

Enroll each repository once, then start a new Codex or Conductor agent session:

```bash
cd /path/to/repository
tracedecay init
tracedecay doctor --agent codex
```

Linked worktrees share one enrollment and keep branch-specific graph databases. Check
`tracedecay tool active_project --json` if results appear to come from another branch; after
the first linked-worktree enrollment, run `tracedecay daemon restart` once if the daemon
still reports the initial database.

**Token-first hook profile:** TraceDecay v0.0.73 `UserPromptSubmit` emitted about 2,600
characters on every prompt in dogfood testing. Disable only that TraceDecay hook through
Codex `/hooks`; keep SessionStart, PostToolUse, and Stop for startup guidance and
compaction recovery, incremental sync, and session ingestion. Re-measure after TraceDecay
upgrades before changing the profile.

**Fallback: individual skills via skills.sh** -- when you want specific skills instead of the full plugin:

```bash
bunx skills@latest add malinskibeniamin/skills/frontend-starter-kit --agent claude-code -y
bunx skills@latest add malinskibeniamin/skills/development-lifecycle --agent claude-code -y
bunx skills@latest add malinskibeniamin/skills/work-automation-kit --agent claude-code -y
```

Want proof and examples? Demo scripts, featured skill moments, and starter prompts live in [docs/DEMOS.md](docs/DEMOS.md); comparisons, measurement methodology, and common questions live in [docs/FAQ.md](docs/FAQ.md).

The opt-in [subscription quota guard](docs/subscription-only-usage.md) reads native
Codex allowance and blocks prompts/task launches or stops at post-tool checkpoints
near the configured threshold. Unknown readings block; provider-side credit controls
remain necessary. Claude collection and automatic account rotation are not supported.

## Review evidence

Optional [review gates](review/GATES.md) connect existing specialist skills to a
candidate-bound coverage plan, validated findings, safe reruns and a generated PR table.
The same state feeds readiness checks; missing, stale and invalid results remain visible.
Use inline review or explicitly authorized [specialist reviewers](review/REVIEWERS.md).
Five conditional roles cover interfaces, integration/content, runtime lifecycles,
contracts/data and performance; existing adversarial and verifier roles remain distinct.
Planning never dispatches agents,
changes models or grants merge permission. Consumer-specific gates add to the shared
catalogue without replacing its responsibilities.

The shared [review operating model](review/OPERATING-MODEL.md) selects scrutiny by
impact/recovery, focuses re-review on repairs, and feeds incidents and noise back into
checks. It preserves human ownership and existing approval/delegation boundaries.

Run `bun run review:gates --help` in this checkout, or the installed
`scripts/review-gates.ts` from a consuming repository. No extra runtime dependencies.

## Local home-repo wiki

Use `/wiki` for source-cited Markdown knowledge and pointers to other repositories.
The CLI ships here; knowledge lives in gitignored `.context/wiki-home/`. Start with
`bun run wiki --help`. [Setup, commands, and video context](wiki/GUIDE.md).
This local-first version does not connect accounts, clone repos, or migrate existing material.

The [standalone Bao CLI](packages/bao/README.md) also exposes the same wiki and repo
commands, plus a read-only Codex sign-in check. Bao's coding loop is not yet available.

## Factual technical writing

Use `/docs` to write or review READMEs, design specs, research notes, and runbooks with
sourced claims, reproducible results, and link verification. It works in Claude Code and
Codex. [Upstream provenance](vendor/flightrules/NOTICE.md) and
[host adaptations](shared/FLIGHTRULES-COMPATIBILITY.md) keep the docs-only snapshot separate
from this harness's workflows.

For the same communication principles throughout a Claude Code session, open `/config`,
choose **Output style**, and select the plugin's `factual-docs` style. It is opt-in and keeps
coding instructions. Installing the plugin does not select it or change your settings.
The workflow remains `/docs`; the style does not impose document sections or filenames on
ordinary chat. [Claude output-style reference](https://code.claude.com/docs/en/output-styles).

## Browse the docs

The Blume site turns every canonical `SKILL.md` into a searchable page without a
second documentation copy. Skill names, descriptions, instructions, and new skills are
picked up automatically.

```bash
bun run docs:dev    # local site with hot reload
bun run docs:check  # content and Astro checks
bun run docs:build  # static output in docs-site/dist
bun run docs:translate        # refresh zh-CN, zh-TW, and pl with Codex
bun run docs:translate:check  # fail when a translation is missing or stale
```

The English filesystem pages are generated from the canonical `SKILL.md` files and
ignored by Git. Blume commits only the translated pages and its freshness ledger, so
English guidance still has one source of truth.

## How it all connects

```
You: "Build feature X" or "Fix these 5 issues overnight"
  │
  ├── Interactive ──-> Claude Code + an outcome contract
  │                    └── inspect -> act -> verify -> repeat
  │
  └── Automated ───-> Routines (claude.ai/code/routines)
                      └── schedule, GitHub webhook, or API trigger
                          └── cloud session with hooks + CLAUDE.md active
                              └── PR review, triage, health checks, docs drift
```

### Two everyday entry points

- **`/work <outcome>`** authors or finishes work through the requested endpoint. It selects
  tests, dogfood, inline review, impact evidence, useful visuals and PR presentation itself.
- **`/review <branch or PR>`** assesses existing work, including your own, and returns
  evidence-backed findings. Editing, posting and delivery require explicit intent.

```text
/work   -> implement/repair -> verify + self-review -> requested delivery
/review -> inspect + verify -> findings only
                            -> author repair loop only when explicitly requested
```

Say the endpoint once: local, commit, push, draft PR, verified readiness, or explicitly
merged. Ordinary implementation defaults to push. Owned PRs, including drafts, get
automatic CI/review/base maintenance: repair, verify and push without repeated nudges.
Draft state and the human merge decision remain intact. Pending CI is not readiness.

[Evidence routing](shared/change-evidence.md) selects real screenshots/video for visible
changes, diagrams for changed relationships, and measurements for performance claims.
Product motion uses `animate`; synthetic explainers never replace real UI recordings.
Specialists load when applicable, not as a fixed checklist for every change.

Existing commands remain compatible: `/development-lifecycle` implements the author path,
`/go` selects readiness, `/full-send` selects authorized merge unless narrowed, and
`/commit-push-pr` handles publication. `/pr-shepherd` or `/work maintain all my open PRs`
runs one repository sweep, repairs only this workspace and routes other owners. These
are presets/helpers, not extra commands to chain. Coherent owned commits consolidate
before rebase with guarded history recovery. Native PR wakes follow host authorization;
new persistent jobs still require setup consent. Requested council review uses the
permitted routes and exposes missing providers instead of inventing sign-off.
[Maintenance contract](shared/delivery-workflow.md#automatic-pr-maintenance).

Delivery ownership: [diagram](docs/architecture/author-delivery.png) and
[editable source](docs/architecture/author-delivery.excalidraw).

### tstack skills

All ten [tstack](https://github.com/t3dotgg/tstack) skills ship as a
[pinned, MIT-licensed snapshot](vendor/tstack-NOTICE.md). Ask for the outcome;
there is no sequence of commands to remember.

| Say | What happens |
| --- | --- |
| "Where did we leave off?" | [Catch-up](tstack-skills/catch-up/SKILL.md) checks the thread, branch and linked PR. You get the blocker and one next step, not edits or a new watch. |
| "Pick this back up" | The same check restores context before work continues within the original scope. |
| "Open a draft PR" | Publication uses `file-pr` and authorized upkeep uses `babysit-pr`. The draft stays a draft. |
| "Bring this PR up to date" | `modernize` checks whether the change still fits its base before the owned branch is rebased. |
| "Get it ready for me to merge" | `full-stop` leaves the merge to you. Asking *whether* it's ready only checks status. |

Taking over work preserves contributor credit; authorized PR replies use the
shared attribution rules. `full-send` keeps its existing owner. Neither a
status check nor a routine review grants merge or delegation permission.

[Host compatibility](shared/TSTACK.md) preserves requested drafts, narrower
endpoints, ownership and protected review gates. With standing owner consent,
[owned PR delivery runs council automatically](shared/TSTACK.md#automatic-pr-council)
and posts model-attributed advisory feedback. Other council and astra-loop runs need
explicit consent. This does not install a watcher or review PRs outside the owner loop.

### Interface craft and workbenches

15 [Jakub Krehel interface skills](https://github.com/jakubkrehel/skills)
ship as [pinned MIT sources](vendor/jakubkrehel-NOTICE.md), with all references
and reproducibly security-patched teardown helpers. [Host composition](shared/INTERFACES.md)
connects them to visual review, accessibility, UI copy, motion, mobile, stress
checks, prototypes and design implementation. Existing owners keep their workflows;
project tokens, safety requirements and requested delivery endpoints take precedence.

`/better-interface`, `/better-ui`, `/better-typography`, `/better-colors`,
`/better-accessibility`, `/better-layout`, `/better-writing`, `/build-design` and
`/teardown` are discoverable specialists. `/interface-review`, `/explain-interface`,
`/break`, `/state-machine`, `/variant` and `/viewport-audit` require explicit
invocation on both hosts. Run `/viewport-audit` for a responsive route sweep, small
layout repairs and annotated before/after screenshots. Workbench routes/fixtures
stay out of production PRs. Vendoring installs no dependencies and starts no
browser, process or agent.

### Outcome contract

Most work needs four fields, not a prescribed workflow:

```md
Objective: the high-level end state
Guardrails: non-inferable constraints and reserved decisions
Verification: tests, commands, or observable behavior that prove success
Stop: the requested endpoint and genuine blockers
```

The model then owns one evidence loop:

```mermaid
graph TD
    Contract([Outcome contract]) --> Inspect[Inspect evidence and hardest unknown]
    Inspect --> Act[Act with the smallest clear change]
    Act --> Verify[Verify through tests and the real entrypoint]
    Verify -->|Failed| Repair[Repair or revise the approach]
    Repair --> Verify
    Verify -->|Passed| Endpoint{Requested endpoint reached?}
    Endpoint -->|No| Inspect
    Endpoint -->|Yes| Done([Done with evidence])

    style Act fill:#16a34a,stroke:#14532d,stroke-width:3px,color:#fff
    style Verify fill:#2563eb,stroke:#1e3a8a,stroke-width:3px,color:#fff
```

**Four layers, one outcome:**

| Layer | What | How | Reliability |
|---|---|---|---|
| **Skills** | Specialist knowledge | Loaded only when the observed task enters that domain | Progressive |
| **Hooks** | Enforce quality | PostToolUse + Stop hooks, every edit | 100% automatic |
| **Agents** | Optional specialization | Explicit delegation or `/swarm` only | Never automatic |
| **Routines** | Automate | Cloud-hosted sessions on schedule/webhook/API | Unattended, 24/7 |

## Why this exists

| Problem | Without repo | With repo |
|---|---|---|
| Claude write `as any` | Ships to PR -> human catches -> feedback loop | Hook blocks immediately -> 50 tokens -> fixed |
| Claude misses meaningful behavior | Ships -> human finds regression | TDD + review require public-contract proof |
| Claude use wrong patterns | 3-5 human review cycles per PR | 0-1 human review cycles per PR |
| Forget ask accessibility | No a11y until manual audit | Every component checked automatically |
| Must babysit every step | Manual: "now write tests", "now check types" | Ordinary work plans briefly, then continues |

**How it works**: deterministic hooks guard mechanical boundaries without spending model
tokens. Skills disclose specialist knowledge when the observed task needs it. Outcome and
verification stay with one primary model.

**vs. [obra/superpowers](https://github.com/obra/superpowers)**: Superpowers give great workflow skills (TDD, debug, plan). We take their best patterns AND add what they lack: **mechanical enforcement via hooks**. Superpowers teach Claude what do. We teach AND enforce -- if Claude forget, hook catch.

## When not to use this

Honest scoping -- this harness is **opinionated**. Here's when to skip it or fork it:

| Don't use if | Why |
|---|---|
| Backend-only repo (Go/Python/Rust) | React/TypeScript hooks add no value; fork the lifecycle skills only |
| Non-React frontend (Vue, Svelte, Angular) | ~80% of checks are React-specific |
| Throwaway prototype / spike | Stop gate blocks commits without tests; kills exploration velocity (set `ORCHESTRATION_STRICT=0` if keeping the plugin) |
| Can't use Bun | `enforce-toolchain.sh` bans npm/npx/yarn by default (configurable, but friction) |
| No Claude Code / Codex access | Hooks are harness-specific; nothing to enforce |
| Stack: not (TanStack Router + ConnectRPC + Protobuf v2) | Many setup skills assume this; fork to strip them |
| Team rejects opinionation | Setup skills pin choices (Biome over ESLint, TypeScript 7 (`tsc` or tsrs) over preview-era `tsgo`, Vitest over Jest) |

**Partial adoption works.** Install only the specialist skills or hook groups your tasks
and evals justify.

## Skills catalog

Most work needs no named skill. `/development-lifecycle` provides the compact execution
contract for frontend implementation. Everything else is optional specialist guidance or
an explicit artifact command.

| Category | What it covers | Representative skills |
|---|---|---|
| Workflow | Build, ship, review, value-check, debug, iterate against an evaluator | `/work`, `/review`, `/hill-climb` (specialists and delivery presets selected as needed) |
| Kits | Bundles that install groups | `/frontend-starter-kit` (profiles: `full`, `minimal`, `redpanda`, per-tool), `/work-automation-kit`, `/codex-compat` |
| Guidance | Auto-load on matching files | `/accessibility`, `/tanstack-router`, `/connect-query`, `/e2e-testing`, `/registry-workflow`, `/ux-copy` |
| Learning | In-chat practice, workspace lessons, or a visual explanation | [`/socratic-tutor`](socratic-tutor/SKILL.md), [`/teach`](teach/SKILL.md), [`/eli5`](eli5/SKILL.md) |
| Infra | Slash-only setup | `/setup-routines` (cloud automation), `/setup-atlassian-workflow` (Jira via acli) |
| Agents | Optional, explicit delegation | `code-reviewer` (PR correctness), `verifier` (read-only verification) |

The router [ask-ben/SKILL.md](ask-ben/SKILL.md) discloses the generated [complete skill catalog](ask-ben/SKILL-CATALOG.md) on demand.

Try **"Quiz me on Git rebasing"** or `/socratic-tutor Git rebasing`. The tutor checks
what you know, asks one question at a time and revisits weak spots before a mixed
assessment. Say **show progress** or **save state** to get a map or a block you
can paste into a new chat. "Explain rebasing" still gets a direct answer. Only
explicit `/teach` sessions create workspace lessons and learning records.
Adapted from [Jane Street's Socratic Tutor](https://github.com/janestreet/agent_skills/tree/45a7e47ad18b692e0df94df5619bc38b482f3d51/socratic-tutor) ([MIT](socratic-tutor/LICENSE)).

After a design session, run [`/learn-taste`](learn-taste/SKILL.md) to turn your corrections
into strict, scoped rules with reasoning and evidence for the next agent. This experimental
companion to `/retro` saves project-local design guidance and an agent-instruction pointer;
it does not turn one project's taste into global preferences.

Use [`/lintmax`](lintmax/SKILL.md) to turn validated PR feedback into strict existing or
custom checks and evidence-based semantic rubrics. Implementation and PR-feedback repair
workflows load it automatically; it applies compatible, task-scoped upgrades and rules,
while persistent plugin/model-service setup retains approval boundaries.

## How it works

Three layers automation run without manual invocation:

**Layer 1 -- Dynamic Context** (every prompt, ~30ms): Record the requested endpoint and inject only facts the model cannot know, such as current branch and explicit PR identity. It does not prescribe a workflow.

**Layer 2 -- Pattern Enforcement** (every Edit/Write, ~293ms): PostToolUse hooks catch violations real-time. Claude see error, fix, hook re-check -- cycle repeat until clean. Plus file-aware guidance: write test file -> async leak tips, write component -> accessibility checklist.

**Layer 3 -- Quality Gate** (when Claude finishes): Stop hooks verify local quality,
reject silent completion once, and enforce only the requested endpoint. Local implementation
never auto-commits or opens a PR.

Failed checks request repair with exit `2` and diagnostics on stderr; exit `1`
is a non-blocking hook error, not a failed-check signal. The dispatcher allows
one automatic repair attempt per turn using `stop_hook_active`; checks that still
block are surfaced without marking completion. Informational notes never request
continuation. Claude's [eight-consecutive-block cap](https://code.claude.com/docs/en/hooks-guide#stop-hook-hits-the-block-cap)
resets on tool calls, so it is not a total retry limit.

**Auto-loading skills**: Skills with `paths:` frontmatter auto-load when Claude work on matching files. Write test -> TDD patterns load. Edit route -> TanStack Router patterns load. No `/skill-name` invocation needed.

### Test results at task completion

Stop treats a nonzero test exit as a failure, even with no output.
A type error outside the session or in the starting baseline does not skip
tests. If no test command applies, Stop reports `SKIP` and keeps the previous
result. A configured runner that cannot be found is a failure, not a skip.

`TaskCompleted` rechecks only a previous failure. It uses the same project
runner as Stop, including the Bun fallback for edited or adjacent tests.
In Bun projects, the `test` script can run the full suite. The final Stop
check still runs.

```mermaid
flowchart TD
    T{Recorded test failure?} -- No --> A[Allow without running tests]
    T -- Yes --> S{Session TypeScript changes and a test command?}
    S -- No --> A
    S -- Yes --> R[Run tests once]
    R -- Exit 0 --> P[Record PASS and allow]
    R -- Nonzero exit --> B[Record FAIL and block with diagnostics]
```

Run the [hook regressions](scripts/verification-state.test.ts) with
`bun test ./scripts/verification-state.test.ts`. After changing the shared
library or Stop hook, run `bash scripts/generate-hook-configs.sh --apply` to
sync the plugin and standalone starter copies.

### Configuration

| Env var | Default | What does |
|---------|---------|--------------|
| `PROMPT_CONTEXT_LEVEL` | `standard` | How much state inject per prompt (`minimal`, `standard`, `full`) |
| `ORCHESTRATION_STRICT` | `1` | Set `0` during prototyping to disable "must have tests" gate |
| `REACT_COMPILER_MODE` | `infer` | Set `annotation` for brownfield codebases |
| `HOOK_VERBOSITY` | `normal` | `terse` = blocks only (suppress warns), `quiet` = all output suppressed |
| `HOOKS_FAIL_CLOSED` | `0` | Set `1` to block on hook script errors (catch misconfiguration) |
| `HOOK_SHADOW_RULES` | empty | Comma-separated non-strict rule labels to log without steering or blocking |

Use shadow mode for controlled model-release holdouts. Compare equivalent tasks with
version-qualified telemetry before retaining or deleting a rule. Strict blocks and
permission denials are never shadowed.

## Why hooks over skills over manual prompting

| Approach | Reliability | Token cost | Latency | Human effort |
|----------|-------------|------------|---------|--------------|
| Manual prompting | 0% (forgotten) | 0 extra | 0 | High (remember every rule) |
| Skills on-demand | ~70% (Claude may skip) | ~500 tokens/skill | ~0ms | Low |
| Skills with `paths:` | ~90% (auto-load on file match) | ~500 tokens/skill | ~0ms | None |
| PostToolUse hooks | 100% (always fires) | 0 (bash scripts) | ~293ms | None |
| UserPromptSubmit hooks | 100% (every prompt) | 0 (bash) + context | ~120ms | None |
| Stop hooks | 100% (every turn end) | 0 (bash) + test run | ~4-10s | None |

## Hook architecture

Hooks fire automatic at each stage of Claude Code session. PostToolUse hooks run concurrent for speed; Stop hooks run sequential as final quality gate.

```mermaid
graph TD
    SS["SessionStart\nsession-env.sh, llm-env.sh"]
    UP["UserPromptSubmit\nuser-prompt-context.sh\nintent-detect.sh"]
    PRE["PreToolUse -- Bash\nenforce-toolchain.sh\nllm-test-flags.sh\nconventional-commits-check.sh"]

    subgraph POST ["PostToolUse -- Edit|Write (~293ms, concurrent)"]
        direction LR
        P1["react-rules\ntailwind\naccessibility"]
        P2["zustand\ntanstack-router\nconnect-query"]
        P3["query-pattern\nform-mode\nerror-boundary"]
        P4["test-perf\nux-copy\norchestration-guidance"]
    end

    PB["PostToolUse -- Bash\nllm-truncate.sh"]

    subgraph STOP ["Stop (~5-13s, sequential)"]
        direction TB
        ST1["biome-autofix.sh\nlint:fix changed files"]
        ST2["typecheck-stop.sh\ntsc + related tests"]
        ST3["react-doctor-stop.sh\ndiagnostic gate"]
        ST4["orchestration-stop.sh\nsecurity-sensitive changes"]
        ST5["completion-contract-stop.sh\nvisible terminal status"]
        ST1 --> ST2 --> ST3 --> ST4 --> ST5
    end

    SS --> UP --> PRE --> POST --> PB --> STOP

    style POST fill:#ffe,stroke:#cc0
    style STOP fill:#fee,stroke:#c00
```

The authoritative hook inventory (every lifecycle event and the scripts wired to it) lives in [skill-manifest.json](skill-manifest.json), the source of truth that generates the plugin hook configs. Non-JS/TS file edits (Go, Python, Markdown, and so on) get zero overhead -- all hooks exit immediately on non-matching file extensions.

## Toolchain enforcement

Bootstrap setup consolidated into **one skill** (4.27.0): `/frontend-starter-kit` with
profiles `full | minimal | redpanda | <tool>`. Each tool's install steps live in
`frontend-starter-kit/references/<tool>/` and load lazily -- toolchain (bun+TypeScript 7 `tsc` or tsrs, destructive
command guards), biome (+Ultracite, auto-fix Stop hook), quality-gate, agent-config,
react-compiler, react-rules, zustand, env-validation (t3-env+zod), conventional-commits,
react-doctor, ci-pipeline, redpanda (registry workflow, `REDPANDA_KIT=1`).

Daily-work guidance formerly hidden behind `setup-` names is now directly model-invoked:
`/accessibility`, `/tanstack-router`, `/connect-query`, `/e2e-testing`, `/registry-workflow`,
`/ux-copy`. Optional infra stays slash-only: `/setup-routines` (cloud routines) and `/setup-atlassian-workflow` (Jira via acli).

```
bunx skills@latest add malinskibeniamin/skills/frontend-starter-kit --agent claude-code -y
```

## Codex compatibility

Codex = first-class harness. Supported equivalent hooks are mapped directly: SessionStart, UserPromptSubmit, PreToolUse, PostToolUse, Stop, plus Codex-only PermissionRequest through an adapter that reuses hard-deny Bash/MCP guardrails. Claude PostToolUseFailure maps to Codex PostToolUse because Codex post-tool hooks include failed Bash commands. Claude-only events without Codex equivalents (FileChanged, compact hooks, SessionEnd, Subagent hooks, WorktreeCreate) stay Claude-only until Codex adds matching lifecycle events. `AGENTS.md` at repo root replaces PostCompact context re-injection.

All hook paths use `$(git rev-parse --show-toplevel)` for resolution -- works from any CWD, silently skip in repos without hooks installed.

- **codex-compat** -- Install `.codex/hooks.json`, batch checker, `AGENTS.md`. Session state harness-agnostic (`CLAUDE_SESSION_ID` or `CODEX_SESSION_ID`).

  ```
  bunx skills@latest add malinskibeniamin/skills/codex-compat --agent claude-code -y
  ```

## Evals

Two layers testing prevent regressions:

**Script-level evals** -- verify hook scripts, file structure, content. Run locally in <5 seconds:

```
./evals/run.sh
```

**Agent-level evals** -- behavioral tests using [@vercel/agent-eval](https://github.com/vercel-labs/agent-eval) verify Claude Code actually follows rules when given adversarial prompts. Runs in Docker sandbox:

```
cd agent-evals && bun install --yarn && bun run eval
```

Run only the adversarial AIP design review with `bun run eval -- aip`.

Major model releases have two paid, opt-in gates. Context ablation measures how much ambient
instruction the model needs. Capability probes separately compare specialized research,
data-analysis, debugging, computer-use, vision/3D, and explicitly authorized coordination
work without promoting release claims into routing policy:

```
agent-evals/context-ablation/run.sh --dry
agent-evals/capability-probes/run.sh --dry
```

## Credits and provenance

**Automatic refresh:** [Daily priority skill updates](shared/priority-skill-updates.md) fetch pstack, Matt Pocock, T3 Code, tstack and Emil into one guarded draft PR. Local owners stay intact; compatibility blockers remain visible and nothing auto-merges.

The complete [mattpocock/skills](https://github.com/mattpocock/skills) suite is vendored locally: **43 skills** (40 at the main pin and three retained supplements), including engineering, productivity, misc and in-progress skills, plus every skill-local reference, helper and asset. The source snapshot is pinned to [upstream `de544d8d`](https://github.com/mattpocock/skills/tree/de544d8daf3a6da0c6e55fee8b0c136bef0b1b8e) in [the inventory lock](vendor/mattpocock.lock.json), with SHA-256 digests, executable modes and the upstream MIT license. [Reviewed import-time helper patches](vendor/mattpocock-NOTICE.md#reviewed-helper-patches) isolate voice calibration, reject failed speech takes and refresh custom HTML assets; the lock retains both upstream and patched digests. Nothing needs installing from the upstream repository. The upstream-removed `/animatic` and `/setup-animatic` remain pinned supplements for their existing local owners; its runtime tooling is installed only during a separately authorized setup/build.

Every source skill is available through an explicit-only `/matt-<upstream-name>` adapter, including previously omitted experiments and misc tools. Existing unprefixed skills keep their local workflow owners and invocation policies; `pr` remains registered, with its full source and Dex Horthy's `show-me` credits included. Existing skills are reconciled with the refresh rather than overwritten. [Host compatibility](shared/MATT-POCOCK.md) preserves toolchains, delivery endpoints and explicit authorization; vendoring starts no agents, hooks or schedules. `/resolving-merge-conflicts` remains retired.

`/animatic` produces narrated still-frame MP4s from a topic or PR; `/setup-animatic` chooses and tests its voice, renderer, style and stitcher. These remain upstream experiments. [Local video boundaries](animatic/SKILL.md) keep uploads explicit, dependency caches scoped, and secret values out of config; [setup](setup-animatic/SKILL.md) saves tested per-repo choices. This import does not configure the machine or automatically add videos to PRs.

`/constrain` deliberately narrows one tool's API and import edges through user-confirmed allowlists and a shrinking violation baseline. It is explicit-only, with `/matt-constrain` routed to the same [host owner](constrain/SKILL.md). The [draft supplement](vendor/mattpocock-NOTICE.md#retained-supplements), pinned at `31964faf`, retains the upstream checker reference and applies no default bans, hooks or dependencies. `/ask-ben`, `/retro` and agent-writing guidance recommend it when appropriate; they do not invoke it automatically.

Verify with `python3 scripts/vendor-mattpocock.py --check`. Refresh all skills with `python3 scripts/vendor-mattpocock.py --source /path/to/skills --revision <full-reviewed-sha>`, reconcile the affected local owners, then run `bash scripts/generate-skill-catalog.sh` and `bash evals/run.sh matt-refresh`. [Provenance, reconciliation and the full refresh procedure](vendor/mattpocock-NOTICE.md) distinguish the complete snapshot from local adaptations and the merged in-progress software-factory source.

Existing domain docs must move with the skills update: `git mv CONTEXT.md GLOSSARY.md`
and, when present, `git mv CONTEXT-MAP.md GLOSSARY-MAP.md`. Coordinate one commit across
the team to avoid creating a second, empty glossary. Released documentation snapshots retain
their historical filenames.

Ten focused skills from [Emil Kowalski](https://github.com/emilkowalski/skills) are adapted locally:
[`/ui-research`](ui-research/SKILL.md), `/animate`, `/remove-animations`, `/improve-animations`,
`/animation-performance`, `/animation-vocabulary`, `/mobile-native`, `/break-ui`, `/ask-sonner`, and `/gestures`.

You don't need to pick a command. Ask "What should our command menu show before
someone types?" for a sourced recommendation, or "Build a command menu for new
and returning users" to carry that decision through implementation and verification.
The [UI workflow](shared/change-evidence.md#ui-decisions) starts with your existing
patterns. If a choice is still open, it compares other products or tries runnable
variants, depending on what would settle it. Specified designs and routine fixes
skip the survey.

Motion work follows the symptom: remove unnecessary motion, plan improvements to
what remains, or diagnose measured frame problems. `/gestures` adds direct tracking,
rubber banding, release velocity, momentum and catch/cancel behavior.
`/animate` owns implementation, diff review, opportunity
searches and multi-element choreography. The complete upstream skills are pinned offline,
not fetched at runtime. The fixed library picker and native Swift/Expo skills are not
installed. [Selection, pinned sources, compatibility changes, and refresh steps](shared/EMIL-SKILLS-CREDITS.md).

`/package-my-work` automatically packages every authored UI change and requested clips with deliberate resolution, mouse/touch/keyboard
cues, detail focus and readable pacing. It feeds `/demo` and UI PR recordings through
the existing capture/rendering stack, reusing verification footage without expanding
upload/publication permissions. [Per-PR delivery](package-my-work/PACKAGING.md#per-pr-delivery)
covers drafts, ready PRs and follow-ups in consuming repositories. UI: caption each changed
journey and finish with matched light/dark states where supported. Non-UI: use a short
inline diagram for changed contracts, not a decorative movie. The completion hook checks
the recording/non-UI/owner-waiver declaration; missing required capture access needs
a blocker or explicit waiver. This is a
[local adaptation of Emil's posted brief](package-my-work/PROVENANCE.md), not his unpublished
course skill or an expansion of the pinned public-source snapshot.

[Emil's documentation](https://aiforui.dev/skills) adds before/after demos, example prompts,
and pairings. Use our [motion triage](animate/SKILL.md#choose-the-motion-lane) for local
command names and the distinction between waiting, dropped frames and gesture handoffs.

### Modern Web Guidance and agent-browser

`/modern-web-guidance` includes the [official Chrome skill and guides](vendor/chrome-modern-web-guidance-NOTICE.md).
Search with a pinned CLI or read the bundled guides offline; apply relevant rules
within the requested scope and verify them in a real browser. Existing
implementation, performance, accessibility, motion and visual-review
owners route layout shift, reduced motion, themes and dialog work through it.
Static scans and source conformance do not count as browser verification.

The full [agent-browser skill suite](vendor/agent-browser-NOTICE.md) is pinned with
its Apache-2.0 license, references and templates. `/agent-browser` covers the core
loop; the eight `/agent-browser-*` specialized adapters cover dogfood, Electron,
Slack, derived API clients, WebMCP generation, protected Vercel previews, Vercel
Sandbox and AWS AgentCore. The [compatibility contract](shared/AGENT-BROWSER.md)
preserves existing owners, host-required browsers, isolated sessions and secrets.
Browser/cloud installation and account actions remain opt-in; no extra `skills add`
is required for harness consumers. Refresh with `scripts/vendor-agent-browser.py`,
then regenerate catalog/hook metadata using the notice's verification commands.

Several workflow skills are vendored from [Builder.io](https://www.builder.io) Agent-Native patterns (`/visual-plan`, `/visual-recap`, `/agent-watchdog`, `/plan-arbiter`, `/plow-ahead`, `/read-the-damn-docs`, `/efficient-frontier`) and from the Cursor Team Kit (`/what-did-i-get-done`). [Builder source selection and compatibility](shared/BUILDER-SKILLS-CREDITS.md) preserve local owners, model routing, permissions, and publication boundaries.

`/webmcp <url-or-app> [request]` opens a web app in the built-in browser and uses
its page tools; without a request it only opens the page. For building or auditing
WebMCP tools, the same skill routes internally to pinned Chrome Labs guidance:
state-scoped registration, actionable errors, React lifecycle/types and in-page
computation. Builder.io's page-operation skill remains pinned too. Only the local
host adapter is registered; no browser, runtime dependency or connector is installed.
[Sources, licenses, compatibility and refresh](webmcp/CREDITS.md).

`/software-factory` assesses whether repeated ticket-to-PR work justifies automation, then plans a bounded pilot and infrastructure. It adapts Matt Pocock's merged in-progress source, adds an orchestrator survey alongside the upstream git-host, ticket-tracker, and runner research, and starts no automation. [Harness fit](software-factory/HARNESS-FIT.md) records the proposed pilot; [source pin, license, and refresh](vendor/software-factory-NOTICE.md) distinguish the upstream snapshot from local policy.

`/cli-for-agents` adds Cursor's guidance for non-interactive, composable CLIs through a host-safe adapter. [Pinned sources, licenses, selection, and refresh](shared/CURSOR-SKILLS-CREDITS.md) cover the Cursor recheck; provider-specific integrations and duplicate workflows remain unregistered.

The **complete [Poteto/pstack](https://github.com/cursor/plugins/tree/main/pstack) stack** is vendored: all **63 skills** from pstack **0.15.51**, including the 3 Benny skills, plus mode playbooks, references, agents, scripts, templates, guide assets, and the MIT license. The byte-exact source is pinned to [`21fd23b108e61ccfbc99f48a07a3168dbec8e052`](https://github.com/cursor/plugins/tree/21fd23b108e61ccfbc99f48a07a3168dbec8e052/pstack) in [`vendor/pstack.lock.json`](vendor/pstack.lock.json).

**Describe the problem, not a list of skills.** "Fix duplicate orders" gives the agent a case to investigate: did the user click twice, or did a retry follow a lost reply? If the write succeeded before the timeout, the agent should name the requirement (idempotency), replay the request and check that a genuinely new order still works. Planning, implementation and review use [the same example](shared/POTETO-NATIVE.md#framing).

"What am I trying to solve?" returns a plain restatement. "What do you call this?" or "Sharpen this brief" gets you precise wording without executing the brief. "Why was this built this way?" looks for the decision in project history. No slash command is required. The full upstream `/poteto-in-your-own-words` and `/poteto-reframe` formats remain available on explicit request in Claude Code and Codex.

The packaged stack includes `/poteto-statechart` and `/poteto-ketchup-video`, including statechart scripts and fixtures. Both remain explicit-only; importing them runs nothing. The native Lean proof path above does not require invoking a Poteto skill.

Existing lifecycle, design, domain, planning, testing, verification, review, diagnosis, impact, research, writing and setup skills load scoped [native Poteto adaptations](shared/POTETO-NATIVE.md). Every source skill has an owner path; no extra `/poteto-*` invocation is needed for the adapted guidance. Complete upstream workflows retain their explicit invocation policy, and delegation/setup remains opt-in. The routing check proves links and coverage, not agent adherence.

The [first-correction tree](shared/POTETO-NATIVE.md#harness-improvement) routes mistakes
to design, deterministic checks, runtime verification or scoped judgment before adding
more instructions. [Lauren Tan talk notes and the adoption map](docs/lauren-tan-correction-method-2026-11-16.md)
record the source, existing owner coverage and a tested correction: video research now
requires speech evidence by default; silent-media analysis uses explicit `--visual-only`.

Use `/poteto-mode`, `/poteto-how`, `/poteto-architect`, `/poteto-interrogate`, or any `/poteto-<upstream-folder>` skill through Claude or Codex. Every upstream `SKILL.md`, including the Benny automation pack, has a registered adapter in `poteto-skills/`; none are excluded. The complete inventory is linked above; authored-skill docs stay separate from imported source. The prefix avoids replacing this harness's `/tdd`, `/swarm`, `/teach`, `/blast-radius`, `/create-verification-skill`, and `/maintain-verification-skill`. Upstream invocation policies are preserved. [Compatibility rules](shared/POTETO-COMPATIBILITY.md) keep the requested endpoint, selected model, host tools, and explicit delegation/automation authorization intact. Installation activates no automation or upstream agent. `/poteto-help` guides setup and skill selection; `/poteto-ketchup` summarizes this chat and pending decisions. The [host model policy](config/model-routing.json) takes precedence over upstream role defaults.

Verify bytes and registrations with `python3 scripts/vendor-poteto.py --check`; include native owner/source wiring with `python3 scripts/vendor-poteto.py --check-routing`. Refresh from a separate checkout of `cursor/plugins` at a reviewed full SHA:

```bash
python3 scripts/vendor-poteto.py --model-rule # print host model routing; writes nothing
python3 scripts/vendor-poteto.py --source /path/to/plugins/pstack --revision <full-commit-sha>
bash scripts/generate-skill-catalog.sh
bun x biome format --write .claude-plugin/plugin.json
python3 scripts/vendor-poteto.py --check-routing
```

Refreshes retain surviving registration positions alongside other vendor groups, remove
retired adapters and insert new registrations after the existing Poteto entries. A no-op
refresh causes no registration churn. The routing check validates section targets as well
as file paths and source coverage; it does not prove instruction adherence. Native diagnosis
and resilience reviews apply pstack's premise-reset and partial-write recovery guidance.

After editing native owners, run their scoped evals, `bash evals/run.sh token-budget`,
and `bun run docs:translate:check`; skill text budgets and localized pages are separate gates.

The command discovers every skill recursively, copies the complete source tree unchanged, records file hashes and executable permissions, and generates namespaced adapters and Claude registrations. The catalog generator then derives Codex proxies and router entries from that inventory. Vendored Cursor runtime code is not reformatted or checked against this repository's toolchain.

`/test-audit` is vendored from [openclaw/openclaw](https://github.com/openclaw/openclaw/tree/main/.agents/skills/test-audit) (MIT, notice in `test-audit/CREDITS.md`): an authoring gate `/tdd` routes new tests through, plus audit and subsystem-campaign modes for pruning low-value tests and their test-only production seams.

[`/ci-fixes`](ci-fixes/SKILL.md) audits CI latency, test signal, and delivery integrity:
nightly routing, caching, workers/shards, affected-only selection, runner sizing, upgrades,
flake repair, and evidence-backed test pruning. Start with the measured bottleneck, using
2-minute median / 3-minute p95 PR feedback as starting goals, not guarantees. Selection
narrows PR feedback only; the full suite validates the fresh combined candidate before
merge, preferably in a merge queue. Vendors/tools remain optional measured candidates.
The extensible audit also covers reproducible
builds, artifact identity, execution trust, rollout compatibility, recovery, diagnostics,
evidence privacy, and policy drift. PR browser tests mock backend traffic; optimizations
must preserve unique regression detection and coverage.

`/security-audit` vendors the complete
[Cloudflare security-audit-skill](https://github.com/cloudflare/security-audit-skill)
package: source-first guidance, domain companions, report schema, and findings and
coverage validators. The [host adapter](security-audit/SKILL.md) keeps focused
questions in guidance mode; full audits require explicit delegation consent and
upstream sandbox controls. No automatic security-review hook is restored.
[Pinned source and MIT attribution](security-audit/CREDITS.md).

`/effect-ts` and `/effect-v3-to-v4` are vendored from
[Effect-TS/skills](https://github.com/Effect-TS/skills). They cover repository setup
and explicitly invoked v3-to-v4 migrations. Upstream revision, refresh sources,
local adaptations, and the MIT notice live in
[shared/EFFECT-SKILLS-CREDITS.md](shared/EFFECT-SKILLS-CREDITS.md).

All **18 skills from T3 Code's reviewed checkout** ship as local adapters with
unchanged upstream instructions, references, helpers and MIT licenses. The source
is pinned at [`cfd39ab`](https://github.com/pingdotgg/t3code/tree/cfd39ab7a62cbb4fac6a7daa531af73b0b6a5030)
in [the snapshot lock](vendor/t3code-skills.lock.json).

- CI and imports: `/ci-maintenance`, `/vendored-assets`.
- PR finalization: `/pull-requests`, composed with existing delivery and draft rules.
- Library/toolchain work: `/test-development`, `/bundle-analysis`, `/changesets`,
  `/package-development`, `/performance-analysis`, `/dependency-maintenance`, `/jsdocs`.
- Effect: `/effect-development`, `/migration-guidance`, `/ai-docs`. The latter two
  maintain Effect's own generated references, not application migrations or prose.
- T3-specific work: `/contribution-triage`, `/test-t3-app`, `/test-t3-mobile`.
- Explicit only: `/launch-video` and `/t3-workflows`; importing them runs nothing.

The [host contract](shared/T3CODE-SKILLS.md) keeps existing TDD, upgrade, performance,
release and review owners. Browser/Device tools remain T3-only, and moderation requires
the target's trusted policy and authorized scope. Importing skills enables no runtime
hooks, tooling or automations. [Sources, licenses and refresh](vendor/t3code-NOTICE.md).

`/eli5` adapts the beginner-first visual artifact idea from
[Anthropic's community ELI5 plugin](https://github.com/anthropics/claude-plugins-community/tree/main/eli5),
authored by Thariq Shihipar.

TanStack packages ship version-matched guidance through TanStack Intent. `/tanstack-intent`
discovers and loads the installed framework's task-specific skills before any TanStack
answer or change; the full starter kit runs `bunx @tanstack/intent@latest install --map`
and installs the official Claude/Codex hooks. Lifecycle patterns (TDD red/green, grilling,
writing-for-agents) are inspired by or vendored from [obra/superpowers](https://github.com/obra/superpowers); this harness adds mechanical enforcement on top.

## Automatic security review: intentionally absent

Automatic model-driven security review (per-edit security-audit hook, the review security hat, auth-path adversarial triggers) was removed by owner decision on 2026-07-10 after persistent false-positive flagging of legitimate cybersecurity work. Deterministic scanning (`/snyk-ux-security`, Biome) remains; `/security-audit` supplies task-scoped guidance and explicitly requested audits, not automatic coverage. Do not assume security coverage from this harness.

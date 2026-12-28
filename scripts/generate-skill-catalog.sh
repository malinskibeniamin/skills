#!/bin/bash
set -euo pipefail

# Generate the ask-ben routing table and Codex plugin skill index from
# .claude-plugin/plugin.json + each skill's SKILL.md frontmatter. Kills the
# hand-maintained copies: neither surface can drift from registered skills.
#
# Usage: scripts/generate-skill-catalog.sh [--check]
#   (no args)  rewrite ask-ben's catalog reference and generated router pointer
#   --check    exit 1 if the table differs from what would be generated

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
MODE="${1:-apply}"

python3 - "$REPO_ROOT" "$MODE" <<'PY'
import json, pathlib, re, shutil, sys

repo = pathlib.Path(sys.argv[1])
mode = sys.argv[2]

ACRONYMS = {"ADP", "AI", "AIP", "API", "CI", "CLI", "E2E", "ELI5", "GPT", "MCP", "PDF", "PM", "PR", "TDD", "TS", "UI", "URL", "UX"}
BRANDS = {"codex": "Codex", "github": "GitHub", "openai": "OpenAI", "prs": "PRs", "redpanda": "Redpanda", "snyk": "Snyk", "launchdarkly": "LaunchDarkly", "tanstack": "TanStack", "webmcp": "WebMCP"}
SMALL_WORDS = {"and", "or", "to", "with"}
SHORT_DESCRIPTIONS = {
    "accessibility": "Build accessible React interactions and components",
    "agent-watchdog": "Audit and repair work from another coding agent",
    "aip": "Design Google AIP-style protobuf resource APIs",
    "animate": "Build and assess purposeful web UI motion",
    "animatic": "Create narrated still-frame videos from topics or PRs",
    "animation-performance": "Diagnose animation frame and rendering bottlenecks",
    "animation-vocabulary": "Name motion effects and distinguish close animation terms",
    "ask-ben": "Route work through Ben's frontend skill harness",
    "ask-sonner": "Integrate and troubleshoot Sonner notifications",
    "bazel": "Build, test, and diagnose Bazel monorepo changes",
    "bend-laws": "Prove business rules with Bend laws and check shipped code",
    "blast-radius": "Prove non-local change safety with executable evidence",
    "bloat-detector": "Find safe PR cuts that preserve value and performance",
    "brain-dump": "Turn raw thoughts into actionable opportunity maps",
    "branch-brief": "Draft and redline a repo-grounded BRANCH.md contract",
    "break-ui": "Stress-test UI with realistic worst-case data",
    "ci-fixes": "Make CI faster and reliable without weakening test signal",
    "cli-for-agents": "Design non-interactive, composable agent-friendly CLIs",
    "codebase-design": "Design deeper modules with clear interfaces",
    "codex-compat": "Generate Codex hook and instruction parity",
    "codex": "Delegate bounded work through the Codex CLI",
    "commit-push-pr": "Commit, push, and publish a reviewable pull request",
    "connect-query": "Build typed ConnectRPC data flows with Connect Query",
    "constrain": "Fence tool APIs and import edges with checked allowlists",
    "create-verification-skill": "Create a project-local real-app verification harness",
    "demo": "Create a customer-facing feature recording",
    "development-lifecycle": "Author work through its requested delivery endpoint",
    "diagnosing-bugs": "Diagnose hard bugs with a tight feedback loop",
    "dogfood": "Use and stress-test every runnable change",
    "domain-modeling": "Reframe goals and name domain concepts precisely",
    "docs": "Write and review factual technical documents",
    "e2e-testing": "Build resilient Playwright end-to-end tests",
    "effect-ts": "Set up repositories for Effect",
    "effect-v3-to-v4": "Migrate Effect v3 codebases to v4 from upstream references",
    "eli5": "Explain hard topics with big pictures and few words",
    "efficient-frontier": "Route daily, demanding, and review work to approved models",
    "excalidraw-diagram": "Draw editable Excalidraw diagrams from prompts",
    "extend-harness": "Extend and debug the frontend skill harness",
    "frontend-invariants": "Timeless frontend principles that outlive stacks",
    "frontend-starter-kit": "Bootstrap the standard frontend toolchain and gates",
    "full-send": "Author delivery preset through an authorized merge",
    "gestures": "Build direct, velocity-aware and interruptible web gestures",
    "go": "Author delivery preset for verified PR readiness",
    "golang": "Write Go with evidence-backed engineering conventions",
    "golang-review": "Review Go diffs against evidence-backed conventions",
    "grilling": "Sharpen a brief or stress-test a plan or decision",
    "handoff": "Prepare a compact session handoff for another agent",
    "hill-climb": "Improve a defined outcome through bounded evaluation loops",
    "hook-audit": "Audit hook effectiveness, latency, and drift",
    "improve-codebase-architecture": "Redesign architecture to eliminate classes of errors",
    "improve": "Audit codebases or write requested implementation plans",
    "improve-animations": "Audit retained motion and plan prioritized improvements",
    "implement-spec": "Implement a whole spec on one integration branch",
    "launchdarkly": "Audit flag audiences and retirement with LaunchDarkly CLI",
    "learn-taste": "Turn design corrections into reasoned rules for future agents",
    "lie-detector": "Catch tests that cannot fail and claims the diff does not back",
    "lintmax": "Turn review feedback into strict automated checks",
    "maintain-verification-skill": "Audit a project verifier against source and live behavior",
    "make-pr-easy-to-review": "Make pull request history and guidance easier to review",
    "mobile-native": "Fix mobile web viewport, touch, and keyboard behavior",
    "obsidian": "Share Obsidian vault knowledge across harness workflows",
    "package-my-work": "Package UI recordings with clear framing and input cues",
    "plan-arbiter": "Compare competing plans and choose a grounded direction",
    "plow-ahead": "Continue autonomously through routine ambiguity",
    "pr": "Write a PR body that is fast to review",
    "postgresql": "Engineer and operate PostgreSQL from workload evidence",
    "pr-shepherd": "Resume changed PRs and shepherd current workspace repairs",
    "product": "Check that work earns its time and ships business value",
    "prime": "Explore a repo and trace how code works and why",
    "prototype": "Build a throwaway artifact to answer a design question",
    "protobuf": "Design and review protobuf schemas and their consumers",
    "quantify-impact": "Prove meaningful product and codebase improvements",
    "read-the-damn-docs": "Research current behavior from primary documentation",
    "redpanda-ai-gateway": "Run AI CLIs through the Redpanda AI Gateway",
    "registry-workflow": "Maintain component registry taxonomy and sync discipline",
    "release": "Publish an immutable frontend-skills release safely",
    "remove-animations": "Remove unnecessary motion while preserving interaction behavior",
    "research": "Research primary sources and save cited findings",
    "resilience-review": "Review credible high-impact failures with Murphy law",
    "reverse-engineer-anything": "Inspect shipped artifacts and runtime evidence with REA",
    "retro": "Conduct a retrospective on a coding session",
    "resolve-pr-feedback": "Resolve pull request feedback and review threads",
    "pr-approval-loop": "Obtain PR approval and finish feedback, CI, and base upkeep",
    "revamp": "Run a large rewrite with baseline-driven translation",
    "review": "Review a diff with evidence-triggered specialist hats",
    "security-audit": "Review source trust boundaries with Cloudflare's audit workflow",
    "setup-atlassian-workflow": "Configure opt-in Jira and Atlassian workflows",
    "setup-animatic": "Choose and test a repository's animatic toolchain",
    "setup-routines": "Configure automated Claude Code maintenance routines",
    "show-me": "Explain the current topic with concise visual artifacts",
    "skeleton-loaders": "Build layout-matched, accessible skeleton loading states",
    "snyk-ux-security": "Audit dependency security with Snyk and release gates",
    "socratic-tutor": "Practice a topic one question at a time and track mastery",
    "software-factory": "Assess factory fit and plan safe automation infrastructure",
    "stack-diagram": "Draw logo-based stack diagrams in light and dark themes",
    "stack-registry": "Current and banned stack governance for harness rules",
    "stacked-prs": "Create and manage dependent GitHub pull request stacks",
    "stay-within-limits": "Budget long-running agent work around usage limits",
    "steelman": "Build the strongest evidence-backed counterargument",
    "swarm": "Execute independent work across parallel worktree lanes",
    "tanstack-intent": "Load version-matched guidance for every TanStack package",
    "tanstack-router": "Apply typed TanStack Router data and search patterns",
    "tanstack-table": "Apply local Table checks after loading official guidance",
    "tdd": "Develop meaningful behavior through red-green-refactor",
    "teach": "Create workspace lessons and keep learning records",
    "test-audit": "Audit tests for value and prune low-value coverage",
    "thermo-nuclear-code-quality-review": "Run a release-blocking deep code quality review",
    "to-questionnaire": "Create focused discovery questionnaires for stakeholders",
    "to-spec": "Turn the conversation into a tracker-ready spec",
    "to-tickets": "Split a plan into tracer-bullet tickets with blockers",
    "triage": "Prepare issues for reliable agent or human execution",
    "ui-research": "Compare real UI patterns and recommend what to build",
    "upgrade-dependency": "Upgrade a dependency and adapt every affected call site",
    "ux-copy": "Write and review concise, factual product UI copy",
    "ux-performance": "Audit and optimize real web UX performance",
    "video-research": "Turn videos into timestamped research evidence",
    "visual-plan": "Turn a plan into an interactive visual artifact",
    "visual-recap": "Turn a code change into an interactive visual recap",
    "visual-review": "Review customer-facing surfaces from visual evidence",
    "wayfinder": "Map huge, foggy work through decision tickets",
    "webmcp": "Operate page tools or build and audit WebMCP interfaces",
    "wait-what": "Re-pitch that with simpler language and missing context",
    "what-did-i-get-done": "Summarize authored commits into a concise status update",
    "wiki": "Maintain local source-cited knowledge and repo pointers",
    "wizard": "Generate an interactive Bash wizard for manual setup",
    "work-automation-kit": "Install planning, ticketing, and triage workflows",
    "work": "Author, verify, and deliver through the requested endpoint",
    "writing-beats": "Build an article beat by beat with user pivots",
    "writing-for-agents": "Write predictable skills and agent instruction files",
    "writing-fragments": "Mine conversation into reusable writing fragments",
    "writing-shape": "Shape raw Markdown into a coherent article draft",
}

# Vendored inventories feed registration adapters and Codex metadata.
browser_lock = repo / "vendor/agent-browser.lock.json"
if browser_lock.exists():
    SHORT_DESCRIPTIONS.update({
        skill["name"]: skill["short_description"]
        for skill in json.loads(browser_lock.read_text())["skills"]
    })

poteto_lock = repo / "vendor/pstack.lock.json"
if poteto_lock.exists():
    SHORT_DESCRIPTIONS.update({
        skill["name"]: skill["short_description"]
        for skill in json.loads(poteto_lock.read_text())["skills"]
    })

t3code_lock = repo / "vendor/t3code-skills.lock.json"
if t3code_lock.exists():
    SHORT_DESCRIPTIONS.update({
        skill["name"]: skill["short_description"]
        for skill in json.loads(t3code_lock.read_text())["skills"]
    })


tstack_lock = repo / "vendor/tstack.lock.json"
if tstack_lock.exists():
    SHORT_DESCRIPTIONS.update({
        skill["name"]: skill["short_description"]
        for skill in json.loads(tstack_lock.read_text())["skills"]
    })


jakubkrehel_lock = repo / "vendor/jakubkrehel.lock.json"
if jakubkrehel_lock.exists():
    SHORT_DESCRIPTIONS.update({
        skill["name"]: skill["short_description"]
        for skill in json.loads(jakubkrehel_lock.read_text())["skills"]
    })


matt_lock = repo / "vendor/mattpocock.lock.json"
if matt_lock.exists():
    SHORT_DESCRIPTIONS.update({
        skill["name"]: skill["short_description"]
        for skill in json.loads(matt_lock.read_text())["skills"]
    })


def yaml_quote(value):
    return '"' + value.replace("\\", "\\\\").replace('"', '\\"') + '"'

def display_name(skill_name):
    words = []
    for index, word in enumerate(skill_name.split("-")):
        lower = word.lower()
        upper = word.upper()
        if upper in ACRONYMS:
            words.append(upper)
        elif lower in BRANDS:
            words.append(BRANDS[lower])
        elif index and lower in SMALL_WORDS:
            words.append(lower)
        else:
            words.append(word.capitalize())
    return " ".join(words)

# Skills load on every host, so pinned effort must be valid for every permitted model.
routed_models = json.loads((repo / "config/model-routing.json").read_text())["models"]
allowed_efforts = set.intersection(*(set(m["efforts"]) for m in routed_models.values()))


def validate_execution_metadata(path, header):
    # The registry uses block-style frontmatter. Reject opaque flow-style
    # execution fields instead of copying hidden model calls into host discovery.
    if re.search(r"[\{,]\s*['\"]?(?:model|effort|context|type|hooks)['\"]?\s*:", header):
        print(f"MODEL POLICY: {path}: use block-style execution metadata", file=sys.stderr)
        sys.exit(1)
    for field, raw in re.findall(r'^[ \t]*(?:-[ \t]*)?[\'"]?(model|effort|context|type)[\'"]?:[ \t]*([^\n]*)$', header, re.M):
        value = raw.split("#", 1)[0].strip().strip("\"'")
        if (field == "model" and value != "inherit"
                or field == "effort" and value not in allowed_efforts
                or field == "context" and value == "fork"
                or field == "type" and value in ("agent", "prompt")):
            print(f"MODEL POLICY: {path}: {field}: {value} bypasses host-selected routing or explicit delegation; keep models inherited and use deterministic hooks", file=sys.stderr)
            sys.exit(1)


skills = json.loads((repo / ".claude-plugin/plugin.json").read_text())["skills"]
codex_manifest = json.loads((repo / ".codex-plugin/plugin.json").read_text())
if codex_manifest.get("skills") != "./codex-skills/":
    print("DRIFT: Codex plugin skills must point to ./codex-skills/", file=sys.stderr)
    sys.exit(1)

index = repo / "codex-skills"
expected_proxies = {}
registered_skill_names = set()
for entry in skills:
    canonical = entry.removeprefix("./").rstrip("/")
    text = (repo / canonical / "SKILL.md").read_text()
    frontmatter = re.match(r"---\n(.*?)\n---", text, re.S)
    if not frontmatter:
        print(f"MISSING frontmatter for registered skill: {canonical}", file=sys.stderr)
        sys.exit(1)
    validate_execution_metadata(f"{canonical}/SKILL.md", frontmatter.group(1))
    target = f"../../{canonical}/SKILL.md"
    name_match = re.search(r"^name:\s*(.+)$", frontmatter.group(1), re.M)
    description_match = re.search(r"^description:\s*(.+)$", frontmatter.group(1), re.M)
    if not name_match or not description_match:
        print(f"MISSING name or description in frontmatter for registered skill: {canonical}", file=sys.stderr)
        sys.exit(1)
    skill_name = name_match.group(1).strip().strip('"')
    registered_skill_names.add(skill_name)
    short = SHORT_DESCRIPTIONS.get(skill_name, "")
    if not 25 <= len(short) <= 64:
        print(f"MISSING or invalid Codex short description for registered skill: {skill_name}", file=sys.stderr)
        sys.exit(1)
    title = display_name(skill_name)
    metadata = (
        "interface:\n"
        f"  display_name: {yaml_quote(title)}\n"
        f"  short_description: {yaml_quote(short)}\n"
    )
    if re.search(r"^disable-model-invocation:\s*true$", frontmatter.group(1), re.M):
        metadata += "policy:\n  allow_implicit_invocation: false\n"
    expected_proxies[pathlib.Path(canonical).name] = (
        f"---\n{frontmatter.group(1)}\n---\n\n"
        f"Read and follow the complete [canonical skill instructions]({target}) before acting.\n",
        metadata,
    )

for agent in sorted((repo / "agents").glob("*.md")):
    header = re.match(r"---\n(.*?)\n---", agent.read_text(), re.S)
    # Companion reading such as karpathy-failure-modes.md is not an agent.
    if header:
        validate_execution_metadata(agent.relative_to(repo), header.group(1))

if registered_skill_names != set(SHORT_DESCRIPTIONS):
    stale = sorted(set(SHORT_DESCRIPTIONS) - registered_skill_names)
    print(f"STALE Codex short descriptions for unregistered skills: {stale}", file=sys.stderr)
    sys.exit(1)

if mode == "--check":
    actual_proxies = {}
    if index.is_dir():
        for path in index.iterdir():
            skill_file = path / "SKILL.md"
            metadata_file = path / "agents" / "openai.yaml"
            if not path.is_symlink() and path.is_dir() and skill_file.is_file() and metadata_file.is_file():
                actual_proxies[path.name] = (skill_file.read_text(), metadata_file.read_text())
    if actual_proxies != expected_proxies or len(list(index.iterdir())) != len(expected_proxies):
        print("DRIFT: codex-skills differs from registered plugin skills. Run scripts/generate-skill-catalog.sh", file=sys.stderr)
        sys.exit(1)
else:
    index.mkdir(exist_ok=True)
    for path in index.iterdir():
        path.unlink() if path.is_symlink() or path.is_file() else shutil.rmtree(path)
    for name, (content, metadata) in expected_proxies.items():
        directory = index / name
        directory.mkdir()
        (directory / "SKILL.md").write_text(content)
        agents = directory / "agents"
        agents.mkdir()
        (agents / "openai.yaml").write_text(metadata)

rows = []
for entry in sorted(skills):
    d = entry.strip("./")
    p = repo / d / "SKILL.md"
    if not p.exists():
        print(f"MISSING SKILL.md for registered skill: {d}", file=sys.stderr)
        sys.exit(1)
    text = p.read_text()
    m = re.match(r"---\n(.*?)\n---", text, re.S)
    fm = m.group(1) if m else ""
    name = re.search(r"^name:\s*(.+)$", fm, re.M)
    name = name.group(1).strip().strip('"') if name else d
    # Reuse the bounded router copy that also feeds Codex metadata. This avoids
    # truncating model-facing descriptions mid-branch or mid-word.
    first = SHORT_DESCRIPTIONS[name].rstrip(".") + "."
    rows.append(f"| `/{name}` | {first} |")

table = "\n".join(rows)

askben = repo / "ask-ben/SKILL.md"
s = askben.read_text()
START = "<!-- catalog:start (generated by scripts/generate-skill-catalog.sh -- do not edit rows by hand) -->"
END = "<!-- catalog:end -->"

catalog = repo / "ask-ben/SKILL-CATALOG.md"
catalog_content = f"| Skill | Use for |\n|---|---|\n{table}\n"
block = f"{START}\nFor skill discovery, read the [complete skill catalog](SKILL-CATALOG.md).\n{END}"

if START in s:
    new = re.sub(re.escape(START) + r".*?" + re.escape(END), block, s, flags=re.S)
else:
    # first generation: replace the existing contiguous table (header + rows)
    new = re.sub(r"\| Skill \| Use for \|\n\|---\|---\|\n(\| `/.*\|\n?)+", block + "\n", s)
    if START not in new:
        # no recognizable table header: replace the bare row block
        new = re.sub(r"(\| `/.*\|\n?)+", block + "\n", s, count=1)

if mode == "--check":
    if new != s or not catalog.is_file() or catalog.read_text() != catalog_content:
        print("DRIFT: ask-ben catalog table differs from generated output. Run scripts/generate-skill-catalog.sh", file=sys.stderr)
        sys.exit(1)
    print("OK: ask-ben catalog and Codex skill index match registered skills")
else:
    catalog.write_text(catalog_content)
    askben.write_text(new)
    print(f"skill surfaces regenerated: {len(rows)} skills")
PY

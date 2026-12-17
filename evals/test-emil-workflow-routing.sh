# Public instruction-link contract only: this does not prove model selection,
# rendered UI behavior, frame rate, or physical-device verification.

if python3 -B - "$REPO_ROOT" <<'PY'
import pathlib
import re
import sys

repo = pathlib.Path(sys.argv[1]).resolve()
sys.path.insert(0, str(repo / "scripts"))
from markdown_links import inline_targets

routes = {
    "ask-ben/SKILL.md": ("ui-research", "prototype"),
    "research/SKILL.md": ("ui-research",),
    "ui-research/SKILL.md": ("research", "prototype", "animation-vocabulary", "development-lifecycle"),
    "shared/change-evidence.md#ui-decisions": ("ui-research", "prototype"),
    "shared/change-evidence.md#verification-owners": (
        "animate", "animation-performance", "mobile-native", "break-ui", "ask-sonner",
        "remove-animations", "improve-animations", "gestures",
    ),
    "visual-review/REFERENCE.md": ("prototype", "animate", "animation-vocabulary", "mobile-native", "ask-sonner", "gestures"),
    "prototype/UI.md": ("ui-research", "animate", "break-ui", "mobile-native", "gestures"),
    "animate/SKILL.md": ("gestures", "animation-vocabulary", "remove-animations", "improve-animations", "animation-performance"),
    "animation-performance/SKILL.md": ("animate",),
    "mobile-native/SKILL.md": ("gestures",),
    "ask-sonner/SKILL.md": ("gestures",),
    "ux-performance/OPTIMIZATION.md": ("animation-performance",),
}

def links(source):
    path, _, section = source.partition("#")
    page = repo / path
    text = page.read_text()
    if section:
        parts = re.split(r"^## (.+)\n", text, flags=re.M)
        text = next((body for heading, body in zip(parts[1::2], parts[2::2])
                     if heading.lower().replace(" ", "-") == section), "")
    for _, target in inline_targets(text):
        if ":" in target or target.startswith("#"):
            continue
        file, mark, anchor = target.partition("#")
        resolved = (page.parent / file).resolve()
        if resolved.is_file() and resolved.is_relative_to(repo):
            yield resolved.relative_to(repo).as_posix() + mark + anchor

# Only the linked section is loaded. A link elsewhere in the same guide is not a route.
handoffs = [
    ("work/SKILL.md", "development-lifecycle/SKILL.md"),
    ("development-lifecycle/SKILL.md", "shared/change-evidence.md"),
    ("review/SKILL.md", "shared/change-evidence.md"),
    ("visual-review/SKILL.md", "visual-review/REFERENCE.md"),
    ("product/SKILL.md", "shared/POTETO-NATIVE.md#product-and-planning"),
    ("grilling/SKILL.md", "shared/POTETO-NATIVE.md#product-and-planning"),
    ("prototype/SKILL.md", "shared/POTETO-NATIVE.md#product-and-planning"),
    ("prototype/SKILL.md", "prototype/UI.md"),
    ("visual-plan/SKILL.md", "shared/BUILDER-SKILLS-CREDITS.md#host-compatibility"),
    ("jakubkrehel-skills/build-design/SKILL.md", "shared/INTERFACES.md"),
    ("shared/POTETO-NATIVE.md#product-and-planning", "shared/change-evidence.md#ui-decisions"),
    ("shared/BUILDER-SKILLS-CREDITS.md#host-compatibility", "shared/change-evidence.md#ui-decisions"),
    ("shared/INTERFACES.md#build-design", "shared/change-evidence.md#ui-decisions"),
    ("visual-review/REFERENCE.md#research-backed-operating-loop", "shared/change-evidence.md#ui-decisions"),
    ("ui-research/SKILL.md#recommend-one-direction", "shared/change-evidence.md#verification-owners"),
]
missing = [f"{source} -> {target}" for source, target in handoffs if target not in links(source)]
for source, owners in routes.items():
    targets = {link.partition("#")[0] for link in links(source)}
    for owner in owners:
        if f"{owner}/SKILL.md" not in targets:
            missing.append(f"{source} -> {owner}")
assert not missing, "Missing scoped Emil handoffs: " + ", ".join(missing)
for owner in sorted({name for owners in routes.values() for name in owners}):
    canonical = (repo / owner / "SKILL.md").read_text().split("---", 2)[1]
    policy = (repo / "codex-skills" / owner / "agents/openai.yaml").read_text()
    assert "disable-model-invocation: true" not in canonical, f"Manual-only Claude owner: {owner}"
    assert "allow_implicit_invocation: false" not in policy, f"Manual-only Codex owner: {owner}"
print("  PASS  planning, authoring, review and prototypes reach model-invoked Emil skills and return to verification")
PY
then
  PASS=$((PASS + 1))
else
  echo "  FAIL  existing workflows cannot load their scoped Emil owners"
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: existing workflows cannot load their scoped Emil owners"
fi

run_content_eval "$REPO_ROOT/shared/change-evidence.md" 'AGENT-BROWSER.md#layout-shift-replay' \
  'author and review workflows use the same layout-shift replay'
run_content_eval "$REPO_ROOT/shared/AGENT-BROWSER.md" 'vendor/emil/skills/fix-layout-shift/CATALOG.md' \
  'layout-shift replay reaches the pinned cause catalog'

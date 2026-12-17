# Public instruction-link contract only: this does not prove model selection,
# rendered UI behavior, frame rate, or physical-device verification.

if python3 - "$REPO_ROOT" <<'PY'
import pathlib
import re
import sys

repo = pathlib.Path(sys.argv[1]).resolve()
routes = {
    "ask-ben/SKILL.md": ("ui-research", "prototype"),
    "research/SKILL.md": ("ui-research",),
    "ui-research/SKILL.md": ("prototype", "animation-vocabulary"),
    "shared/change-evidence.md": ("mobile-native", "break-ui", "ask-sonner", "remove-animations", "improve-animations", "gestures"),
    "visual-review/REFERENCE.md": ("animate", "animation-vocabulary", "mobile-native", "ask-sonner", "gestures"),
    "prototype/UI.md": ("ui-research", "animate", "break-ui", "mobile-native", "gestures"),
    "animate/SKILL.md": ("gestures", "animation-vocabulary", "remove-animations", "improve-animations", "animation-performance"),
    "animation-performance/SKILL.md": ("animate",),
    "mobile-native/SKILL.md": ("gestures",),
    "ask-sonner/SKILL.md": ("gestures",),
    "ux-performance/OPTIMIZATION.md": ("animation-performance",),
}
missing = []
for source, owners in routes.items():
    page = repo / source
    links = {
        (page.parent / target.split("#", 1)[0]).resolve()
        for target in re.findall(r"\[[^\]]+\]\(([^)]+)\)", page.read_text())
        if ":" not in target and not target.startswith("#")
    }
    for owner in owners:
        target = repo / owner / "SKILL.md"
        if target not in links or not target.is_file():
            missing.append(f"{source} -> {owner}")
assert not missing, "Missing scoped Emil handoffs: " + ", ".join(missing)
print("  PASS  author/review routing, visual critique, prototypes and profiling link Emil owners")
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

# Evals for token budget enforcement.
#
# Guards the harness savings baseline. Blocks regressions where doc size,
# hook output, or test-run verbosity creeps back up silently.
#
# Test A: doc budget (CLAUDE.md, SKILL.md descriptions, MEMORY.md index)
# Test B: hook output size (silent-pass floor, worst-case ceiling)
# Test C: test-run reporter output (vitest/playwright stay under budget)
# Test D: config drift (no verbose reporters reintroduced)

BUDGET_DIR="$REPO_ROOT"

# -- Test A: doc budget ---------------------------------------------

# Use the same limits as CI, including the generated Codex appendix.
if bun run "$BUDGET_DIR/scripts/harness-health.ts" --json | jq -e '
  [.checks[] | select(.name == "claude-md-budget" or .name == "agents-md-budget")]
  | length == 2 and all(.[]; .ok)' >/dev/null; then
  echo "  PASS  CLAUDE.md and AGENTS.md meet the harness budgets"
  PASS=$((PASS + 1))
else
  echo "  FAIL  check ambient instruction budgets with bun run harness:health"
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: ambient instruction budgets"
fi

# Bound the default payload in script-heavy consumers; full mode remains opt-in.
if python3 - "$BUDGET_DIR/.claude/hooks/user-prompt-context.sh" <<'PY'
import json, os, subprocess, sys, tempfile, uuid
from pathlib import Path

with tempfile.TemporaryDirectory() as d:
    scripts = {**{f"custom:{i}": "hidden command" for i in range(120)}, "test": "bun test", "type:check": "tsc"}
    Path(d, "package.json").write_text(json.dumps({"scripts": scripts}))
    for level in ("minimal", "standard", "full"):
        sid = f"budget-{uuid.uuid4()}"
        def invoke():
            return subprocess.check_output([sys.argv[1]], cwd=d, text=True,
                input='{"hook_event_name":"UserPromptSubmit"}',
                env={**os.environ, "CLAUDE_SESSION_ID": sid, "PROMPT_CONTEXT_LEVEL": level})
        try:
            context = json.loads(invoke())["hookSpecificOutput"]["additionalContext"]
            assert invoke() == "", "unchanged context repeated"
            assert "hidden command" not in context
            if level == "minimal": assert "Scripts:" not in context
            elif level == "full": assert "custom:119" in context
            else:
                assert "type:check" in context and "test" in context and "package.json" in context
                assert "custom:119" not in context and len(context.encode()) < 400
        finally:
            import shutil
            shutil.rmtree("/tmp/hook-session-" + sid, ignore_errors=True)
PY
then
  echo "  PASS  standard prompt context lists checks without dumping consumer scripts"
  PASS=$((PASS + 1))
else
  echo "  FAIL  consumer script inventory or delta budget"
  FAIL=$((FAIL + 1)); ERRORS="$ERRORS\n  FAIL: consumer script inventory or delta budget"
fi

ethos_bytes=$(wc -c < "$BUDGET_DIR/ETHOS.md" 2>/dev/null | tr -d ' ')
if [ "$ethos_bytes" -lt 3000 ]; then
  echo "  PASS  ETHOS.md under 3000 bytes ($ethos_bytes)"
  PASS=$((PASS + 1))
else
  echo "  FAIL  ETHOS.md over budget: $ethos_bytes bytes (cap: 3000)"
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: ETHOS.md over 3000 bytes"
fi

# Sum SKILL.md description field chars (frontmatter description only)
desc_total=0
skill_count=0
for skill in "$BUDGET_DIR"/*/SKILL.md; do
  [ -f "$skill" ] || continue
  skill_count=$((skill_count + 1))
  d=$(awk 'BEGIN{c=0} /^---$/{c++; if(c==2)exit; next} c==1 && /^description:/{inDesc=1; sub(/^description: */, ""); print; next} c==1 && inDesc && /^[a-zA-Z_-]+:/{inDesc=0; next} c==1 && inDesc{print}' "$skill" 2>/dev/null | tr -d '\n')
  desc_total=$((desc_total + ${#d}))
done

desc_cap=$((skill_count * 180))
if [ "$desc_total" -le "$desc_cap" ]; then
  echo "  PASS  All SKILL.md descriptions total under ${desc_cap} chars ($desc_total across $skill_count skills)"
  PASS=$((PASS + 1))
else
  echo "  FAIL  SKILL.md descriptions total: $desc_total chars (cap: $desc_cap across $skill_count skills)"
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: skill descriptions over budget"
fi

# review 4600 -> 4725 (2026-09-27) for the /av and /lie-detector hat pointers and receipt
# lines; ask-ben 7675 -> 7700 for the lie-detector catalog row alongside /av.
# /ms adds a review hat and catalog row: review 4725 -> 4775; ask-ben 7700 -> 7800.
# review 4300 -> 4450 (2026-09-25) for the always-on /jb value-hat pointer and its
# receipt line; ask-ben 7400 -> 7450 for its generated /jb catalog row.
# grilling 3650 -> 3675 for the /av value-axis pointer; ask-ben 7600 -> 7675 and review
# 4600 -> 4650 for the /av catalog row and hat pointer.
# Keep the largest model-facing skills on explicit budgets. The aggregate cap
# preserves the measured wave reduction while allowing small wording trades
# between related instructions. review 4300 -> 4400 (2026-09-25) for the
# always-on /ss value line (4450 -> 4550 alongside /jb); ask-ben 7450 -> 7500 for the /ss catalog row.
# The top-10 cap is unchanged. The /ms skill adds 292 bytes beyond the remaining-skill
# cap, so raise it from 175010 to 175350 with 48 bytes of headroom.
# Transcript retro (2026-09-27): grilling 3675 -> 4125 for the stop-signal and
# assumption rules, upgrade-dependency 3125 -> 3375 for the manifest budget,
# commit-push-pr 3200 -> 3375 for the public-repo scrub; wave cap 175350 -> 176225.
lean_skill_total=0
while read -r skill cap; do
  bytes=$(wc -c < "$BUDGET_DIR/$skill/SKILL.md" | tr -d ' ')
  lean_skill_total=$((lean_skill_total + bytes))
  if [ "$bytes" -le "$cap" ]; then
    echo "  PASS  $skill SKILL.md under $cap bytes ($bytes)"
    PASS=$((PASS + 1))
  else
    echo "  FAIL  $skill SKILL.md over budget: $bytes bytes (cap: $cap)"
    FAIL=$((FAIL + 1))
    ERRORS="$ERRORS\n  FAIL: $skill SKILL.md over $cap bytes"
  fi
done <<'EOF'
ask-ben 7800
wayfinder 5000
review 4900
diagnosing-bugs 5600
triage 4100
dogfood 4000
to-tickets 3900
swarm 4000
e2e-testing 4000
resolve-pr-feedback 3800
EOF

if [ "$lean_skill_total" -le 42600 ]; then
  echo "  PASS  top-10 skill wave under 42600 bytes ($lean_skill_total)"
  PASS=$((PASS + 1))
else
  echo "  FAIL  top-10 skill wave over budget: $lean_skill_total bytes (cap: 42600)"
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: top-10 skill wave over 42600 bytes"
fi

# Keep every remaining canonical skill below its pre-pruning ceiling. These
# skills are separate from the earlier top-10 wave above so either wave can
# tighten without silently moving budget to the other.
remaining_skill_total=0
while read -r skill cap; do
  bytes=$(wc -c < "$BUDGET_DIR/$skill/SKILL.md" | tr -d ' ')
  remaining_skill_total=$((remaining_skill_total + bytes))
  if [ "$bytes" -le "$cap" ]; then
    echo "  PASS  $skill SKILL.md under $cap bytes ($bytes)"
    PASS=$((PASS + 1))
  else
    echo "  FAIL  $skill SKILL.md over budget: $bytes bytes (cap: $cap)"
    FAIL=$((FAIL + 1))
    ERRORS="$ERRORS\n  FAIL: $skill SKILL.md over $cap bytes"
  fi
done <<'EOF'
aip 3825
blast-radius 2850
brain-dump 3200
grilling 4200
product 5250
improve 3600
golang 3525
pr-shepherd 3525
stacked-prs 3500
snyk-ux-security 3500
tdd 3425
visual-review 3400
frontend-invariants 3350
improve-codebase-architecture 3300
ux-performance 3275
wizard 3250
go 3200
revamp 3275
commit-push-pr 3375
tanstack-router 3200
postgresql 3175
golang-review 3125
lie-detector 5050
upgrade-dependency 3375
excalidraw-diagram 3100
codebase-design 3000
create-verification-skill 3250
quantify-impact 2975
setup-routines 2975
development-lifecycle 3025
release 2850
to-spec 2850
frontend-starter-kit 2800
domain-modeling 2750
teach 2700
stack-registry 2525
codex-compat 2575
work-automation-kit 2525
make-pr-easy-to-review 2425
maintain-verification-skill 3000
codex 2375
handoff 2375
video-research 2250
redpanda-ai-gateway 2200
connect-query 2125
writing-for-agents 2025
registry-workflow 2000
extend-harness 1925
steelman 1875
efficient-frontier 1875
tanstack-intent 1875
to-questionnaire 1825
ux-copy 1825
hook-audit 1800
demo 1800
eli5 2850
read-the-damn-docs 1775
resilience-review 1750
prototype 1775
agent-watchdog 1600
visual-recap 1575
plan-arbiter 1425
plow-ahead 1400
prime 1200
research 1200
visual-plan 1175
what-did-i-get-done 1000
tanstack-table 975
setup-atlassian-workflow 925
stay-within-limits 900
writing-fragments 825
writing-shape 800
writing-beats 725
thermo-nuclear-code-quality-review 500
wait-what 400
work 325
EOF

# Main's 176225-byte cap plus 550 for /ms checks. The post-v1.3.1 refresh
# adds 200 bytes of bounded room for ticket identity, seam trade-offs, affirmative
# recommendations, and explicit host paths; descriptions/catalog are unchanged.
# 2026-10-20: /product replaces /ss, /mm, /ms, /jb, and /av (14801 -> 5205 bytes);
# lock in the saving, 176975 -> 167600.
if [ "$remaining_skill_total" -le 167600 ]; then
  echo "  PASS  remaining-skill wave under 167600 bytes ($remaining_skill_total)"
  PASS=$((PASS + 1))
else
  echo "  FAIL  remaining-skill wave over budget: $remaining_skill_total bytes (cap: 167600)"
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: remaining-skill wave over 167600 bytes"
fi

# No Unicode punctuation in hot-path docs except the three user-visible
# completion markers, whose em dash is part of the protocol.
unicode_hits=$(python3 -c '
import sys, pathlib
chars = ["\u2014","\u2013","\u2192","\u2190","\u2022","\u00b7","\u2026","\u2018","\u2019","\u201c","\u201d","\u2260"]
total = 0
for p in sys.argv[1:]:
    try:
        t = pathlib.Path(p).read_text()
        for marker in ["\U0001f7e2 done \u2014", "\U0001f7e1 awaiting decision \u2014", "\U0001f534 blocked \u2014"]:
            t = t.replace(marker, "")
        for c in chars:
            total += t.count(c)
    except Exception:
        pass
print(total)
' "$BUDGET_DIR/CLAUDE.md" "$BUDGET_DIR/ETHOS.md" "$BUDGET_DIR/AGENTS.md" 2>/dev/null || echo 0)

if [ "$unicode_hits" -eq 0 ]; then
  echo "  PASS  hot-path docs ASCII-only (no em-dash/arrow/smart-quote)"
  PASS=$((PASS + 1))
else
  echo "  FAIL  $unicode_hits Unicode punctuation chars in hot-path docs (run ASCII normalize)"
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: Unicode punctuation reintroduced in docs"
fi

# Repo-wide: no em-dash or arrow outside completion markers in any .md /
# agent def. Box-drawing glyphs in ASCII art still allowed.
wide_hits=$(python3 -c '
import sys, pathlib
bad = ["\u2014","\u2013","\u2192","\u2190","\u2026","\u2018","\u2019","\u201c","\u201d"]
total = 0
offenders = []
root = pathlib.Path(sys.argv[1])
for p in list(root.glob("*/*.md")) + list(root.glob("*/*/*.md")) + [root / "README.md", root / "AGENTS.md"]:
    if p.is_relative_to(root / "vendor/pstack") or p.is_relative_to(root / "vendor/cloudflare-security-audit") or p.is_relative_to(root / "vendor/emil") or p.is_relative_to(root / ".context"):
        continue  # Immutable upstream bytes have a separate provenance gate.
    if any(x in str(p) for x in ("node_modules", "/dist/", ".original.md", "agent-evals/")):
        continue
    try:
        t = p.read_text()
        for marker in ["\U0001f7e2 done \u2014", "\U0001f7e1 awaiting decision \u2014", "\U0001f534 blocked \u2014"]:
            t = t.replace(marker, "")
        hits = sum(t.count(c) for c in bad)
        if hits:
            offenders.append(f"{p}:{hits}")
            total += hits
    except Exception:
        pass
if total:
    print(f"{total} {offenders[:5]}")
else:
    print("0")
' "$BUDGET_DIR" 2>/dev/null || echo "0")

if [ "$wide_hits" = "0" ]; then
  echo "  PASS  all .md files ASCII-only (no em-dash/arrow/smart-quote)"
  PASS=$((PASS + 1))
else
  echo "  FAIL  Unicode punctuation in .md files: $wide_hits"
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: Unicode punctuation in .md files"
fi

# Trailing whitespace check via python to avoid grep+pipefail abort
trailing_count=$(python3 -c '
import pathlib, sys
n = 0
root = pathlib.Path(sys.argv[1])
for p in list(root.glob("*.md")) + list(root.glob("*/*.md")) + list(root.glob("*/*/*.md")):
    if p.is_relative_to(root / "vendor/pstack") or p.is_relative_to(root / "vendor/cloudflare-security-audit") or p.is_relative_to(root / "vendor/emil") or p.is_relative_to(root / ".context"):
        continue  # Immutable upstream bytes have a separate provenance gate.
    if any(x in str(p) for x in ("node_modules", "/dist/", ".original.md", "agent-evals/")):
        continue
    try:
        for line in p.read_text().splitlines():
            if line != line.rstrip():
                n += 1
                break
    except Exception:
        pass
print(n)
' "$BUDGET_DIR" 2>/dev/null || echo 0)
if [ "$trailing_count" = "0" ]; then
  echo "  PASS  no trailing whitespace in .md files"
  PASS=$((PASS + 1))
else
  echo "  FAIL  $trailing_count .md files have trailing whitespace"
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: trailing whitespace"
fi

# -- Test B: hook output size ---------------------------------------

fixture_clean='{"session_id":"budget-test","hook_event_name":"PostToolUse","tool_name":"Edit","tool_input":{"file_path":"/tmp/budget-test-clean.tsx","old_string":"x","new_string":"const x: number = 2;"}}'
echo "const x: number = 2;" > /tmp/budget-test-clean.tsx 2>/dev/null

# Pick a representative hook that should be silent on clean input
clean_hook="$BUDGET_DIR/.claude/hooks/ts-no-escape-hatches-check.sh"
if [ -x "$clean_hook" ]; then
  out=$(echo "$fixture_clean" | "$clean_hook" 2>&1 || true)
  bytes=${#out}
  if [ "$bytes" -lt 100 ]; then
    echo "  PASS  ts-no-escape-hatches-check silent-pass under 100 bytes ($bytes)"
    PASS=$((PASS + 1))
  else
    echo "  FAIL  ts-no-escape-hatches-check silent-pass emitted $bytes bytes (cap: 100)"
    FAIL=$((FAIL + 1))
    ERRORS="$ERRORS\n  FAIL: ts-no-escape-hatches-check silent-pass too loud"
  fi
fi

# -- Test C: test-run reporter output -------------------------------

# Custom reporters exist
if [ -f "$BUDGET_DIR/shared/reporters/vitest-llm-reporter.ts" ]; then
  echo "  PASS  shared/reporters/vitest-llm-reporter.ts exists"
  PASS=$((PASS + 1))
else
  echo "  FAIL  shared/reporters/vitest-llm-reporter.ts missing"
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: vitest reporter missing"
fi

if [ -f "$BUDGET_DIR/shared/reporters/playwright-llm-reporter.ts" ]; then
  echo "  PASS  shared/reporters/playwright-llm-reporter.ts exists"
  PASS=$((PASS + 1))
else
  echo "  FAIL  shared/reporters/playwright-llm-reporter.ts missing"
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: playwright reporter missing"
fi

# Reporters must be under 120 LOC each (complexity budget)
vitest_reporter_lines=$(wc -l < "$BUDGET_DIR/shared/reporters/vitest-llm-reporter.ts" 2>/dev/null | tr -d ' ')
if [ "${vitest_reporter_lines:-0}" -gt 0 ] && [ "$vitest_reporter_lines" -lt 120 ]; then
  echo "  PASS  vitest reporter under 120 LOC ($vitest_reporter_lines)"
  PASS=$((PASS + 1))
else
  echo "  FAIL  vitest reporter at $vitest_reporter_lines LOC (cap: 120)"
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: vitest reporter too complex"
fi

pw_reporter_lines=$(wc -l < "$BUDGET_DIR/shared/reporters/playwright-llm-reporter.ts" 2>/dev/null | tr -d ' ')
if [ "${pw_reporter_lines:-0}" -gt 0 ] && [ "$pw_reporter_lines" -lt 120 ]; then
  echo "  PASS  playwright reporter under 120 LOC ($pw_reporter_lines)"
  PASS=$((PASS + 1))
else
  echo "  FAIL  playwright reporter at $pw_reporter_lines LOC (cap: 120)"
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: playwright reporter too complex"
fi

# -- Test D: config drift -------------------------------------------

# llm-test-flags.sh must nudge for in-house reporters
if grep -q 'vitest-llm-reporter' "$BUDGET_DIR/.claude/hooks/llm-test-flags.sh" 2>/dev/null; then
  echo "  PASS  llm-test-flags.sh references vitest-llm-reporter"
  PASS=$((PASS + 1))
else
  echo "  FAIL  llm-test-flags.sh missing vitest-llm-reporter nudge"
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: llm-test-flags missing vitest nudge"
fi

if grep -q 'playwright-llm-reporter' "$BUDGET_DIR/.claude/hooks/llm-test-flags.sh" 2>/dev/null; then
  echo "  PASS  llm-test-flags.sh references playwright-llm-reporter"
  PASS=$((PASS + 1))
else
  echo "  FAIL  llm-test-flags.sh missing playwright-llm-reporter nudge"
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: llm-test-flags missing playwright nudge"
fi

# The byte cap and full-output pointer are verified by executing the hook in
# scripts/post-tool-hooks.test.ts (bun run test). That suite checks UTF-8 byte
# budgets and reads the actual backup; source-token/directory-name scans do not.

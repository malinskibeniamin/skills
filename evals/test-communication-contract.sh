#!/bin/bash

# Public prompt-contract and routing checks, not evidence of model compliance.
CONTRACT="$REPO_ROOT/shared/communication.md"
run_file_eval "$CONTRACT" "shared reader-attention contract exists"

for entry in CLAUDE.md AGENTS.md shared/intent-map.md shared/TSTACK.md pr/SKILL.md review/SKILL.md grilling/SKILL.md development-lifecycle/SKILL.md efficient-frontier/SKILL.md; do
  run_content_eval "$REPO_ROOT/$entry" 'communication\.md' \
    "$entry routes relevant communication or tool choice to the shared contract"
done

run_content_eval "$CONTRACT" '120 words' "first read has a bounded reader budget"
run_content_eval "$CONTRACT" '200 words' "long communication has an explicit structure trigger"
run_content_eval "$CONTRACT" '[*][*]What / why:[*][*]' "brief explains why the change matters"
run_content_eval "$CONTRACT" '[*][*]Risk:[*][*]' "brief retains consequential risks"
run_content_eval "$CONTRACT" '[*][*]Ask:[*][*]' "brief names the requested reader action"
run_content_eval "$CONTRACT" 'count.*(tool|script|wc)|wc.*count' \
  "requested word limits are checked mechanically"
run_content_eval "$CONTRACT" 'author.*(intent|meaning)|meaning.*author' \
  "editing preserves the author's intent rather than just polishing"
run_content_eval "$CONTRACT" 'endorsement|sign-off' \
  "AI cannot invent human endorsement"
run_content_eval "$CONTRACT" 'unverified|inference' \
  "unsupported conclusions stay visibly qualified"
run_content_eval "$CONTRACT" 'observ.*evidence|evidence.*observ' \
  "claims trace to observations rather than private reasoning"
run_content_eval "$CONTRACT" 'propos.*(shipped|implemented)|shipped.*propos' \
  "RFCs distinguish proposals from shipped decisions"
run_content_eval "$CONTRACT" 'reply|feedback' \
  "feedback receives a substantive response instead of a paraphrase"
run_content_eval "$CONTRACT" 'AI excerpt|AI-generated excerpt' \
  "unendorsed model material is labeled as an excerpt"
run_content_eval "$CONTRACT" 'deterministic.*(script|CLI)|(script|CLI).*deterministic' \
  "repeatable work favors deterministic execution"
run_content_eval "$CONTRACT" 'latency|concurrency' \
  "agent concurrency is not the default answer to latency"
run_content_eval "$CONTRACT" 'schema|safety' \
  "brevity preserves owning output schemas and safety evidence"

# The PR prompt is the public artifact here, not proof of model compliance.
PR_CONTRACT="$REPO_ROOT/pr/SKILL.md"
run_content_eval "$CONTRACT" 'one sentence.*entire change.*why it matters' \
  "every PR gives the whole change and its purpose in one sentence"
run_content_eval "$CONTRACT" '10 seconds' \
  "the PR opening has a ten-second first-read budget"
run_content_eval "$CONTRACT" 'routine review/testing/risk detail stays inside' \
  "PR supporting prose has a compact default instead of a section inventory"
run_content_eval "$CONTRACT" 'collapsed agent-generated description' \
  "long required receipts stay available outside the main read"

# Public prompts: canonical scaffold, publication routing and GitHub front door.
# Follow supporting prose through its required reference instead of duplicating it.
if python3 - "$PR_CONTRACT" "$REPO_ROOT/commit-push-pr/REFERENCE.md" "$REPO_ROOT/.github/pull_request_template.md" <<'PY_CHECK'
import re
import sys
from pathlib import Path

canonical, publication, github = [Path(path).read_text() for path in sys.argv[1:]]
body = canonical.split("```markdown\n", 1)[1].split("\n```", 1)[0].strip()
preview, summary_and_detail = body.split("\n\n", 1)
assert preview.startswith("**Deploy preview (<app/provider>):** ")
assert "verified deep link" in preview and "labeled fallback" in preview
assert "state/reason" in preview and "omit when inapplicable" in preview

def validate_opening(prompt, preview_applies):
    sections = prompt.split("\n\n")
    if preview_applies:
        assert sections.pop(0) == preview
    opening = sections[0]
    assert "\n" not in opening and "human-authored line about the change and why" in opening
    assert "explicitly labeled agent draft" in opening
    assert not any(section.startswith("**Deploy preview") for section in sections)

validate_opening(body, preview_applies=True)
validate_opening(summary_and_detail, preview_applies=False)
for bad, preview_applies in (
    (summary_and_detail, True),  # Missing an applicable preview.
    (body, False),  # Empty preview slot when no preview applies.
    (summary_and_detail.replace("\n\n", "\n\n" + preview + "\n\n", 1), True),
):
    try:
        validate_opening(bad, preview_applies)
    except AssertionError:
        continue
    raise AssertionError("PR opening guard accepted a known-bad control")
assert "../pr/SKILL.md#body-template" in publication
assert (
    github.index("../pr/SKILL.md#deploy-previews")
    < github.index("One line: what changes and why")
    < github.index("| Before | After |")
)
assert github.index("Draft or ready") < github.index("| Before | After |")
def validate(prompt):
    visible = re.sub(r"<!--.*?-->", "", prompt, flags=re.S)
    assert visible.count("<details>") == visible.count("</details>") == 1
    before, detail = visible.split("<details>", 1)
    assert "| Before | After |" in before
    if "human-authored line" in before:
        assert before.index("human-authored line") < before.index("![](<hosted-recording-url>)") < before.index("| Before | After |")
    assert "<summary>Agent-generated description</summary>" in detail
    assert "UI packaging:" in visible
    assert 1 <= sum(line.startswith("- ") for line in detail.splitlines()) <= 3
    assert not any(line.startswith("- ") for line in before.splitlines())
    assert not any(line.startswith("#") for line in visible.splitlines())

for prompt in (body, github):
    validate(prompt)

# Known-bad public prompt controls must fail without weakening main's packaging rules.
for bad in (
    body.replace("<details>", "<details>\n| Before | After |", 1).replace("| Before | After |", "", 1),
    body.replace("UI packaging:", "Missing packaging:", 1),
    body.replace("![](<hosted-recording-url>)", "", 1),
    body.replace("<details>", "- escaped receipt\n\n<details>", 1),
    body + "\n<details>duplicate receipt</details>",
):
    try:
        validate(bad)
    except (AssertionError, ValueError):
        continue
    raise AssertionError("PR template guard accepted a known-bad control")
assert "SUMMARY-VIEWS.md#supporting-description" in canonical
preview_reference = Path(sys.argv[1]).with_name("SUMMARY-VIEWS.md")
assert "SUMMARY-VIEWS.md#deploy-preview-entry-points" in canonical
assert "## Deploy preview entry points" in preview_reference.read_text().splitlines()
PY_CHECK
then
  echo '  PASS  PR templates keep applicable previews first, then human intent, UI evidence and collapsed agent detail'
  PASS=$((PASS + 1))
else
  echo '  FAIL  a PR template buries the opening or expands into a wall of text'
  FAIL=$((FAIL + 1))
  ERRORS="$ERRORS\n  FAIL: PR opening sentence placement"
fi

PR_DESCRIPTION="$REPO_ROOT/pr/SUMMARY-VIEWS.md"
run_content_eval "$PR_DESCRIPTION" 'scope, contracts, verification, or rollout risk' \
  "PR decision context is limited to consequential departures"
run_content_eval "$PR_DESCRIPTION" 'prior choice -> new evidence -> current choice -> review consequence' \
  "PR guidance carries decision changes from existing records to review"
run_content_eval "$PR_DESCRIPTION" 'self-contained.*empty.*never invent' \
  "PR rationale stands alone without empty or invented history"
run_content_eval "$PR_DESCRIPTION" 'authorized, redacted.*accessible to reviewers' \
  "optional session context preserves authorization and reviewer access"
run_content_eval "$PR_DESCRIPTION" 'otherwise give safe standalone rationale' \
  "unavailable session context has a safe prose fallback"
run_content_eval "$PR_DESCRIPTION" 'neither correctness nor diligence' \
  "session activity is not a quality certificate"
run_content_eval "$PR_DESCRIPTION" 'current diff and execution evidence' \
  "session claims remain subject to current implementation evidence"

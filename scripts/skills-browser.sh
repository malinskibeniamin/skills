#!/bin/bash
set -euo pipefail

# Interactive verification only; Playwright Test still owns CI.
# See dogfood/SKILL.md#browser-and-data-tasks; user/host browser policy wins.
#
# Use a task-owned session, never a human-owned browser/profile. Examples:
#   scripts/skills-browser.sh --session <task> open https://app.example.com
#   scripts/skills-browser.sh --session <task> click @e5
#   scripts/skills-browser.sh --session <task> wait --text "Saved"
#   scripts/skills-browser.sh --session <task> screenshot --annotate /tmp/s.png
#   scripts/skills-browser.sh --session <task> close
#
# Missing CLI exits 127; callers must not count it as passing verification.

if ! command -v agent-browser >/dev/null 2>&1; then
  cat >&2 <<'EOF'
agent-browser not installed. Choose one:

  brew install agent-browser
  cargo install agent-browser
  npm install -g agent-browser

For browser capture/UI: agent-browser install  # Downloads Chrome.

Browser verification BLOCKED until the permitted tool is available; no checks ran.
EOF
  exit 127
fi

# Let the CLI select observable commands without injecting flags into argv.
# Set AGENT_BROWSER_OBSERVE=0 for sensitive flows or --observe=false for one action.
export AGENT_BROWSER_OBSERVE="${AGENT_BROWSER_OBSERVE-1}"
exec agent-browser "$@"

#!/bin/bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
codex_bin="${CODEX_BIN:-$(command -v codex 2>/dev/null || true)}"
test_root="$(mktemp -d "${TMPDIR:-/tmp}/frontend-skills-codex-install.XXXXXX")"
marketplace_root="$test_root/local marketplace"
test_home="$test_root/user home"
codex_home="$test_root/codex home"

cleanup() {
  if [ -d "$test_root" ] &&
    [[ "$(basename "$test_root")" == frontend-skills-codex-install.* ]]; then
    rm -rf -- "$test_root"
  fi
}
trap cleanup EXIT

fail() {
  printf 'error: %s\n' "$1" >&2
  exit 1
}

run_codex() {
  HOME="$test_home" CODEX_HOME="$codex_home" "$codex_bin" "$@"
}

[ -n "$codex_bin" ] || fail "Codex CLI not found"
command -v jq >/dev/null 2>&1 || fail "jq is required"
command -v bun >/dev/null 2>&1 || fail "Bun is required"

mkdir -p "$marketplace_root" "$test_home" "$codex_home"

# Exercise tracked and unignored worktree files without copying private/runtime
# state from .gitignore entries such as .context, .env files, and node_modules.
(
  cd "$repo_root"
  git ls-files --cached --others --exclude-standard -z |
    tar --null -T - -cf -
) | (
  cd "$marketplace_root"
  tar -xf -
)

marketplace_root="$(cd -P "$marketplace_root" && pwd)"
manifest="$marketplace_root/.codex-plugin/plugin.json"
expected_name="$(jq -er '.name | select(type == "string" and length > 0)' "$manifest")"
expected_version="$(jq -er '.version | select(type == "string" and length > 0)' "$manifest")"
marketplace_name="$(jq -er '.name | select(type == "string" and length > 0)' "$marketplace_root/.agents/plugins/marketplace.json")"
plugin_id="$expected_name@$marketplace_name"

add_result="$test_root/marketplace-add.json"
available_result="$test_root/plugin-available.json"
install_result="$test_root/plugin-install.json"
reinstall_result="$test_root/plugin-reinstall.json"
list_result="$test_root/plugin-list.json"

run_codex plugin marketplace add "$marketplace_root" --json >"$add_result"
jq -e \
  --arg marketplace "$marketplace_name" \
  --arg root "$marketplace_root" \
  '.marketplaceName == $marketplace and
   .installedRoot == $root and
   .alreadyAdded == false' \
  "$add_result" >/dev/null ||
  fail "Codex did not add the isolated local marketplace"

run_codex plugin list --available --json >"$available_result"
jq -e \
  --arg id "$plugin_id" \
  --arg version "$expected_version" \
  'any(.available[]; .pluginId == $id and .version == $version and .installed == false)' \
  "$available_result" >/dev/null ||
  fail "frontend-skills is not discoverable from the local marketplace"

run_codex plugin add "$plugin_id" --json >"$install_result"
jq -e \
  --arg id "$plugin_id" \
  --arg version "$expected_version" \
  '.pluginId == $id and
   .version == $version and
   (.installedPath | type == "string" and length > 0)' \
  "$install_result" >/dev/null ||
  fail "Codex returned invalid plugin installation metadata"

installed_path="$(jq -er '.installedPath' "$install_result")"
[ -d "$installed_path" ] || fail "Codex plugin cache directory is missing"
installed_path="$(cd -P "$installed_path" && pwd)"
cache_root="$(cd -P "$codex_home/plugins/cache" && pwd)"
case "$installed_path/" in
  "$cache_root"/*) ;;
  *) fail "Codex installed the plugin outside the isolated cache" ;;
esac

installed_manifest="$installed_path/.codex-plugin/plugin.json"
jq -e \
  --arg name "$expected_name" \
  --arg version "$expected_version" \
  '.name == $name and .version == $version' \
  "$installed_manifest" >/dev/null ||
  fail "installed plugin manifest does not match the marketplace entry"

expected_skill_count="$(
  find "$marketplace_root/codex-skills" -mindepth 2 -maxdepth 2 -name SKILL.md |
    wc -l |
    tr -d ' '
)"
installed_skill_count="$(
  find "$installed_path/codex-skills" -mindepth 2 -maxdepth 2 -name SKILL.md |
    wc -l |
    tr -d ' '
)"
[ "$expected_skill_count" -gt 0 ] || fail "source plugin exposes no Codex skills"
[ "$installed_skill_count" -eq "$expected_skill_count" ] ||
  fail "installed Codex skill count does not match the source"

# Check the whole installed catalog, including automatic owners and manual adapters.
# skills/list verifies discovery, not implicit invocation; the catalog check below
# validates invocation policy against canonical frontmatter.
HOME="$test_home" CODEX_HOME="$codex_home" python3 - "$codex_bin" "$test_root" "$plugin_id" "$installed_path" <<'PYTHON'
import json
import signal
import subprocess
import sys
from pathlib import Path

codex, cwd, plugin_id, installed = sys.argv[1:]


def timeout(*_):
    raise TimeoutError("Codex app server did not return native skill discovery")


signal.signal(signal.SIGALRM, timeout)
signal.alarm(30)
server = subprocess.Popen([codex, "app-server"], stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True)
try:
    def send(method, **fields):
        server.stdin.write(json.dumps({"method": method, **fields}) + "\n")
        server.stdin.flush()

    send("initialize", id=1, params={"clientInfo": {"name": "skills-install-smoke", "version": "1.0"}})
    for line in server.stdout:
        message = json.loads(line)
        if message.get("id") == 1 and "result" in message:
            send("initialized")
            send("skills/list", id=2, params={"cwds": [cwd], "forceReload": True})
        elif message.get("id") in (1, 2):
            enabled = {
                (skill["name"], Path(skill["path"]).resolve())
                for group in message.get("result", {}).get("data", [])
                for skill in group["skills"]
                if skill.get("pluginId") == plugin_id and skill["enabled"] and skill["description"]
            }
            catalog = Path(installed) / "codex-skills"
            names = {path.parent.name for path in catalog.glob("*/SKILL.md")}
            # A missing adapter must not disappear from the expected set with its file.
            tstack = json.loads((Path(installed) / "vendor/tstack.lock.json").read_text())
            names.update(skill["name"] for skill in tstack["skills"])
            for name in sorted(names):
                expected = catalog / name / "SKILL.md"
                if (f"frontend-skills:{name}", expected) not in enabled:
                    sys.exit(f"Codex native discovery did not expose the installed {name} skill")
            print(f"Codex native discovery: {len(names)} installed skills")
            break
    else:
        sys.exit("Codex app server closed before native skill discovery completed")
finally:
    server.kill()
    server.wait()
PYTHON

# Check upstream bytes and every proxy dependency inside the actual plugin cache.
[ -x "$installed_path/scripts/harness-lean.sh" ] || fail "Installed Lean provisioner is missing"
python3 "$installed_path/scripts/refresh-skill-upstreams.py" --check-routes
python3 "$installed_path/scripts/vendor-poteto.py" --check-routing
python3 "$installed_path/scripts/vendor-t3code-skills.py" --check
python3 "$installed_path/scripts/vendor-tstack.py" --check
python3 "$installed_path/evals/test-tstack-routing.py" \
  NativeRoutes.test_installed_routes NativeRoutes.test_session_restoration_routes_only_existing_work
python3 "$installed_path/scripts/vendor-emil.py" --check
bash "$installed_path/evals/run.sh" emil-workflow-routing
python3 "$installed_path/scripts/vendor-jakubkrehel.py" --check
python3 "$installed_path/scripts/vendor-mattpocock.py" --check
bash "$installed_path/evals/run.sh" stack-diagram-vendored-skills
bash "$installed_path/evals/run.sh" matt-refresh
bash "$installed_path/evals/run.sh" jakubkrehel-vendored-skills
python3 "$installed_path/scripts/vendor-poteto.py" --model-rule >"$test_root/pstack-models.mdc"
bash "$installed_path/scripts/generate-skill-catalog.sh" --check
python3 "$installed_path/evals/test-agent-browser-vendoring.py" AgentBrowserVendoring.test_official_modern_web_guidance_payload
bash "$installed_path/evals/run.sh" security-audit-vendored-skill

for skill in development-lifecycle tdd review viewport-audit ui-research prototype research; do
  [ -f "$installed_path/codex-skills/$skill/SKILL.md" ] ||
    fail "installed plugin is missing the $skill skill"
  [ -f "$installed_path/codex-skills/$skill/agents/openai.yaml" ] ||
    fail "installed plugin is missing $skill interface metadata"
done

hooks_path="$(jq -er '.hooks | select(type == "string" and length > 0)' "$installed_manifest")"
hooks_path="${hooks_path#./}"
hooks_manifest="$installed_path/$hooks_path"
[ -f "$hooks_manifest" ] || fail "installed Codex hooks manifest is missing"

hook_scripts="$(
  jq -r '.. | .command? // empty' "$hooks_manifest" |
    sed -n 's#.*\.claude/hooks/\([^"]*\.sh\).*#\1#p' |
    sort -u
)"
[ -n "$hook_scripts" ] || fail "installed Codex hooks manifest has no commands"
while IFS= read -r hook_script; do
  [ -x "$installed_path/.claude/hooks/$hook_script" ] ||
    fail "installed hook is missing or not executable: $hook_script"
done <<EOF
$hook_scripts
EOF
[ -f "$installed_path/shared/hook-lib.sh" ] ||
  fail "installed hooks are missing their shared library"
# Reviewer definitions are guidance in both bundles, not automatic native dispatch.
while IFS= read -r agent_path; do
  [ -f "$installed_path/$agent_path" ] || fail "installed reviewer definition is missing: $agent_path"
done < <(jq -r '.agents[]' "$installed_path/.claude-plugin/plugin.json")
[ -f "$installed_path/agents/references/specialist-review.md" ] ||
  fail "installed reviewers are missing their shared contract"

[ -f "$installed_path/agents/references/findings-schema.jq" ] ||
  fail "installed reviewer hooks are missing their validation contract"

# Reinstalling the same marketplace version must be safe and must not create a
# duplicate installed entry.
run_codex plugin add "$plugin_id" --json >"$reinstall_result"
jq -e \
  --arg id "$plugin_id" \
  --arg version "$expected_version" \
  --arg path "$installed_path" \
  '.pluginId == $id and .version == $version and .installedPath == $path' \
  "$reinstall_result" >/dev/null ||
  fail "reinstalling the same plugin version changed its identity or cache path"

run_codex plugin list --json >"$list_result"
jq -e \
  --arg id "$plugin_id" \
  --arg version "$expected_version" \
  '[.installed[] |
    select(.pluginId == $id and
      .version == $version and
      .installed == true and
      .enabled == true)] |
   length == 1' \
  "$list_result" >/dev/null ||
  fail "Codex did not retain exactly one enabled frontend-skills installation"

# Validate the installed helper's output with the native parser, not a mock.
# This config belongs to the disposable test home, never the user's Codex home.
bun "$installed_path/scripts/codex-presets.ts" >>"$codex_home/config.toml"
run_codex app-server --strict-config --print-startup-config >"$test_root/startup-config.json"
jq -e '.appServerVersion | type == "string" and length > 0' \
  "$test_root/startup-config.json" >/dev/null ||
  fail "Codex did not accept the exported presets"

printf 'Codex plugin installation test passed: %s (%s skills)\n' \
  "$plugin_id version $expected_version" \
  "$installed_skill_count"

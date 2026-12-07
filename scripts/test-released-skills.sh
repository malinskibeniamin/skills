#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd -P)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/repo/scripts" "$tmp/workspace"
profiles="$tmp/t3/userdata/providers/antigravity"
profile="$profiles/$(printf '%064d' 1)"
profile_plugin="$profile/config/plugins/frontend-skills"
mkdir -p "$profile/config/plugins/unrelated" "$profile/antigravity-acp"
printf '%s\n' '{"plugins":{"unrelated":{"enabled":true}}}' >"$profile/config/config.json"
printf '%s\n' untouched >"$profile/config/plugins/unrelated/custom"
printf '%s\n' untouched >"$profile/antigravity-acp/session"
export SKILLS_RELEASE_HOME="$tmp/state"
export TEST_RELEASE_TAG="$tmp/latest" TEST_CALLS="$tmp/calls" TEST_LEAN="$tmp/lean-calls"
export GIT_CONFIG_COUNT=1
export GIT_CONFIG_KEY_0="url.file://$tmp/repo.insteadOf"
export GIT_CONFIG_VALUE_0=https://github.com/malinskibeniamin/skills.git
export PATH="$tmp/bin:$PATH"
cat >"$tmp/bin/gh" <<'EOF'
#!/bin/sh
[ "$1 $2" = "release view" ] || exit 9
cat "$TEST_RELEASE_TAG"
EOF
cat >"$tmp/bin/agy" <<'EOF'
#!/bin/bash
set -eu
case "$1 $2" in
  "plugin validate") test -f "$3/plugin.json" ;;
  "plugin install") jq -er .version "$3/plugin.json" >> "$TEST_CALLS" ;;
  *) exit 9 ;;
esac
EOF
chmod +x "$tmp/bin/gh" "$tmp/bin/agy"
cat >"$tmp/repo/scripts/build-antigravity-plugin.py" <<'PY'
import pathlib, shutil, sys
out = pathlib.Path(sys.argv[1])
out.mkdir()
shutil.copy(pathlib.Path(__file__).resolve().parents[1] / "skill-manifest.json", out / "plugin.json")
PY
git -C "$tmp/repo" init -q
git -C "$tmp/repo" config user.name Fixture
git -C "$tmp/repo" config user.email fixture@example.test
new_release() {
  printf '{"version":"%s"}\n' "$1" >"$tmp/repo/skill-manifest.json"
  git -C "$tmp/repo" add .
  git -C "$tmp/repo" commit -qm "$1"
  git -C "$tmp/repo" tag -a "v$1" -m "$1"
  printf 'v%s\n' "$1" >"$TEST_RELEASE_TAG"
}
update() {
  bash "$root/scripts/update-released-skills.sh" --antigravity --antigravity-workspace "$tmp/workspace" \
    --antigravity-t3-profile "$profile"
}
new_release 4.45.1
update
test "$(jq -r .version "$profile_plugin/plugin.json")" = 4.45.1
update
test "$(cat "$TEST_CALLS")" = "4.45.1"
cat >"$tmp/repo/scripts/harness-lean.sh" <<'EOF'
#!/bin/bash
set -eu
test "$1" = install
printf 'install\n' >> "$TEST_LEAN"
EOF
new_release 4.45.2
bash "$root/scripts/update-released-skills.sh"
test ! -e "$TEST_LEAN"
bash "$root/scripts/update-released-skills.sh" --lean
test "$(cat "$TEST_LEAN")" = install
bash "$root/scripts/update-released-skills.sh" --antigravity --without-lean
test "$(cat "$TEST_LEAN")" = install
update
test "$(wc -l <"$TEST_LEAN" | tr -d ' ')" = 2
test "$(tail -1 "$TEST_CALLS")" = "4.45.2"
test "$(jq -r .version "$tmp/workspace/.agents/plugins/frontend-skills/plugin.json")" = "4.45.2"
test "$(jq -r .version "$profile_plugin/plugin.json")" = 4.45.2
test "$(cat "$profile_plugin/.release-ref")" = "$(git -C "$tmp/repo" rev-parse HEAD)"
test "$(cat "$profile/config/config.json")" = '{"plugins":{"unrelated":{"enabled":true}}}'
test "$(cat "$profile/config/plugins/unrelated/custom")" = untouched
test "$(cat "$profile/antigravity-acp/session")" = untouched
test "$(wc -l <"$TEST_CALLS" | tr -d ' ')" = 2
mkdir -p "$tmp/unmanaged/.agents/plugins/frontend-skills"
printf '%s\n' untouched >"$tmp/unmanaged/.agents/plugins/frontend-skills/custom"
if bash "$root/scripts/update-released-skills.sh" --antigravity-workspace "$tmp/unmanaged"; then
  echo "Replaced an unmanaged bundle" >&2; exit 1
fi
test "$(cat "$tmp/unmanaged/.agents/plugins/frontend-skills/custom")" = untouched
refuse_profile_update() {
  if bash "$root/scripts/update-released-skills.sh" --antigravity-t3-profile "$1" --without-lean; then
    echo "Updated an unsafe T3 profile destination: $1" >&2; exit 1
  fi
}
unmanaged="$profiles/$(printf '%064d' 2)"
mkdir -p "$unmanaged/config/plugins/frontend-skills"
printf '%s\n' untouched >"$unmanaged/config/plugins/frontend-skills/custom"
refuse_profile_update "$unmanaged"
test "$(cat "$unmanaged/config/plugins/frontend-skills/custom")" = untouched
linked="$profiles/$(printf '%064d' 3)"
mkdir -p "$linked/config" "$tmp/external-plugins"
ln -s "$tmp/external-plugins" "$linked/config/plugins"
refuse_profile_update "$linked"
test ! -e "$tmp/external-plugins/frontend-skills"
disabled="$profiles/$(printf '%064d' 4)"
mkdir -p "$disabled/config"
printf '%s\n' '{"plugins":{"frontend-skills":{"enabled":false}}}' >"$disabled/config/config.json"
refuse_profile_update "$disabled"
test ! -e "$disabled/config/plugins/frontend-skills"
# A moved tag or downgrade must not touch a client or replace its bundle.
git -C "$tmp/repo" tag -f v4.45.2 HEAD^
if update; then echo "Accepted a moved tag" >&2; exit 1; fi
printf 'v4.45.1\n' >"$TEST_RELEASE_TAG"
if update; then echo "Accepted a downgrade" >&2; exit 1; fi
test "$(wc -l <"$TEST_CALLS" | tr -d ' ')" = 2
echo "PASS: released updates, T3 profile isolation, Lean preload/opt-out, repeat no-op, moved-tag and downgrade rejection"
bash "$root/scripts/test-lean-toolchain.sh"

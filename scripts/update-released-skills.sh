#!/bin/bash
# Stage a published release once, then refresh explicitly opted-in clients.
set -euo pipefail
umask 077
repo=malinskibeniamin/skills
remote="https://github.com/$repo.git"
state="${SKILLS_RELEASE_HOME:-$HOME/.local/state/frontend-skills-release}"
codex=false claude=false agy=false lean=false without_lean=false
workspaces=() t3_profiles=()
case "$state" in /*) ;; *) echo "SKILLS_RELEASE_HOME must be absolute" >&2; exit 2;; esac
while [ "$#" -gt 0 ]; do
  case "$1" in
    --codex) codex=true ;;
    --claude) claude=true ;;
    --antigravity) agy=true ;;
    --lean) lean=true ;;
    --without-lean) without_lean=true ;;
    --antigravity-workspace)
      [ "$#" -ge 2 ] && [[ "$2" = /* ]] && [ -d "$2" ] ||
        { echo "An existing absolute Antigravity workspace is required" >&2; exit 2; }
      workspaces+=("$(cd "$2" && pwd -P)")
      shift ;;
    --antigravity-t3-profile)
      [ "$#" -ge 2 ] && [[ "$2" = /* ]] && [ -d "$2" ] ||
        { echo "An existing absolute T3 Antigravity profile is required" >&2; exit 2; }
      profile="$(cd "$2" && pwd -P)"
      [[ "$profile" =~ /providers/antigravity/[0-9a-f]{64}$ && -d "$profile/config" ]] ||
        { echo "Not a T3 Antigravity profile: $profile" >&2; exit 2; }
      t3_profiles+=("$profile")
      shift ;;

    *) printf 'Usage: %s [--codex] [--claude] [--antigravity] [--lean | --without-lean]\n' "$0" >&2
       echo '  [--antigravity-workspace /project] [--antigravity-t3-profile /profile]' >&2; exit 2 ;;
  esac
  shift
done
if "$lean" && "$without_lean"; then
  echo "Use either --lean or --without-lean, not both" >&2; exit 2
fi
mkdir -p "$state"
state="$(cd "$state" && pwd -P)"
checkout="$state/source"
lock="$state/update.lock"
mkdir "$lock" || { echo "Skills update already running or lock needs inspection: $lock" >&2; exit 1; }
trap 'rmdir "$lock"' EXIT
tag="$(gh release view --repo "$repo" --json tagName,isDraft,isPrerelease \
  --jq 'select(.isDraft == false and .isPrerelease == false) | .tagName')"
[[ "$tag" =~ ^v(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$ ]] || {
  echo "No stable published skills release" >&2; exit 1;
}
if [ ! -e "$checkout" ]; then
  git clone --branch "$tag" --depth=1 --no-tags --filter=blob:none "$remote" "$checkout"
  git -C "$checkout" fetch --no-tags --depth=1 origin "refs/tags/$tag:refs/tags/$tag"
fi
[ ! -L "$checkout" ] && [ -d "$checkout/.git" ] &&
  [ "$(git -C "$checkout" config --get remote.origin.url)" = "$remote" ] &&
  [ -z "$(git -C "$checkout" status --porcelain)" ] || {
    echo "Refusing to update a modified or unmanaged checkout: $checkout" >&2; exit 1;
  }
if ! git -C "$checkout" show-ref --verify --quiet "refs/tags/$tag"; then
  git -C "$checkout" fetch --no-tags --depth=1 origin "refs/tags/$tag:refs/tags/$tag"
fi
sha="$(git -C "$checkout" rev-parse "refs/tags/$tag^{commit}")"
remote_refs="$(git ls-remote "$remote" "refs/tags/$tag" "refs/tags/$tag^{}")"
remote_sha="$(awk -v tag="refs/tags/$tag" '$2==tag {direct=$1} $2==tag "^{}" {peeled=$1} END {print peeled ? peeled : direct}' <<<"$remote_refs")"
[ "$sha" = "$remote_sha" ] || { echo "Release tag moved; refusing to update" >&2; exit 1; }
git -C "$checkout" show "$sha:skill-manifest.json" |
  jq -e --arg version "${tag#v}" '.version == $version' >/dev/null
if [ "$(git -C "$checkout" rev-parse HEAD)" != "$sha" ]; then
  current="$(jq -er .version "$checkout/skill-manifest.json")"
  python3 - "$current" "${tag#v}" <<'PYTHON'
import sys
old, new = (tuple(map(int, v.split("."))) for v in sys.argv[1:])
if new <= old:
    raise SystemExit("Release version did not advance; refusing to replace the staged version")
PYTHON
  git -C "$checkout" checkout --detach "$sha"
fi
cd "$state" # no project-scoped installs or startup settings
version="${tag#v}"
echo "Verified $tag ($sha); marketplace root: $checkout"

update_codex() {
  codex plugin marketplace list --json |
    jq -e --arg root "$checkout" 'any(.marketplaces[]; .name == "skills" and .root == $root and .marketplaceSource.sourceType == "local")' >/dev/null ||
    { echo "Codex: register the release checkout as the skills marketplace first" >&2; return 1; }
  local installed
  installed="$(codex plugin list --json)" || return 1
  jq -e 'any(.installed[]; .pluginId == "frontend-skills@skills" and .enabled)' <<<"$installed" >/dev/null ||
    { echo "Codex: an enabled user install is required" >&2; return 1; }
  if ! jq -e --arg v "$version" 'any(.installed[]; .pluginId == "frontend-skills@skills" and .enabled and .version == $v)' <<<"$installed" >/dev/null; then
    codex plugin add frontend-skills@skills --json |
      jq -e --arg v "$version" '.pluginId == "frontend-skills@skills" and .version == $v' >/dev/null || return 1
    echo "Codex: installed $tag; restart to reload"
  fi
}

update_claude() {
  if ! jq -e '.plugins[] | select(.name == "frontend-skills") | .source == "./"' "$checkout/.claude-plugin/marketplace.json" >/dev/null; then
    echo "Claude: this release does not provide a release-local plugin source" >&2
    return 1
  fi
  claude plugin marketplace list --json |
    jq -e --arg root "$checkout" 'any(.[]; .name == "skills" and .source == "directory" and .path == $root)' >/dev/null ||
    { echo "Claude: register the release checkout as the user skills marketplace first" >&2; return 1; }
  local installed
  installed="$(claude plugin list --json)" || return 1
  jq -e 'any(.[]; .id == "frontend-skills@skills" and .scope == "user" and .enabled)' <<<"$installed" >/dev/null ||
    { echo "Claude: an enabled user install is required" >&2; return 1; }
  if ! jq -e --arg v "$version" 'any(.[]; .id == "frontend-skills@skills" and .scope == "user" and .enabled and .version == $v)' <<<"$installed" >/dev/null; then
    claude plugin update frontend-skills@skills --scope user || return 1
    claude plugin list --json |
      jq -e --arg v "$version" 'any(.[]; .id == "frontend-skills@skills" and .scope == "user" and .enabled and .version == $v)' >/dev/null || return 1
    echo "Claude: installed $tag; reload plugins"
  fi
}

update_antigravity() (
  # The standalone CLI does not install into T3's isolated ACP profile.
  local bundle receipt
  receipt="$state/antigravity-release"
  if [ -f "$receipt" ] && [ "$(cat "$receipt")" = "$sha" ]; then return 0; fi
  [ -f "$checkout/scripts/build-antigravity-plugin.py" ] ||
    { echo "Antigravity: $tag predates the bundle builder" >&2; return 1; }
  bundle="$(mktemp -d "$state/antigravity.XXXXXX")" || return 1
  trap 'rm -rf "$bundle"' EXIT
  python3 "$checkout/scripts/build-antigravity-plugin.py" "$bundle/frontend-skills" || return 1
  agy plugin validate "$bundle/frontend-skills" || return 1
  agy plugin install "$bundle/frontend-skills" || return 1
  printf '%s\n' "$sha" > "$receipt"
  echo "Antigravity standalone: installed $tag; reload the session"
)

update_antigravity_bundle() (
  local config="$1" label="$2" dest stage
  dest="$config/plugins/frontend-skills"
  [ ! -L "$config" ] && [ ! -L "$config/plugins" ] && [ ! -L "$dest" ] ||
    { echo "Antigravity: refusing symlinked plugin destination: $dest" >&2; return 1; }
  if [ -e "$dest" ]; then
    [ -f "$dest/.release-ref" ] && [ ! -L "$dest/.release-ref" ] ||
      { echo "Antigravity: move the unmanaged bundle aside before opting in: $dest" >&2; return 1; }
    if [ "$(cat "$dest/.release-ref")" = "$sha" ] &&
      jq -e --arg v "$version" '.version == $v' "$dest/plugin.json" >/dev/null 2>&1; then return 0; fi
  fi
  mkdir -p "$(dirname "$dest")" || return 1
  stage="$(mktemp -d "$(dirname "$dest")/.skills-stage.XXXXXX")" || return 1
  trap 'rm -rf "$stage"' EXIT
  python3 "$checkout/scripts/build-antigravity-plugin.py" "$stage/new" || return 1
  jq -e --arg v "$version" '.version == $v' "$stage/new/plugin.json" >/dev/null || return 1
  printf '%s\n' "$sha" > "$stage/new/.release-ref" || return 1
  if [ -e "$dest" ]; then mv "$dest" "$stage/previous" || return 1; fi
  if ! mv "$stage/new" "$dest"; then
    if [ -e "$stage/previous" ] && ! mv "$stage/previous" "$dest"; then
      trap - EXIT
      echo "Previous bundle retained at $stage/previous" >&2
    fi
    return 1
  fi
  echo "Antigravity $label: installed $tag at $dest; start a fresh agent session"
)

update_t3_profile() {
  local config="$1/config"
  [ -d "$config" ] && [ ! -L "$config" ] ||
    { echo "Antigravity T3: expected an existing profile config directory: $config" >&2; return 1; }
  if [ -e "$config/config.json" ] &&
    ! jq -e 'type == "object" and .plugins["frontend-skills"].enabled != false' "$config/config.json" >/dev/null; then
    echo "Antigravity T3: frontend-skills is disabled or config is invalid: $config/config.json" >&2
    return 1
  fi
  update_antigravity_bundle "$config" 'T3 profile'
}

failed=0
provision_lean="$lean"
update_client() {
  if "$@"; then provision_lean=true; else failed=1; fi
}
if "$codex"; then update_client update_codex; fi
if "$claude"; then update_client update_claude; fi
if "$agy"; then update_client update_antigravity; fi
for workspace in "${workspaces[@]+${workspaces[@]}}"; do
  update_client update_antigravity_bundle "$workspace/.agents" workspace
done
for profile in "${t3_profiles[@]+${t3_profiles[@]}}"; do
  update_client update_t3_profile "$profile"
done
if "$provision_lean" && ! "$without_lean"; then
  if [ -f "$checkout/scripts/harness-lean.sh" ]; then
    bash "$checkout/scripts/harness-lean.sh" install || failed=1
  elif "$lean"; then
    echo "Lean: $tag predates the managed toolchain" >&2
    failed=1
  fi
fi
exit "$failed"

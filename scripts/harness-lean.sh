#!/bin/bash
# Pin to pstack's supported Lean toolchain. Digests are the upstream release asset digests.
# https://github.com/leanprover/lean4/releases/tag/v4.34.1
set -euo pipefail
umask 077

die() { printf 'Lean: %s\n' "$*" >&2; exit 1; }
version=4.34.1

case "$(uname -s):$(uname -m)" in
  Darwin:arm64) platform=darwin_aarch64; sha=65f22a4f047738ec742667b3247e836a86ebf06eabc12655c3dee00637e37866 ;;
  Darwin:x86_64) platform=darwin; sha=c2fee70250444e46c1106a27bddfef948d1e563eef431eaac05bb946b2f73d3a ;;
  Linux:aarch64|Linux:arm64) platform=linux_aarch64; sha=fdb974c2cdb4627e090d5d4007b913e09d13c4868720fb5594e22808b3de9e37 ;;
  Linux:x86_64) platform=linux; sha=47bf4bbd78f70c2e9670598ab7124d92b6efb7330ff33e5fbb4030f6fd72e4e4 ;;
  *) die "managed Lean requires macOS or Linux (arm64/x86_64); use your project's checker" ;;
esac

cache="${SKILLS_LEAN_HOME:-${XDG_CACHE_HOME:-$HOME/.cache}/frontend-skills/lean}"
case "$cache" in /*) ;; *) die "SKILLS_LEAN_HOME must be absolute";; esac
asset="lean-$version-$platform.tar.zst"
dest="$cache/$version-$platform"

installed() {
  [ ! -L "$cache" ] && [ ! -L "$dest" ] &&
    [ -f "$dest/bin/lean" ] && [ -x "$dest/bin/lean" ] &&
    [ -f "$dest/bin/lake" ] && [ -x "$dest/bin/lake" ] &&
    [ ! -L "$dest/.archive-sha256" ] && [ -f "$dest/.archive-sha256" ] &&
    [ "$(cat "$dest/.archive-sha256")" = "$sha" ]
}

install() (
  if installed; then printf '%s\n' "$dest"; return; fi
  mkdir -p "$cache"
  [ -O "$cache" ] && [ ! -L "$cache" ] || die "cache is not a directory owned by this user: $cache"
  lock="$dest.lock"
  mkdir "$lock" || die "another install is running or left a lock: $lock"
  stage=
  trap 'if [ -n "$stage" ]; then rm -rf "$stage"; fi; rmdir "$lock"' EXIT
  trap 'exit 130' INT
  trap 'exit 143' TERM
  if installed; then printf '%s\n' "$dest"; return; fi
  [ ! -e "$dest" ] && [ ! -L "$dest" ] || die "refusing to replace unmanaged or damaged toolchain: $dest"
  stage="$(mktemp -d "$cache/.lean-stage.XXXXXX")"
  mkdir "$stage/bin-root"
  printf 'Downloading Lean %s (about 550 MiB) into the harness cache.\n' "$version" >&2
  curl --disable --fail --silent --show-error --location --proto '=https' --proto-redir '=https' \
    --connect-timeout 15 --max-time 600 --max-filesize 600000000 \
    --output "$stage/$asset" "https://github.com/leanprover/lean4/releases/download/v$version/$asset"
  if command -v sha256sum >/dev/null 2>&1; then
    digest="$(sha256sum < "$stage/$asset")"
  else
    digest="$(shasum -a 256 < "$stage/$asset")"
  fi
  [ "${digest%% *}" = "$sha" ] || die "archive SHA-256 does not match the pinned release"
  unset TAR_OPTIONS
  tar -xf "$stage/$asset" -C "$stage/bin-root" --strip-components=1 ||
    die "unable to unpack the toolchain; check disk space and tar's zstd support"
  [ -x "$stage/bin-root/bin/lean" ] && [ -x "$stage/bin-root/bin/lake" ] ||
    die "archive did not contain executable lean and lake"
  case "$("$stage/bin-root/bin/lean" --version)" in
    "Lean (version $version,"*) ;;
    *) die "unexpected Lean binary version" ;;
  esac
  printf '%s\n' "$sha" > "$stage/bin-root/.archive-sha256"
  mv "$stage/bin-root" "$dest"
  printf '%s\n' "$dest"
)

check_project() {
  local dir
  dir="$(cd "$1" && pwd -P)" || exit 1
  while :; do
    if [ -e "$dir/lean-toolchain" ] || [ -e "$dir/lakefile.lean" ] || [ -e "$dir/lakefile.toml" ]; then
      die "project declares Lean at $dir; use its own toolchain and check command"
    fi
    [ "$dir" != / ] || break
    dir="${dir%/*}"
    dir="${dir:-/}"
  done
}

case "${1:-}:$#" in
  install:1) install ;;
  path:1)
    installed || die "no pinned toolchain in the harness cache; run install or check"
    printf '%s\n' "$dest"
    ;;
  check:2)
    proof="$2"
    case "$proof" in /*) ;; *) proof="$PWD/$proof";; esac
    [[ "$proof" = *.lean && -f "$proof" ]] || die "provide an existing .lean file"
    check_project "$PWD"
    check_project "$(dirname "$proof")"
    unset LEAN_PATH LEAN_SRC_PATH LEAN_SYSROOT
    if ! installed && [ "${SKILLS_LEAN_AUTO_INSTALL:-1}" = 0 ]; then
      die "automatic download disabled; run install when network access is allowed"
    fi
    sysroot="$(install)"
    exec "$sysroot/bin/lean" -DwarningAsError=true "$proof"
    ;;
  *) die "usage: bash scripts/harness-lean.sh install|path|check FILE.lean" ;;
esac

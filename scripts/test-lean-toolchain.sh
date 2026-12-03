#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd -P)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
tmp="$(cd "$tmp" && pwd -P)"
mkdir -p "$tmp/bin" "$tmp/archive/bin" "$tmp/consumer" "$tmp/home"
export HOME="$tmp/home" SKILLS_LEAN_HOME="$tmp/cache with spaces"
export FIXTURE_ARCHIVE="$tmp/fixture.tar" DOWNLOADS="$tmp/downloads"
export PATH="$tmp/bin:$PATH"

cat >"$tmp/archive/bin/lean" <<'LEAN'
#!/bin/bash
if [ "${1:-}" = --version ]; then printf '%s\n' 'Lean (version 4.34.1, fixture)'; exit 0; fi
[ "$1" = -DwarningAsError=true ] && [ -z "${LEAN_PATH:-}" ] && [ -z "${LEAN_SYSROOT:-}" ] || exit 9
grep -qx 'valid' "$2"
LEAN
cp "$tmp/archive/bin/lean" "$tmp/archive/bin/lake"
chmod +x "$tmp/archive/bin/"{lean,lake}
tar -cf "$FIXTURE_ARCHIVE" -C "$tmp" archive
hash="$(shasum -a 256 "$FIXTURE_ARCHIVE" | awk '{print $1}')"

cat >"$tmp/bin/curl" <<'CURL'
#!/bin/bash
set -eu
printf 'fetch\n' >> "$DOWNLOADS"
while [ "$#" -gt 0 ]; do
  if [ "$1" = --output ]; then
    cp "$FIXTURE_ARCHIVE" "$2"
    if [ "${CORRUPT:-0}" = 1 ]; then printf x >> "$2"; fi
    exit 0
  fi
  shift
done
exit 9
CURL
chmod +x "$tmp/bin/curl"
# Test the real installer and SHA-256 checks with a small, separately pinned archive.
sed -E "s/[0-9a-f]{64}/$hash/g" "$root/scripts/harness-lean.sh" > "$tmp/harness-lean.sh"
run() { bash "$tmp/harness-lean.sh" "$@"; }
cd "$tmp/consumer"
printf 'valid\n' > 'Test proof.lean'
if run path; then echo 'Uninstalled toolchain reported ready' >&2; exit 1; fi
if SKILLS_LEAN_AUTO_INSTALL=0 run check 'Test proof.lean'; then
  echo 'Ignored the no-auto-download flag' >&2; exit 1
fi
test ! -e "$DOWNLOADS"

if CORRUPT=1 run install; then echo 'Accepted bad SHA-256' >&2; exit 1; fi
if run path; then echo 'Published failed download' >&2; exit 1; fi
test "$(find "$SKILLS_LEAN_HOME" -mindepth 1 -print | wc -l | tr -d ' ')" = 0

# Direct marketplace path: first proof provisions; subsequent checks run offline.
LEAN_PATH=/untrusted LEAN_SYSROOT=/untrusted run check 'Test proof.lean'
toolchain="$(run path)"
test -x "$toolchain/bin/lean"
test "$(run install)" = "$toolchain"
printf 'invalid\n' > 'Test proof.lean'
if run check 'Test proof.lean'; then echo 'Suppressed proof failure' >&2; exit 1; fi
test "$(wc -l <"$DOWNLOADS" | tr -d ' ')" = 2
test -z "$(ls -A "$HOME")"

# The project path is not created or overwritten by the standalone checker.
printf 'leanprover/lean4:v4.34.1\n' > lean-toolchain
if run check 'Test proof.lean' 2>"$tmp/project.err"; then echo 'Overrode project Lean' >&2; exit 1; fi
grep -q 'project declares Lean' "$tmp/project.err"
test "$(cat lean-toolchain)" = 'leanprover/lean4:v4.34.1'
test "$(ls -A | wc -l | tr -d ' ')" = 2
echo 'PASS: managed Lean install, digest rejection, reuse, proof exits and project isolation'

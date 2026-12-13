#!/bin/bash
set -eo pipefail

# A glob follows a symlinked /tmp; find without -H does not. Never infer
# staleness from absence in a second listing. One process, no shell path parsing.
[ "${HOOK_SESSION_SWEEP_DISABLED:-0}" != "1" ] || exit 0
command -v python3 >/dev/null 2>&1 || exit 0
python3 -I - "${HOOK_SESSION_ROOT:-/tmp}" <<'PY'
import os, shutil, sys, time

cutoff = time.time() - 86400
try:
    root = os.scandir(sys.argv[1])
except OSError:
    sys.exit(0)

with root:
    for session in root:
        if not session.name.startswith("hook-session-"):
            continue
        try:
            if not session.is_dir(follow_symlinks=False):
                continue
            before = session.stat(follow_symlinks=False)
            if before.st_uid != os.getuid() or before.st_mtime >= cutoff:
                continue
            with os.scandir(session.path) as items:
                if any(f.stat(follow_symlinks=False).st_mtime >= cutoff for f in items):
                    continue
            # A concurrent rename, new state file or failed read is not permission.
            now = os.stat(session.path, follow_symlinks=False)
            if os.path.samestat(before, now) and now.st_mtime < cutoff:
                shutil.rmtree(session.path)
        except OSError:
            continue
PY

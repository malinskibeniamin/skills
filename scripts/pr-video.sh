#!/bin/bash
set -euo pipefail

# Before/after PR video evidence.
#
#   scripts/pr-video.sh record <url> <flow-file> <out.webm>
#     Replays one quoted agent-browser argument list per line (no shell expansion),
#     pausing PR_VIDEO_STEP_MS (default 1500, minimum 1000) per step. The first `# ` line is the
#     title; `## ` narration is required before each interaction, even without
#     voiceover. Holds subtitles at least 2s, longer for more words, and writes
#     <out.webm>.steps.json. PR_VIDEO_VIEWPORT=WIDTHxHEIGHT selects capture size
#     (default 1280x720); a phone-sized viewport alone does not emulate touch.
#     Needs a narrated interaction (including hover for tooltip changes). Run the
#     same flow file against base and candidate. A failed step fails.
#
#   scripts/pr-video.sh compose <before-video> <after-video> <out-dir> [--themes light.png dark.png]
#     Before left, after right; slow short takes to 5s, then freeze the shorter
#     take on its last frame. Keep complete beats; split long flows instead of speeding up.
#     Set PR_VIDEO_BEFORE_LABEL / PR_VIDEO_AFTER_LABEL to concrete behavior
#     descriptions (for example "Previous: save silently" / "New: saved notice").
#     PR_VIDEO_FOCUS=x:y:width:height crops both takes to the changed region.
#     Rejects static and duplicate takes. PR_VIDEO_RENDERER=auto
#     (default) frames the takes in HyperFrames with labels and step captions,
#     failing closed; `ffmpeg` is an explicit uncaptioned diagnostic render only.
#     Writes before-after.mp4 and before-after.gif.
#
#   scripts/pr-video.sh demo <recording> <out-dir> [--themes light.png dark.png]
#     One real terminal or UI take, with required <recording>.steps.json subtitles
#     and an optional timed execution model. Writes demo.mp4 and demo.gif.
#     Both composition paths reject source footage idle for 5 seconds or longer,
#     before adding captions/diagrams. Trim dead time and retime the sidecar.
#     For UI, finish either path with --themes: two real, same-size candidate
#     screenshots of the same state, light then dark. Holds the pair for 4s.
#
#   scripts/pr-video.sh attach [--body-file <markdown>] <file.mp4>...
#     Uploads native media with gh pr edit --attach, no browser. Appends to the
#     current PR body, or rewrites local media references in the supplied body.
#     PR_VIDEO_PR_URL selects another PR. Prints the PR URL, not asset URLs.
#     Exit 3: upgrade gh for --attach support. Requires gh auth and push access.
#
#   scripts/pr-video.sh publish <file>...
#     Commits files to the `pr-evidence` branch under <current-branch>/ with git
#     plumbing (active HEAD, index, and tree untouched), pushes it, and prints
#     SHA-pinned Markdown: GIFs and images render inline; other files are links.
#     PR_VIDEO_REPO_URL overrides the https://github.com/<owner>/<repo> base.

usage() {
  sed -n '6,/^usage()/p' "$0" | sed '$d;s/^# \{0,1\}//' >&2
  exit 2
}

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
MIN_DISTINCT_FRAMES=2
MIN_INTERACTIONS=1
INTERACTION_RE='^[[:space:]]*(click|dblclick|hover|focus|type|fill|press|keyboard|select|check|uncheck|drag|scroll|upload|open|goto|navigate|find|mouse)[[:space:]]'

GIF_LIMIT_BYTES=$((10 * 1024 * 1024))

# The manifest owns the only renderer pin. Installed plugin copies can use bunx
# without repository node_modules; CI uses the frozen-lockfile installation.
hyperframes_command() {
  local root="$SCRIPT_DIR/.." version installed
  version=$(jq -er '.devDependencies.hyperframes | select(type == "string") |
    select(test("^(0|[1-9][0-9]*)\\.(0|[1-9][0-9]*)\\.(0|[1-9][0-9]*)$"))' "$root/package.json") || {
    echo "pr-video: package.json must pin hyperframes to an exact stable version" >&2
    return 1
  }
  installed=$(jq -r '.version' "$root/node_modules/hyperframes/package.json" 2>/dev/null || true)
  if [ "$installed" = "$version" ] && [ -x "$root/node_modules/.bin/hyperframes" ]; then
    HYPERFRAMES_CMD=("$root/node_modules/.bin/hyperframes")
  else
    HYPERFRAMES_CMD=(bunx "hyperframes@$version")
  fi
}

now() { perl -MTime::HiRes=time -e 'printf "%.3f\n", time'; }

duration_of() {
  local seconds
  seconds=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$1")
  if ! printf '%s' "$seconds" | grep -qE '^[0-9]+(\.[0-9]+)?$'; then
    echo "pr-video: no duration in $1; remux it with ffmpeg -i in -c copy out.mp4" >&2
    exit 1
  fi
  printf '%s\n' "$seconds"
}

# A reviewer must watch the flow happen. UI takes are mostly unchanged frames
# between discrete changes. Permit a small real transition, then check idle
# stretches separately; cursor/overlay animation is not proof of useful action.
require_motion() {
  local distinct
  distinct=$(ffmpeg -hide_banner -nostats -i "$1" -map 0:v:0 -vf "${FOCUS_FILTER}mpdecimate" -f null - 2>&1 |
    grep -oE 'frame= *[0-9]+' | tail -n 1 | tr -dc '0-9')
  if [ "${distinct:-0}" -lt "$MIN_DISTINCT_FRAMES" ]; then
    echo "pr-video: $1 is static (${distinct:-0} distinct frames, need $MIN_DISTINCT_FRAMES); record the flow (clicks, typing, navigation) with pr-video.sh record" >&2
    exit 1
  fi
  local freezes start
  freezes=$(ffmpeg -hide_banner -nostats -i "$1" -map 0:v:0 -an \
    -vf "${FOCUS_FILTER}freezedetect=n=0.001:d=5" -f null - 2>&1) || {
    printf '%s\n' "$freezes" >&2
    return 1
  }
  start=$(printf '%s\n' "$freezes" | sed -n 's/.*freeze_start: \([0-9.]*\).*/\1/p' | head -n 1)
  if [ -n "$start" ]; then
    echo "pr-video: $1 is idle from ${start}s for at least 5s; trim dead time, retime subtitles, and show the next action/result. Captions and cursor motion are not product activity." >&2
    return 1
  fi
}

# Hash decoded pixels, not container metadata or audio. No similarity threshold:
# a small real UI change must remain eligible for a focused comparison.
video_hash() {
  ffmpeg -v error -i "$1" -map 0:v:0 -an -vf "${FOCUS_FILTER}null" -c:v rawvideo -pix_fmt rgb24 \
    -f hash -hash sha256 -
}

record() {
  [ $# -eq 3 ] || usage
  command -v agent-browser >/dev/null 2>&1 || { echo "pr-video: needs agent-browser" >&2; exit 127; }
  local url=$1 flow=$2 out=$3 session="pr-video-$$" step_ms=${PR_VIDEO_STEP_MS:-1500}
  if ! [[ "$step_ms" =~ ^[1-9][0-9]*$ ]] || [ "$step_ms" -lt 1000 ]; then
    echo "pr-video: PR_VIDEO_STEP_MS must be an integer of at least 1000 milliseconds; keep captions and results readable." >&2
    return 2
  fi
  local viewport=${PR_VIDEO_VIEWPORT:-1280x720}
  if ! [[ "$viewport" =~ ^[1-9][0-9]*x[1-9][0-9]*$ ]]; then
    echo "pr-video: PR_VIDEO_VIEWPORT must be positive WIDTHxHEIGHT dimensions (for example 1920x1080)." >&2
    return 2
  fi
  [ -s "$flow" ] || { echo "pr-video: missing flow file: $flow" >&2; exit 1; }
  if [ "$(grep -cE "$INTERACTION_RE" "$flow" || true)" -lt "$MIN_INTERACTIONS" ]; then
    echo "pr-video: $flow needs a narrated interaction (click, type, hover, press, scroll, open); wait alone does not show a flow" >&2
    exit 1
  fi
  if ! awk -v interaction="$INTERACTION_RE" '
    /^## / { caption = substr($0, 4); next }
    /^#/ || /^[[:space:]]*$/ { next }
    $0 ~ interaction && caption !~ /[^[:space:]]/ {
      printf "pr-video: flow line %d needs ## narration before the interaction, even without voiceover.\n", NR > "/dev/stderr"
      invalid = 1
    }
    { caption = "" }
    END { exit invalid }
  ' "$flow"; then
    return 2
  fi
  local help
  help=$(agent-browser --help 2>&1) || return 1
  if ! grep -q -- '--init-script' <<< "$help"; then
    echo "pr-video: $(command -v agent-browser) lacks --init-script. Check 'type -a agent-browser' and select a supported build on PATH, or use real project footage with demo." >&2
    return 2
  fi
  export AGENT_BROWSER_DEFAULT_TIMEOUT=${PR_VIDEO_STEP_TIMEOUT_MS:-15000}
  trap 'agent-browser --session "'"$session"'" close >/dev/null 2>&1 || true' EXIT
  agent-browser --session "$session" open --init-script "$SCRIPT_DIR/pr-video-cursor.js" about:blank >/dev/null
  agent-browser --session "$session" set viewport "${viewport%x*}" "${viewport#*x}" >/dev/null
  agent-browser --session "$session" record start "$out" "$url" >/dev/null
  local started title="" caption="" steps='[]'
  started=$(now)
  agent-browser --session "$session" wait "$step_ms" >/dev/null
  local line hold_ms=0
  while IFS= read -r line || [ -n "$line" ]; do
    [[ "$line" =~ ^[[:space:]]*$ ]] && continue
    case "$line" in
      '## '*) caption=${line#'## '}; continue ;;
      '# '*) [ -n "$title" ] || title=${line#'# '}; continue ;;
      '' | '#'*) continue ;;
    esac
    # Treat following readiness checks as part of this beat. Wait for the
    # result, then hold it once, even if another action follows immediately.
    if [ -n "$caption" ] || ! [[ "$line" =~ ^[[:space:]]*wait[[:space:]] ]]; then
      if [ "$hold_ms" -gt 0 ]; then
        agent-browser --session "$session" wait "$hold_ms" >/dev/null
      fi
      hold_ms=$step_ms
    fi
    if [ -n "$caption" ]; then
      hold_ms=$(jq -rn --arg caption "$caption" --argjson minimum "$step_ms" \
        '[$minimum, 2000, (1000 + (($caption | [scan("\\S+")] | length) * 300))] | max')
      steps=$(jq -c --arg caption "$caption" --argjson at "$(awk -v a="$(now)" -v b="$started" 'BEGIN { printf "%.3f", a - b }')" \
        '. + [{at: (if length == 0 then 0 else $at end), caption: $caption}]' <<< "$steps")
      caption=""
    fi
    # Keep quotes and spaces in fixture text without invoking a shell on the flow.
    if ! perl -MText::ParseWords=shellwords -e '
      my @args = shellwords($ARGV[1]);
      exit 2 unless @args;
      exec "agent-browser", "--session", $ARGV[0], @args or exit 1;
    ' -- "$session" "$line" >/dev/null; then
      agent-browser --session "$session" record stop >/dev/null 2>&1 || true
      echo "pr-video: flow step failed: ${line%%[[:space:]]*}" >&2
      exit 1
    fi
  done < "$flow"
  if [ "$hold_ms" -lt 2000 ]; then hold_ms=2000; fi
  agent-browser --session "$session" wait "$hold_ms" >/dev/null
  agent-browser --session "$session" record stop >/dev/null
  jq -n --arg title "$title" --argjson steps "$steps" '{title: $title, steps: $steps}' > "$out.steps.json"
  printf '%s\n' "$out"
}

attach() {
  local body=""
  if [ "${1:-}" = --body-file ]; then
    [ $# -ge 3 ] || usage
    body=$2
    [ -f "$body" ] && [ -r "$body" ] || { echo "pr-video: unreadable body file: $body" >&2; exit 1; }
    shift 2
  fi
  [ $# -ge 1 ] || usage
  command -v gh >/dev/null 2>&1 || { echo "pr-video: needs GitHub CLI (gh)" >&2; exit 127; }
  local file help
  for file in "$@"; do
    [ -f "$file" ] && [ -s "$file" ] || { echo "pr-video: missing or empty file: $file" >&2; exit 1; }
  done
  help=$(gh pr edit --help)
  if ! printf '%s\n' "$help" | grep -q -- '--attach'; then
    echo "pr-video: gh pr edit needs --attach support; upgrade GitHub CLI (brew upgrade gh on macOS), then rerun. Browser upload is not used." >&2
    exit 3
  fi
  local args=(pr edit)
  [ -z "${PR_VIDEO_PR_URL:-}" ] || args+=("$PR_VIDEO_PR_URL")
  [ -z "$body" ] || args+=(--body-file "$body")
  for file in "$@"; do args+=(--attach "$file"); done
  # With no body flag, gh preserves the current body and appends native media.
  local status=0
  gh "${args[@]}" || status=$?
  if [ "$status" -ne 0 ]; then
    echo "pr-video: attachment command failed; some uploads may have succeeded. Use gh pr view to read the PR body before retrying only missing attachments." >&2
    return "$status"
  fi
}

frame_ffmpeg() {
  local side="${FOCUS_FILTER}fps=15,scale=-2:720,setsar=1,tpad=stop_mode=clone:stop_duration=3600"
  ffmpeg -hide_banner -loglevel error -y -i "$1" -i "$2" -filter_complex \
    "[0:v]setpts=$5*(PTS-STARTPTS),${side},pad=iw+8:ih:0:0:color=gray[b];[1:v]setpts=$6*(PTS-STARTPTS),${side}[a];[b][a]hstack=inputs=2,scale=trunc(iw/2)*2:720[v]" \
    -map '[v]' -t "$4" -c:v libx264 -pix_fmt yuv420p -crf 28 -movflags +faststart \
    "$3/before-after.mp4"
}

# Both paths need readable subtitles. Judge scaled footage, not a padded tail
# or theme comparison, so no action can be narrated after its take ended.
check_narration() {
  local sidecar=$1 end=$2 scale=$3 require_title=$4
  if ! jq -e --argjson end "$end" --argjson scale "$scale" --argjson require_title "$require_title" '
    def text($max): type == "string" and length <= $max and test("\\S") and (test("[[:cntrl:]]") | not);
    (($require_title | not) or (.title | text(80))) and
    ((.diagram // []) as $d |
      ($d | type == "array" and (length == 0 or (length >= 2 and length <= 6)) and all(.[]; text(60))) and
      (.steps | type == "array" and length > 0) and
      (.steps[0].at == 0) and
      (.steps as $s | all(range(0; $s | length); . as $i | $s[$i] as $step |
        ($step.at | type == "number" and . >= 0 and . < $end) and
        ($step.caption | text(80)) and
        (((if $i + 1 < ($s | length) then $s[$i + 1].at else $end end) - $step.at) * $scale + 0.0001 >=
          ([2, (1 + ($step.caption | [scan("\\S+")] | length) * 0.3)] | max)) and
        ($step.active == null or ($step.active | type == "number" and floor == . and . >= 0 and . < ($d | length))))))
  ' "$sidecar" >/dev/null; then
    echo "pr-video: needs valid $sidecar: title for demo, ordered steps from at:0, captions ≤80 characters held for ≥2s and ≥1s + 0.3s/word, optional diagram (2-6 nodes) and active node index." >&2
    return 2
  fi
}

# Place one final comparison above the finished footage. Pixel checks catch
# duplicate captures, not semantic equivalence: verify the state by eye too.
prepare_themes() {
  local project=$1 duration=$2 light dark format other a b FOCUS_FILTER=""
  shift 2
  HF_TOTAL=$duration
  HF_THEMES=""
  [ $# -gt 0 ] || return 0
  [ $# -eq 3 ] && [ "$1" = --themes ] || usage
  light=$2 dark=$3
  if [ ! -f "$light" ] || [ ! -s "$light" ] || [ ! -f "$dark" ] || [ ! -s "$dark" ]; then
    echo "pr-video: --themes needs both light.png and dark.png." >&2
    return 2
  fi
  format=$(ffprobe -v error -select_streams v:0 -show_entries stream=codec_name,width,height -of csv=p=0 "$light") || return 1
  other=$(ffprobe -v error -select_streams v:0 -show_entries stream=codec_name,width,height -of csv=p=0 "$dark") || return 1
  if ! [[ "$format" =~ ^png,[1-9][0-9]*,[1-9][0-9]*$ ]] || [ "$format" != "$other" ]; then
    echo "pr-video: --themes needs same-size PNGs of the same candidate state." >&2
    return 2
  fi
  a=$(video_hash "$light") || return 1
  b=$(video_hash "$dark") || return 1
  if [ "$a" = "$b" ]; then
    echo "pr-video: --themes has identical pixels. Capture both real modes or disclose a single-theme limitation." >&2
    return 2
  fi
  cp "$light" "$project/assets/light.png" && cp "$dark" "$project/assets/dark.png" || return 1
  HF_TOTAL=$(jq -n --argjson d "$duration" '$d + 4') || return 1
  HF_THEMES=$(cat "$SCRIPT_DIR/pr-video-themes.html") || return 1
}

render() {
  local project=$1 template=$2 output=$3
  printf '%s\n' '{"paths":{"assets":"assets"},"media":{"autoProxy":true}}' > "$project/hyperframes.json" || return 1
  HF_TOTAL=$HF_TOTAL HF_THEMES=$HF_THEMES \
    perl -pe 's/<!-- __THEMES__ -->/$ENV{HF_THEMES}/g; s/<!-- __(\w+)__ -->|__(\w+)__/$ENV{"HF_" . ($1 || $2)}/g' \
    "$SCRIPT_DIR/$template" > "$project/index.html" || return 1
  (cd "$project" && "${HYPERFRAMES_CMD[@]}" check >&2 &&
    "${HYPERFRAMES_CMD[@]}" render --quality delivery --video-frame-format png --output "../$output.mp4" >&2) || return 1
}

# Captions for one side from its record sidecar, as HyperFrames clips.
side_captions() {
  local side=$1 video=$2 duration=$3 left=$4 scale=$5
  jq -c --arg side "$side" --argjson end "$duration" --argjson left "$left" --argjson scale "$scale" '
    [.steps[] | .at *= $scale] as $s | [range(0; $s | length) as $i | {
      id: "\($side)-cap-\($i)", at: $s[$i].at, caption: $s[$i].caption, left: $left,
      duration: ((if $i + 1 < ($s | length) then $s[$i + 1].at else $end end) - $s[$i].at)
    } | select(.duration > 0)]' "$video.steps.json"
}

# Frame the real takes: labels, title, and per-side step captions. Never runs
# `hyperframes init`, which installs global agent skills.
frame_hyperframes() {
  local before=$1 after=$2 out=$3 duration=$4 project="$3/hyperframes"
  mkdir -p "$project/assets"
  local side input scale
  check_narration "$before.steps.json" "$7" "$5" false || return 2
  check_narration "$after.steps.json" "$8" "$6" false || return 2
  prepare_themes "$project" "$duration" "${@:9}" || return $?
  for side in before after; do
    if [ "$side" = before ]; then input=$before; scale=$5; else input=$after; scale=$6; fi
    ffmpeg -hide_banner -loglevel error -y -i "$input" -vf "setpts=$scale*(PTS-STARTPTS),${FOCUS_FILTER}fps=30,tpad=stop_mode=clone:stop_duration=3600" \
      -t "$duration" -an -c:v libx264 -r 30 -g 30 -keyint_min 30 -pix_fmt yuv420p -movflags +faststart "$project/assets/$side.mp4" || return 1
  done
  local title captions first second
  title=$(jq -r '.title // empty' "$after.steps.json") || return 1
  first=$(side_captions before "$before" "$duration" 40 "$5") || return 1
  second=$(side_captions after "$after" "$duration" 980 "$6") || return 1
  captions=$(jq -rs 'add[] | "<div id=\"\(.id)\" class=\"caption clip\" style=\"left: \(.left)px\" data-start=\"\(.at)\" data-duration=\"\(.duration)\"><span>\(.caption | @html)</span></div>"' <<< "$first $second") || return 1
  title=$(jq -ern --arg t "${PR_VIDEO_TITLE:-${title:-Before and after}}" '$t | select(length <= 80 and test("\\S") and (test("[[:cntrl:]]") | not)) | @html') || {
    echo "pr-video: use a readable title of at most 80 characters." >&2
    return 2
  }
  HF_TITLE=$title \
    HF_BEFORE_LABEL=$(jq -rn --arg t "$PR_VIDEO_BEFORE_LABEL" '$t | @html') \
    HF_AFTER_LABEL=$(jq -rn --arg t "$PR_VIDEO_AFTER_LABEL" '$t | @html') \
    HF_DURATION=$duration HF_CAPTIONS=$captions render "$project" pr-video-frame.html before-after
}

compose() {
  [ $# -eq 3 ] || { [ $# -eq 6 ] && [ "$4" = --themes ]; } || usage
  command -v ffmpeg >/dev/null 2>&1 || { echo "pr-video: needs ffmpeg (brew install ffmpeg)" >&2; exit 127; }
  local before=$1 after=$2 out=$3
  if ! jq -en --arg before "${PR_VIDEO_BEFORE_LABEL:-}" --arg after "${PR_VIDEO_AFTER_LABEL:-}" '
    def behavior_label: length > 0 and length <= 60 and test("\\S") and
      (test("[[:cntrl:]]") | not) and
      (ascii_downcase | test("^\\s*(before|after|previous|new)\\s*$") | not);
    ($before | behavior_label) and ($after | behavior_label) and
      (($before | ascii_downcase | gsub("^\\s+|\\s+$"; "")) != ($after | ascii_downcase | gsub("^\\s+|\\s+$"; "")))
  ' >/dev/null; then
    echo "pr-video: set distinct PR_VIDEO_BEFORE_LABEL and PR_VIDEO_AFTER_LABEL behavior labels (1-60 characters; explain previous vs new, not bare Before/After)." >&2
    return 2
  fi
  FOCUS_FILTER=""
  if [ -n "${PR_VIDEO_FOCUS:-}" ]; then
    if ! [[ "$PR_VIDEO_FOCUS" =~ ^([0-9]+):([0-9]+):([1-9][0-9]*):([1-9][0-9]*)$ ]]; then
      echo "pr-video: PR_VIDEO_FOCUS must be x:y:width:height (nonnegative origin, positive even dimensions)." >&2
      return 2
    fi
    local x=${BASH_REMATCH[1]} y=${BASH_REMATCH[2]} width=${BASH_REMATCH[3]} height=${BASH_REMATCH[4]}
    if [ "$((width % 2))" -ne 0 ] || [ "$((height % 2))" -ne 0 ]; then
      echo "pr-video: PR_VIDEO_FOCUS width and height must be even." >&2
      return 2
    fi
    FOCUS_FILTER="crop=$width:$height:$x:$y:exact=1,"
  fi
  for input in "$before" "$after"; do
    [ -s "$input" ] || { echo "pr-video: missing recording: $input" >&2; exit 1; }
    if [ -n "$FOCUS_FILTER" ]; then
      local dimensions
      dimensions=$(ffprobe -v error -select_streams v:0 -show_entries stream=width,height -of json "$input") || return 1
      if ! jq -e --arg focus "$PR_VIDEO_FOCUS" '
        .streams[0] as $video | ($focus | split(":") | map(tonumber)) as $r |
        $r[0] + $r[2] <= $video.width and $r[1] + $r[3] <= $video.height
      ' <<< "$dimensions" >/dev/null; then
        echo "pr-video: PR_VIDEO_FOCUS is outside $input; use the same in-bounds region on both takes." >&2
        return 2
      fi
    fi
    require_motion "$input"
  done
  local before_hash after_hash
  before_hash=$(video_hash "$before") || return 1
  after_hash=$(video_hash "$after") || return 1
  if cmp -s "$before" "$after" || [ "$before_hash" = "$after_hash" ]; then
    echo "pr-video: duplicate recordings; capture the actual previous and new behavior. If unchanged, publish one labeled verification take, not a comparison." >&2
    return 1
  fi
  local before_duration after_duration before_scale after_scale longest
  before_duration=$(duration_of "$before") || return 1
  after_duration=$(duration_of "$after") || return 1
  if ! awk -v a="$before_duration" -v b="$after_duration" 'BEGIN { exit !(a > 0 && b > 0) }'; then
    echo "pr-video: recordings need a positive duration; re-record the flow." >&2
    return 1
  fi
  before_scale=$(awk -v d="$before_duration" 'BEGIN { print (d < 5 ? 5 / d : 1) }')
  after_scale=$(awk -v d="$after_duration" 'BEGIN { print (d < 5 ? 5 / d : 1) }')
  longest=$(awk -v a="$before_duration" -v b="$after_duration" \
    'BEGIN { d = (a > b ? a : b); print (d < 5 ? 5 : d) }')
  if ! awk -v a="$before_duration" -v b="$after_duration" -v end="$longest" \
    'BEGIN { exit !((end - (a < 5 ? 5 : a)) < 5 && (end - (b < 5 ? 5 : b)) < 5) }'; then
    echo "pr-video: comparison would freeze the shorter take for 5s or longer; split matched beats or use demo for one truthful journey." >&2
    return 1
  fi
  mkdir -p "$out"

  local renderer=${PR_VIDEO_RENDERER:-auto}
  case "$renderer" in
    hyperframes|auto)
      hyperframes_command || return 1
      frame_hyperframes "$before" "$after" "$out" "$longest" "$before_scale" "$after_scale" "$before_duration" "$after_duration" "${@:4}" || return $?
      ;;
    ffmpeg)
      [ $# -eq 3 ] || { echo "pr-video: --themes requires the captioned renderer." >&2; return 2; }
      frame_ffmpeg "$before" "$after" "$out" "$longest" "$before_scale" "$after_scale" ;;
    *) echo "pr-video: PR_VIDEO_RENDERER must be auto, hyperframes, or ffmpeg" >&2; exit 2 ;;
  esac
  make_gif "$out/before-after"
  printf '%s\n' "$out/before-after.mp4" "$out/before-after.gif"
}

make_gif() {
  ffmpeg -hide_banner -loglevel error -y -i "$1.mp4" -filter_complex \
    '[0:v]fps=10,scale=min(1200\,iw):-2:flags=lanczos,split[x][y];[x]palettegen=stats_mode=diff[p];[y][p]paletteuse=dither=bayer:bayer_scale=4' \
    "$1.gif"

  local gif_bytes
  gif_bytes=$(wc -c < "$1.gif" | tr -d ' ')
  if [ "$gif_bytes" -gt "$GIF_LIMIT_BYTES" ]; then
    echo "pr-video: $1.gif is over GitHub's 10 MB image limit; trim the takes" >&2
    exit 1
  fi
}

demo() {
  [ $# -eq 2 ] || { [ $# -eq 5 ] && [ "$3" = --themes ]; } || usage
  local video=$1 out=$2 duration project="$2/hyperframes" sidecar="$1.steps.json"
  [ -s "$video" ] || { echo "pr-video: missing recording: $video" >&2; return 1; }
  FOCUS_FILTER=""
  require_motion "$video" || return 1
  duration=$(duration_of "$video") || return 1
  check_narration "$sidecar" "$duration" 1 true || return 2
  hyperframes_command || return 1
  mkdir -p "$project/assets"
  prepare_themes "$project" "$duration" "${@:3}" || return $?
  # Preserve real timing; no slowing, looping, or end-frame padding for a demo.
  ffmpeg -hide_banner -loglevel error -y -i "$video" -an -c:v libx264 -r 30 -g 30 -keyint_min 30 -pix_fmt yuv420p -movflags +faststart "$project/assets/recording.mp4" || return 1
  local title layout steps
  title=$(jq -r '.title | @html' "$sidecar") || return 1
  layout=$(jq -r 'if (.diagram // [] | length) > 0 then "with-diagram" else "full" end' "$sidecar") || return 1
  steps=$(jq -r --argjson end "$duration" '
      (.diagram // []) as $diagram | .steps as $s | range(0; $s | length) as $i | $s[$i] as $step |
      ((if $i + 1 < ($s | length) then $s[$i + 1].at else $end end) - $step.at) as $duration |
      "<div id=\"step-\($i)\" class=\"step clip\" data-start=\"\($step.at)\" data-duration=\"\($duration)\">" +
      "<div class=\"caption\">\($step.caption | @html)</div>" +
      (if ($diagram | length) > 0 then "<aside><h2>Execution model</h2><p>Explanation, not a live trace</p>" +
        ([range(0; $diagram | length) as $n | "<div class=\"node\(if $step.active == $n then " active" else "" end)\">\($diagram[$n] | @html)</div>"] | join("<div class=\"arrow\">↓</div>")) + "</aside>" else "" end) + "</div>"
    ' "$sidecar") || return 1
  HF_DURATION=$duration HF_TITLE=$title HF_LAYOUT=$layout HF_STEPS=$steps \
    render "$project" pr-video-demo.html demo || return 1
  make_gif "$out/demo" || return 1
  printf '%s\n' "$out/demo.mp4" "$out/demo.gif"
}

repo_url() {
  if [ -n "${PR_VIDEO_REPO_URL:-}" ]; then
    printf '%s\n' "${PR_VIDEO_REPO_URL%/}"
    return
  fi
  git remote get-url origin | sed -E 's#^git@([^:]+):#https://\1/#; s#^ssh://git@#https://#; s#\.git$##'
}

publish() {
  [ $# -ge 1 ] || usage
  local branch ref=refs/heads/pr-evidence parent="" index
  branch=$(git branch --show-current)
  [ -n "$branch" ] || { echo "pr-video: detached HEAD; check out the PR branch" >&2; exit 1; }
  if git fetch -q origin "+$ref:refs/pr-video/evidence" 2>/dev/null; then
    parent=$(git rev-parse refs/pr-video/evidence)
  fi

  index=$(mktemp)
  trap 'rm -f "$index"' RETURN
  export GIT_INDEX_FILE=$index
  if [ -n "$parent" ]; then git read-tree "$parent"; else git read-tree --empty; fi
  local file blob
  for file in "$@"; do
    [ -s "$file" ] || { echo "pr-video: missing file: $file" >&2; exit 1; }
    blob=$(git hash-object -w "$file")
    git update-index --add --cacheinfo "100644,$blob,$branch/$(basename "$file")"
  done
  local tree commit
  tree=$(git write-tree)
  unset GIT_INDEX_FILE
  commit=$(git -c user.name="$(git config user.name || echo pr-video)" \
    -c user.email="$(git config user.email || echo pr-video@localhost)" commit-tree "$tree" ${parent:+-p "$parent"} -m "evidence: $branch")
  # Non-fast-forward means a concurrent publish won; rerun to append on top.
  git push -q origin "$commit:$ref"

  local base
  base=$(repo_url)
  for file in "$@"; do
    local name url
    name=$(basename "$file")
    url="$base/blob/$commit/$branch/$name?raw=true"
    case "$name" in
      *.gif | *.png | *.jpg | *.jpeg | *.webp) printf '![%s](%s)\n' "$name" "$url" ;;
      *) printf '[%s](%s)\n' "$name" "$url" ;;
    esac
  done
}

case "${1:-}" in
  record) shift; record "$@" ;;
  compose) shift; compose "$@" ;;
  demo) shift; demo "$@" ;;
  attach) shift; attach "$@" ;;
  publish) shift; publish "$@" ;;
  *) usage ;;
esac

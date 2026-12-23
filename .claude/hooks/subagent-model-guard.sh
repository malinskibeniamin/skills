#!/bin/bash
set -euo pipefail

# PreToolUse: every delegated agent (native subagent, workflow stage, T3 child or
# thread, codex/claude CLI launch) must use a model and effort listed in
# config/*model-routing.json. A native Claude subagent that names no model is
# pinned to Opus, because agent definitions and some built-ins (web-fetch,
# claude-code-guide, statusline-setup) otherwise pick a smaller model.

deny() {
  local reason
  reason=$(printf '%s' "$1" | tr -d '"\\\n' | cut -c1-600)
  printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"%s"}}\n' "$reason"
  # pre-bash.sh treats exit 2 as a block and ignores JSON-only denials.
  [ "${tool:-}" != "Bash" ] || { printf '%s\n' "$reason" >&2; exit 2; }
  exit 0
}

input=$(cat)
command -v jq >/dev/null 2>&1 || deny "Model policy: jq is required to verify delegated models."
tool=$(printf '%s' "$input" | jq -r '.tool_name // empty' 2>/dev/null) || deny "Model policy: invalid hook input."
config="${MODEL_ROUTING_DIR:-$(dirname "$0")/../../config}"
policy=$(jq -cn --slurpfile main "$config/model-routing.json" --slurpfile agy "$config/antigravity-model-routing.json" '
  ($main[0] | .models as $models | [.selection.preferred_models[] | {key: ., value: $models[.].efforts}] | from_entries)
  + ($agy[0] | .models as $models | [.selection.allowed_models[] | {key: ., value: [$models[.].starting_effort, $models[.].fallback_effort]}] | from_entries)
  | if length > 0 and all(.[]; type == "array" and length > 0 and all(.[]; type == "string")) then . else error("bad policy") end
' 2>/dev/null) || deny "Model policy: cannot verify the approved models and efforts in config/model-routing.json."

# A workflow can be passed inline or as a file; saved workflows only have a name,
# so the availableModels setting covers those.
script=""
if [ "$tool" = "Workflow" ]; then
  script=$(printf '%s' "$input" | jq -r '.tool_input.script // empty')
  path=$(printf '%s' "$input" | jq -r '.tool_input.scriptPath // empty')
  if [ -n "$path" ]; then
    [ -r "$path" ] || deny "Model policy: cannot read workflow script $path to verify its models."
    script=$(cat "$path")
  fi
fi

reason=$(printf '%s' "$input" | jq -r --argjson policy "$policy" --rawfile script <(printf '%s' "$script") '
  def canonical: ascii_downcase | sub("\\[1m\\]$"; "") | if . == "opus" then "claude-opus-5-6" else . end;
  def effort_option: (. // {}) | if type != "object" then null else
    [to_entries[] | select(.key | test("effort|reasoning|thinking"; "i")) | .value | strings] | first end;
  def target: select(type == "object")
    | {model, effort: (.options | effort_option), unnamed: ((.providerInstanceId // .driverKind // .instanceId) != null and .model == null)};
  .tool_name as $tool | (.tool_input // {}) as $in
  | (if $tool == "Agent" or $tool == "Task" then [{model: $in.model, effort: $in.effort, host: "claude-opus-5-6"}]
     elif $tool == "spawn_agent" then [{model: $in.model, effort: ($in.reasoning_effort // $in.effort), host: "gpt-6.3-astra"}]
     elif $tool == "Workflow" then
       [$script | scan("\\bmodel[\"\u0027]?\\s*:\\s*[\"\u0027`]([^\"\u0027`]+)")[0] | {model: ., host: "claude-opus-5-6"}]
       + [$script | scan("\\beffort[\"\u0027]?\\s*:\\s*[\"\u0027`]([^\"\u0027`]+)")[0] | {effort: ., host: "claude-opus-5-6"}]
     elif $tool == "Bash" then
       [($in.command // "") | gsub("\\\\\n"; " ")
        # Text written through a heredoc is not a launch.
        | gsub("<<-?\\s*[\"\u0027]?(?<tag>\\w+)[\"\u0027]?(?<rest>[^\n]*)\n[\\s\\S]*?\n\\s*\\k<tag>(?=\n|$)"; .rest)
        | scan("(?:^|[\n;&|(]|\\$\\()\\s*(?:[A-Za-z_][A-Za-z0-9_]*=\\S*\\s+|(?:env|exec|command|nohup|time)\\s+|timeout\\s+\\S+\\s+)*((?:\\S*/)?(?:codex|claude)\\s[^\n;&|]*)")[0]
        | {model: ([scan("(?:^|\\s)(?:--model|-m)(?:\\s+|=)[\"\u0027]?([A-Za-z0-9._\\[\\]-]+)")[0]] | last),
           effort: ([scan("(?:model_reasoning_effort=|--effort(?:\\s+|=))[\"\u0027\\\\]*([a-z]+)")[0]] | last),
           host: (if test("^(\\S*/)?codex") then "gpt-6.3-astra" else "claude-opus-5-6" end),
           # A headless run that names no model would use personal defaults.
           headless: test("^(\\S*/)?(codex\\s+(exec|e|review)(?!\\s+resume)|claude\\s(.*\\s)?(-p|--print)(?!.*\\s--(resume|continue)))(\\s|$)")}
        | .unnamed = (.headless and .model == null)]
     else [$in.target, $in.modelSelection, ($in.threads // [] | .[]?.target) | target] end)
  | map(
      (.model // "" | tostring | if . == "inherit" then "" else canonical end) as $model
      | (.effort // "" | tostring) as $effort
      | (if $model != "" then $policy[$model] elif .host then $policy[.host] else [$policy[][]] end) as $efforts
      | (.host // ($policy | keys | join(", "))) as $approved
      | if .unnamed then
          "Name the model for this delegated agent instead of using a provider default; use \($approved)."
        elif $model != "" and $efforts == null then
          "Model \($model) is prohibited for delegated agents; use \($approved)."
        elif $effort != "" and ($efforts | index($effort)) == null then
          "Delegated " + (if $model != "" then $model else .host // "agents" end) + " requires " + ($efforts | unique | join(" or ")) + " effort; requested \($effort)."
        else empty end)
  | first // empty
' 2>/dev/null) || deny "Model policy: cannot verify the model for this delegated agent."
[ -z "$reason" ] || deny "$reason"

# A per-call model outranks the agent definition. Forks always keep the session model.
if [ "$tool" = "Agent" ] || [ "$tool" = "Task" ]; then
  printf '%s' "$input" | jq -c '
    .tool_input | select((.model // "") == "" and (.subagent_type // "") != "fork")
    | {hookSpecificOutput: {hookEventName: "PreToolUse", updatedInput: (. + {model: "opus"})}}'
fi
exit 0

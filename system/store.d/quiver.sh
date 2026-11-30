# shellcheck shell=bash
# Hosted Quiver store (QuiverGTM.dev), used when QUIVER_<product> is "hosted".
# Sourced by system/store, which defines ROOT, today, and die.
#
# Hosted Quiver MCP tools, checked 2026-11-29:
#   get_context, list_competitors, get_competitor, get_competitive_intel, save_artifact,
#   update_artifact, list_artifacts, get_artifact, save_research_entry, create_task,
#   list_tasks, get_this_week, get_content_calendar, save_content, propose_context_update,
#   log_performance, log_content_metrics
# The job runner's allowed-tools list is quiver-tools.txt next to this file
# (never apply_context_update: context changes are proposals the person approves).
#
# Endpoint: POST <QUIVER_URL>/api/mcp, JSON-RPC 2.0 "tools/call", bearer token from
# "system/secret get quiver-<product>". All calls go through ${GTM_QUIVER_CURL:-curl}.
# The token is written to a private temp header file and never printed or put on argv.

qv_base() { # workspace base URL without a trailing slash
  local u
  u="$(gtm_product_var "$1" QUIVER_URL)"
  echo "${u%/}"
}

qv_unreachable() { echo "Quiver unreachable: $1" >&2; exit 3; }

# qv_bug <tool> <args-json> <message> [response]: Quiver answered, but not as expected. Drafts a
# section in knowledge/quiver-feedback.md (system/quiver-feedback draft redacts it, dedupes it,
# and follows QUIVER_FEEDBACK), then exits 3 like any other Quiver failure. Auth and network
# errors never come here: they already print a fix.
qv_bug() {
  "$ROOT/system/quiver-feedback" draft --tool "$1" --request "$2" --error "$3" --response "${4:-$3}" \
    </dev/null >/dev/null 2>&1 || true
  qv_unreachable "$3"
}

qv_auth_error() { # exit 0 when a server message is about the token or access
  printf '%s' "$1" | grep -qiE 'unauthori[sz]ed|forbidden|authenticat|invalid (api )?key|token|permission|access denied|401|403'
}

# qv_call <product> <tool> [json-args] -> prints the tool's text result. Exits 3 on failure.
qv_call() {
  local p="$1" tool="$2" args="${3:-}" base token tmp out rc text err
  [ -n "$args" ] || args='{}'
  base="$(qv_base "$p")"
  [ -n "$base" ] || qv_unreachable "no workspace URL; set QUIVER_URL_$(gtm_varname "$p") in os.conf"
  if ! token="$("$ROOT/system/secret" get "quiver-$p" 2>/dev/null)" || [ -z "$token" ]; then
    qv_unreachable "no token for $p; store it with system/secret set quiver-$p"
  fi
  tmp="$(mktemp -d)" || qv_unreachable "cannot create a temp dir"
  chmod 700 "$tmp"
  printf 'Authorization: Bearer %s\n' "$token" > "$tmp/h"
  unset token
  jq -cn --arg t "$tool" --argjson a "$args" \
    '{jsonrpc:"2.0",id:1,method:"tools/call",params:{name:$t,arguments:$a}}' > "$tmp/b" \
    || { rm -rf "$tmp"; die "bad arguments for $tool"; }
  out="$("${GTM_QUIVER_CURL:-curl}" -sS -f -m 60 -X POST "$base/api/mcp" \
    -H @"$tmp/h" \
    -H 'Content-Type: application/json' \
    -H 'Accept: application/json, text/event-stream' \
    --data-binary @"$tmp/b" 2>"$tmp/e")"
  rc=$?
  err="$(head -c 200 "$tmp/e" | tr '\n' ' ')"
  rm -rf "$tmp"
  if [ "$rc" -ne 0 ]; then
    case "$rc" in
      22) qv_unreachable "the server refused the request (check the token with system/secret set quiver-$p and the workspace URL) $err" ;;
      *) qv_unreachable "curl exit $rc $err" ;;
    esac
  fi
  # Responses come as SSE ("data: {...}") or plain JSON.
  if printf '%s\n' "$out" | grep -q '^data: '; then
    out="$(printf '%s\n' "$out" | sed -n 's/^data: //p' | tail -n 1)"
  fi
  printf '%s' "$out" | jq -e . >/dev/null 2>&1 \
    || qv_bug "$tool" "$args" "unreadable response from $base" "$(printf '%s' "$out" | head -c 500)"
  err="$(printf '%s' "$out" | jq -r '.error.message // empty')"
  if [ -n "$err" ]; then
    qv_auth_error "$err" && qv_unreachable "$err"
    qv_bug "$tool" "$args" "$err" "$(printf '%s' "$out" | jq -c '.error' 2>/dev/null)"
  fi
  text="$(printf '%s' "$out" | jq -r '[.result.content[]? | select(.type == "text") | .text] | join("\n")')"
  if [ "$(printf '%s' "$out" | jq -r '.result.isError // false')" = true ]; then
    qv_auth_error "$text" && qv_unreachable "$tool failed: $(printf '%s' "$text" | head -c 200)"
    qv_bug "$tool" "$args" "$tool failed: $(printf '%s' "$text" | head -c 200)" "$(printf '%s' "$text" | head -c 500)"
  fi
  printf '%s' "$text"
}

quiver_context() {
  local ctx
  ctx="$(qv_call "$1" get_context)" || exit 3
  printf '%s' "$ctx" | jq -e 'type == "object"' >/dev/null 2>&1 \
    || qv_unreachable "get_context returned no context; finish onboarding at https://www.quivergtm.dev/"
  printf '%s' "$ctx" | jq -r '
    def field($name; v):
      if (v // "") == "" or v == [] then empty
      else "### \($name)\n\(if (v|type) == "array" then (v | map("- " + (if type == "string" then . else tostring end)) | join("\n")) elif (v|type) == "string" then v else (v|tostring) end)\n"
      end;
    "## Quiver context v\(.version // "?") (updated \((.createdAt // "")[:10]))\n",
    field("Positioning statement"; .positioningStatement),
    field("Product category"; .productCategory),
    field("ICP"; .icpDefinition),
    field("Core problem"; .coreProblem),
    field("Key differentiators"; .keyDifferentiators),
    field("Messaging pillars"; .messagingPillars),
    field("Why alternatives fall short"; .whyAlternativesFallShort),
    field("Competitive landscape"; .competitiveLandscape),
    field("Customer language"; .customerLanguage),
    field("Proof points"; .proofPoints),
    field("Business model"; .businessModel),
    field("Brand voice"; .brandVoice),
    field("Words to use"; .wordsToUse),
    field("Words to avoid"; .wordsToAvoid),
    field("Active hypotheses"; .activeHypotheses)
  '
}

# Report artifacts are titled "<job> <product> <YYYY-MM-DD>".
qv_list_reports() { # qv_list_reports <product> <job> -> JSON array of matching artifacts, newest first
  local list
  list="$(qv_call "$1" list_artifacts '{"limit":100}')" || exit 3
  printf '%s' "$list" | jq -c --arg pre "$2 $1 " '
    (if type == "array" then . else (.artifacts // .items // []) end)
    | map(select((.title // "") | startswith($pre)))
    | sort_by(.created_at // .createdAt // .title) | reverse' 2>/dev/null \
    || qv_bug list_artifacts '{"limit":100}' "list_artifacts returned an unexpected shape" "$(printf '%s' "$list" | head -c 500)"
}

qv_id_from() { # pull an id from a tool result (JSON or text)
  local id
  id="$(printf '%s' "$1" | jq -r '.id // .artifact.id // .data.id // empty' 2>/dev/null)"
  [ -n "$id" ] || id="$(printf '%s' "$1" | grep -oE '[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}' | head -n 1)"
  echo "$id"
}

quiver_save_report() {
  local p="$1" job="$2" src="$3" title existing id out args
  title="$job $p $(today)"
  existing="$(qv_list_reports "$p" "$job")" || exit 3
  id="$(printf '%s' "$existing" | jq -r --arg t "$title" 'map(select(.title == $t)) | .[0].id // empty')"
  if [ -n "$id" ]; then
    args="$(jq -cn --arg id "$id" --rawfile c "$src" '{artifact_id:$id, content:$c}')"
    qv_call "$p" update_artifact "$args" >/dev/null || exit 3
  else
    args="$(jq -cn --arg t "$title" --arg j "$job" --rawfile c "$src" \
      '{title:$t, type:"other", content:$c, skill_used:$j}')"
    out="$(qv_call "$p" save_artifact "$args")" || exit 3
    id="$(qv_id_from "$out")"
    [ -n "$id" ] || qv_bug save_artifact "$(jq -cn --arg t "$title" --arg j "$job" '{title:$t, type:"other", content:"(report text)", skill_used:$j}')" \
      "save_artifact did not return an artifact id" "$(printf '%s' "$out" | head -c 500)"
  fi
  echo "$(qv_base "$p")/artifacts/$id"
}

quiver_prior_report() {
  local p="$1" job="$2" list id
  list="$(qv_list_reports "$p" "$job")" || exit 3
  id="$(printf '%s' "$list" | jq -r '.[0].id // empty')"
  [ -z "$id" ] || echo "$(qv_base "$p")/artifacts/$id"
}

quiver_add_task() {
  local p="$1" title="$2" due="$3" url="$4" args
  args="$(jq -cn --arg t "$title" --arg d "$due" --arg u "$url" \
    '{title:$t, due_date:$d} + (if $u == "" then {} else {description:$u} end)')"
  qv_call "$p" create_task "$args" >/dev/null || exit 3
}

quiver_tasks() {
  local list
  list="$(qv_call "$1" list_tasks)" || exit 3
  printf '%s' "$list" | jq -r '
    (if type == "array" then . else (.tasks // .items // []) end)[]
    | (.title // "untitled") + (if ((.due_date // .dueDate // "") | length) > 0 then " (due \((.due_date // .dueDate)[:10]))" else "" end)' 2>/dev/null \
    || qv_bug list_tasks '{}' "list_tasks returned an unexpected shape" "$(printf '%s' "$list" | head -c 500)"
}

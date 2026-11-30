#!/usr/bin/env bash
# Fake curl for hosted Quiver tests. Set GTM_QUIVER_CURL to this file.
# Reads the JSON-RPC body (--data-binary @file or -d) and the header file (-H @file),
# logs one line per call to $QUIVER_MOCK_LOG, and answers like the MCP endpoint (SSE).
# Canned tool results: $QUIVER_MOCK_DIR/<tool>.json, else tests/fixtures/quiver/<tool>.json, else {}.
# QUIVER_MOCK_ERROR=<message> answers with a JSON-RPC error instead.
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
body="" auth="" url=""
while [ "$#" -gt 0 ]; do
  case "$1" in
    --data-binary|-d)
      case "$2" in @*) body="$(cat "${2#@}")" ;; *) body="$2" ;; esac
      shift 2 ;;
    -H)
      case "$2" in @*) auth="$(grep -i '^Authorization:' "${2#@}")" ;; Authorization:*) auth="$2" ;; esac
      shift 2 ;;
    -m|--max-time|-o|-w|-X) shift 2 ;;
    http*) url="$1"; shift ;;
    *) shift ;;
  esac
done
tool="$(printf '%s' "$body" | jq -r '.params.name // empty')"
args="$(printf '%s' "$body" | jq -c '.params.arguments // {}')"
[ -n "${QUIVER_MOCK_LOG:-}" ] && printf 'tool=%s url=%s auth=%s args=%s\n' "$tool" "$url" "$auth" "$args" >> "$QUIVER_MOCK_LOG"
if [ -n "${QUIVER_MOCK_ERROR:-}" ]; then
  printf 'event: message\ndata: %s\n\n' "$(jq -cn --arg m "$QUIVER_MOCK_ERROR" '{jsonrpc:"2.0",id:1,error:{code:-32001,message:$m}}')"
  exit 0
fi
f="${QUIVER_MOCK_DIR:-/nonexistent}/$tool.json"
[ -f "$f" ] || f="$HERE/quiver/$tool.json"
if [ -f "$f" ]; then text="$(cat "$f")"; else text="{}"; fi
printf 'event: message\ndata: %s\n\n' "$(jq -cn --arg t "$text" '{jsonrpc:"2.0",id:1,result:{content:[{type:"text",text:$t}]}}')"

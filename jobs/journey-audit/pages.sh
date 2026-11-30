#!/usr/bin/env bash
# Page and score state for journey-audit. Pure bookkeeping: the only network calls are GETs through
# system/fetch (GTM_JA_FETCH overrides the fetch command, for tests).
#
# Usage:
#   jobs/journey-audit/pages.sh check <state-dir>
#       For every page recorded from earlier walks, fetch it, hash its visible text, and compare.
#       Prints one line per page: <changed|unchanged|error><TAB><stage><TAB><url>. A page whose visible
#       text is under 200 characters (a page that renders in JavaScript) or that fails to load is "error".
#   jobs/journey-audit/pages.sh last <state-dir>
#       The newest walked score per stage, in journey order: <stage><TAB><score><TAB><seconds><TAB><date>.
#   jobs/journey-audit/pages.sh record <state-dir> <walk.tsv> <YYYY-MM-DD>
#       Read the session's walk file (one line per walked stage: <stage><TAB><score 1-5><TAB><seconds or ->
#       <TAB><url> [<url>...]; lines starting with # are ignored), hash each page, replace that stage's
#       rows in <state-dir>/pages.tsv, and append one row per stage to <state-dir>/scores.tsv. Lines with an
#       unknown stage, a score outside 1 to 5, or a URL that is not http(s) are skipped with a warning.
#
# State files (tab-separated, no header):
#   pages.tsv   <stage> <url> <hash> <date>
#   scores.tsv  <date> <stage> <score> <seconds>
# Exit: 0 ok, 2 bad usage.
set -uo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="${GTM_ROOT:-$(cd "$HERE/../.." && pwd)}"
FETCH="${GTM_JA_FETCH:-$ROOT/system/fetch}"
STAGES="Discovery|First Impression|Onboarding Setup|First Value|Adoption|Expansion|Advocacy"
TAB="$(printf '\t')"

usage() { sed -n '2,21p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//' >&2; exit 2; }

valid_stage() {
  local IFS='|' s
  for s in $STAGES; do [ "$s" = "$1" ] && return 0; done
  return 1
}

# page_hash <url>: checksum of the page's visible text, or exit 1 when it cannot be measured.
page_hash() {
  local body text
  body="$("$FETCH" "$1" 2>/dev/null)" || return 1
  text="$(printf '%s' "$body" | perl -0777 -pe 's/<(script|style|noscript)\b.*?<\/\1>//gis; s/<[^>]*>/ /gs; s/&[a-z#0-9]+;/ /gi; s/\s+/ /g; s/^ //; s/ $//')"
  [ "${#text}" -ge 200 ] || return 1
  printf '%s' "$text" | cksum | awk '{ print $1 "-" $2 }'
}

cmd="${1:-}"; dir="${2:-}"
[ -n "$cmd" ] && [ -n "$dir" ] || usage

case "$cmd" in
  check)
    [ -f "$dir/pages.tsv" ] || exit 0
    while IFS="$TAB" read -r stage url old _date; do
      [ -n "$url" ] || continue
      if new="$(page_hash "$url")"; then
        if [ "$new" = "$old" ]; then echo "unchanged${TAB}${stage}${TAB}${url}"; else echo "changed${TAB}${stage}${TAB}${url}"; fi
      else
        echo "error${TAB}${stage}${TAB}${url}"
      fi
    done < "$dir/pages.tsv"
    ;;
  last)
    [ -f "$dir/scores.tsv" ] || exit 0
    old_ifs="$IFS"; IFS='|'
    for s in $STAGES; do
      IFS="$old_ifs"
      awk -F'\t' -v s="$s" '$2 == s { row = $2 "\t" $3 "\t" $4 "\t" $1 } END { if (row != "") print row }' "$dir/scores.tsv"
      IFS='|'
    done
    IFS="$old_ifs"
    ;;
  record)
    walk="${3:-}"; day="${4:-}"
    [ -f "$walk" ] || { echo "pages.sh: no walk file $walk" >&2; exit 2; }
    [[ "$day" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] || usage
    mkdir -p "$dir"
    touch "$dir/pages.tsv" "$dir/scores.tsv"
    stages=0; pages=0; failed=0
    while IFS="$TAB" read -r stage score secs urls; do
      case "$stage" in ''|'#'*) continue ;; esac
      if ! valid_stage "$stage"; then echo "skipped line: unknown stage '$stage'" >&2; continue; fi
      if ! [[ "$score" =~ ^[1-5]$ ]]; then echo "skipped $stage: score '$score' is not 1 to 5" >&2; continue; fi
      [[ "$secs" =~ ^[0-9]+$ ]] || secs="-"
      # Replace this stage's pages.
      awk -F'\t' -v s="$stage" '$1 != s' "$dir/pages.tsv" > "$dir/pages.tsv.tmp.$$"
      for u in $urls; do
        case "$u" in http://*|https://*) ;; *) echo "skipped url '$u' ($stage): not http(s)" >&2; continue ;; esac
        if h="$(page_hash "$u")"; then
          printf '%s\t%s\t%s\t%s\n' "$stage" "$u" "$h" "$day" >> "$dir/pages.tsv.tmp.$$"
          pages=$((pages + 1))
        else
          # Kept with no hash, so the next check reports it as changed or error and its stage is walked.
          printf '%s\t%s\t%s\t%s\n' "$stage" "$u" "none" "$day" >> "$dir/pages.tsv.tmp.$$"
          failed=$((failed + 1))
        fi
      done
      mv "$dir/pages.tsv.tmp.$$" "$dir/pages.tsv"
      printf '%s\t%s\t%s\t%s\n' "$day" "$stage" "$score" "$secs" >> "$dir/scores.tsv"
      stages=$((stages + 1))
    done < "$walk"
    echo "journey-audit state: $stages stage(s) recorded, $pages page(s) hashed, $failed not measurable."
    ;;
  *) usage ;;
esac

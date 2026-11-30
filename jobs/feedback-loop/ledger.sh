#!/usr/bin/env bash
# Feedback records for feedback-loop in files mode: list them, check their linked work, count themes.
# A record is one file, outputs/feedback/<product>/<YYYY-MM-DD>-<slug>.md, with front matter:
#   title, date (YYYY-MM-DD), type (bug|feature|docs|dx|idea|praise), theme (kebab-case slug),
#   source (URL or path), public (yes|no), status (new|offered|routed|shipped|closed|kept),
#   work (tracker URL or none), shipped (YYYY-MM-DD or none)
#
# Usage:
#   jobs/feedback-loop/ledger.sh list <dir>
#       One line per record: status, type, theme, date, work, public, file, title (tab-separated).
#   jobs/feedback-loop/ledger.sh check-work <dir>
#       For each routed record whose work is a GitHub issue or pull request, ask gh (read only) whether
#       it shipped: <shipped|open|not-shipped|unknown><TAB><file><TAB><work>. Other trackers print
#       "unknown" (the session checks them with a connector).
#   jobs/feedback-loop/ledger.sh trends <dir> <YYYY-MM-DD>
#       Per theme, records of every type except praise: theme, total, this week, prior week, last seen,
#       rising (tab-separated, rising first, then total). This week is the 7 days ending on the date;
#       prior week the 7 before. Rising: this week 2 or more and more than the prior week.
# Exit: 0 ok (no records prints nothing), 2 bad usage.
set -uo pipefail

usage() { sed -n '2,19p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//' >&2; exit 2; }

# _days DATE: days since 1970-01-01 for a YYYY-MM-DD date (BSD date, then GNU date); empty if unreadable.
_days() {
  local s
  s="$(date -j -u -f %Y-%m-%d "$1" +%s 2>/dev/null || date -u -d "$1" +%s 2>/dev/null)" || return 0
  [ -n "$s" ] && echo $(( s / 86400 ))
}

# rows DIR: the list output.
rows() {
  local f
  for f in "$1"/*.md; do
    [ -f "$f" ] || continue
    awk -v file="$f" '
      NR == 1 && $0 != "---" { exit }
      NR > 1 && $0 == "---" { done = 1; exit }
      NR > 1 {
        k = $0; sub(/:.*/, "", k)
        v = $0; sub(/^[^:]*:[ \t]*/, "", v); gsub(/^["\047]|["\047]$/, "", v); gsub(/\t/, " ", v)
        f[k] = v
      }
      END {
        if (!done) exit
        st = (f["status"] == "" ? "new" : f["status"]); w = (f["work"] == "" ? "none" : f["work"])
        th = (f["theme"] == "" ? "other" : f["theme"]); pub = (f["public"] == "" ? "no" : f["public"])
        # Every field non-empty: read with a tab IFS collapses empty fields and shifts the rest.
        ty = (f["type"] == "" ? "unknown" : f["type"]); dt = (f["date"] == "" ? "none" : substr(f["date"], 1, 10))
        ti = (f["title"] == "" ? "untitled" : f["title"])
        printf "%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n", st, ty, th, dt, w, pub, file, ti
      }
    ' "$f"
  done
}

cmd="${1:-}"; dir="${2:-}"
[ -n "$cmd" ] && [ -n "$dir" ] || usage

case "$cmd" in
  list) rows "$dir" ;;
  check-work)
    rows "$dir" | while IFS="$(printf '\t')" read -r st _type _theme _date work _pub file _title; do
      [ "$st" = routed ] || continue
      case "$work" in
        https://github.com/*/*/issues/[0-9]*)
          out="$(gh issue view "$work" --json state,stateReason --jq '.state + " " + (.stateReason // "")' 2>/dev/null)" || out=""
          case "$out" in
            "CLOSED COMPLETED"*) r=shipped ;;
            CLOSED*) r=not-shipped ;;
            OPEN*) r=open ;;
            *) r=unknown ;;
          esac ;;
        https://github.com/*/*/pull/[0-9]*)
          out="$(gh pr view "$work" --json state --jq .state 2>/dev/null)" || out=""
          case "$out" in MERGED) r=shipped ;; CLOSED) r=not-shipped ;; OPEN) r=open ;; *) r=unknown ;; esac ;;
        *) r=unknown ;;
      esac
      printf '%s\t%s\t%s\n' "$r" "$file" "$work"
    done
    ;;
  trends)
    asof="${3:-}"
    [[ "$asof" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] || usage
    now="$(_days "$asof")"
    [ -n "$now" ] || usage
    rows "$dir" | while IFS="$(printf '\t')" read -r _st type theme d _rest; do
      [ "$type" = praise ] && continue
      dd="$(_days "$d")"
      [ -n "$dd" ] || continue
      printf '%s\t%s\t%s\n' "$theme" "$((now - dd))" "$d"
    done | awk -F'\t' '
      $2 >= 0 {
        t[$1]++
        if ($2 < 7) w[$1]++
        else if ($2 < 14) p[$1]++
        if ($3 > last[$1]) last[$1] = $3
      }
      END {
        for (k in t) {
          r = ((w[k] + 0) >= 2 && (w[k] + 0) > (p[k] + 0)) ? "rising" : "-"
          printf "%s\t%d\t%d\t%d\t%s\t%s\n", k, t[k], w[k] + 0, p[k] + 0, last[k], r
        }
      }' | sort -t "$(printf '\t')" -k6,6r -k2,2nr
    ;;
  *) usage ;;
esac

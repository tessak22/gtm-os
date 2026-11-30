#!/usr/bin/env bash
# The early adopter roster for early-adopters: a markdown table the person keeps in
# outputs/early-adopters/<product>/roster.md (gitignored with the rest of outputs/).
# Columns, in order (the header row names them; extra columns after Notes are ignored):
#   ID | Name | Company | Tier | Joined | Last touch | Feedback | Sessions | Case study | TAB | Notes
#   Tier: alpha | beta | advocate | tab-only. Dates: YYYY-MM-DD. Feedback and Sessions: counts.
#   Case study: not-yet | candidate | asked | published | declined. TAB: no | candidate | invited | member.
# Names never leave this script: no output line carries the Name or Notes column.
#
# Usage:
#   jobs/early-adopters/roster.sh list <roster>
#       One line per member: id, company, tier, joined, last touch, feedback, sessions, case study, tab.
#       An empty cell prints as "-".
#   jobs/early-adopters/roster.sh quiet <roster> <YYYY-MM-DD> [days]
#       Members whose latest touch (Last touch, else Joined) is at least <days> (default 21) old:
#       id, days quiet, basis date, tier, company. Most days quiet first. Members with no date are skipped.
#   jobs/early-adopters/roster.sh candidates <roster> <YYYY-MM-DD>
#       case-study<TAB>id: case study not-yet or empty, Feedback >= 2, Sessions >= 2, last touch within 14 days.
#       tab<TAB>id: TAB no or empty, and Feedback >= 3, or Feedback >= 2 with Sessions >= 2.
#   jobs/early-adopters/roster.sh tab-members <roster>
#       The number of members with TAB member.
#   jobs/early-adopters/roster.sh tab-due <YYYY-MM-DD> [days]
#       The next quarter's key (YYYY-Qn) when its first day is within <days> (default 21) after the date.
# Exit: 0 ok (an empty or missing roster prints nothing, or 0 for tab-members), 2 bad usage.
set -uo pipefail

usage() { awk 'NR > 1 && !/^#/ { exit } NR > 1 { sub(/^# ?/, ""); print }' "${BASH_SOURCE[0]}" >&2; exit 2; }

# _days DATE: days since 1970-01-01 for a YYYY-MM-DD date (BSD date, then GNU date); empty if unreadable.
_days() {
  local s
  [[ "${1:-}" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] || return 0
  s="$(date -j -u -f %Y-%m-%d "$1" +%s 2>/dev/null || date -u -d "$1" +%s 2>/dev/null)" || return 0
  [ -n "$s" ] && echo $(( s / 86400 ))
}

# rows ROSTER: tab-separated id, company, tier, joined, last, feedback, sessions, case, tab (no names).
# An empty cell prints as "-", so no field is ever empty (read with IFS=tab would merge empty fields).
rows() {
  [ -f "$1" ] || return 0
  awk '
    function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); gsub(/\t/, " ", s); return s }
    function f(s) { s = trim(s); return (s == "" ? "-" : s) }
    /^```/ { fence = !fence; next }
    fence || !/^\|/ { next }
    {
      n = split($0, c, "|")
      if (!hdr) {
        for (i = 2; i < n; i++) { h = tolower(trim(c[i])); col[h] = i }
        if (("id" in col) && ("tier" in col)) hdr = 1
        next
      }
      id = trim(c[col["id"]])
      if (id == "" || id ~ /^-+$/ || id ~ /^:?-+:?$/) next
      printf "%s\t%s\t%s\t%s\t%s\t%d\t%d\t%s\t%s\n", id, f(c[col["company"]]), tolower(f(c[col["tier"]])), \
        f(c[col["joined"]]), f(c[col["last touch"]]), trim(c[col["feedback"]]) + 0, trim(c[col["sessions"]]) + 0, \
        tolower(f(c[col["case study"]])), tolower(f(c[col["tab"]]))
    }
  ' "$1"
}

cmd="${1:-}"
case "$cmd" in
  list)
    [ -n "${2:-}" ] || usage
    rows "$2" ;;
  quiet)
    [ -n "${2:-}" ] && [ -n "${3:-}" ] || usage
    now="$(_days "$3")"; [ -n "$now" ] || usage
    limit="${4:-21}"; [[ "$limit" =~ ^[0-9]+$ ]] || usage
    rows "$2" | while IFS="$(printf '\t')" read -r id company tier joined last _f _s _c _t; do
      basis="$last"; [ -n "$(_days "$basis")" ] || basis="$joined"
      d="$(_days "$basis")"; [ -n "$d" ] || continue
      q=$((now - d))
      [ "$q" -ge "$limit" ] && printf '%s\t%s\t%s\t%s\t%s\n' "$id" "$q" "$basis" "$tier" "$company"
    done | sort -t "$(printf '\t')" -k2,2nr
    ;;
  candidates)
    [ -n "${2:-}" ] && [ -n "${3:-}" ] || usage
    now="$(_days "$3")"; [ -n "$now" ] || usage
    rows "$2" | while IFS="$(printf '\t')" read -r id _company _tier _joined last fb ss cs tab; do
      d="$(_days "$last")"
      case "$cs" in -|not-yet)
        if [ "$fb" -ge 2 ] && [ "$ss" -ge 2 ] && [ -n "$d" ] && [ $((now - d)) -le 14 ]; then printf 'case-study\t%s\n' "$id"; fi ;;
      esac
      case "$tab" in -|no)
        if [ "$fb" -ge 3 ] || { [ "$fb" -ge 2 ] && [ "$ss" -ge 2 ]; }; then printf 'tab\t%s\n' "$id"; fi ;;
      esac
    done
    ;;
  tab-members)
    [ -n "${2:-}" ] || usage
    rows "$2" | awk -F'\t' '$9 == "member" { n++ } END { print n + 0 }' ;;
  tab-due)
    [ -n "${2:-}" ] || usage
    now="$(_days "$2")"; [ -n "$now" ] || usage
    within="${3:-21}"; [[ "$within" =~ ^[0-9]+$ ]] || usage
    y="${2%%-*}"; m="${2#*-}"; m="$((10#${m%%-*}))"
    q=$(( (m - 1) / 3 + 2 ))
    if [ "$q" -gt 4 ]; then q=1; y=$((y + 1)); fi
    start="$(printf '%s-%02d-01' "$y" $(( (q - 1) * 3 + 1 )))"
    s="$(_days "$start")"
    if [ -n "$s" ] && [ $((s - now)) -le "$within" ]; then printf '%s-Q%s\n' "$y" "$q"; fi
    ;;
  *) usage ;;
esac

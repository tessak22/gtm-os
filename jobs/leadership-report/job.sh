# shellcheck shell=bash disable=SC2034  # SCHEDULE, PROMPT, ALLOWED_TOOLS, NO_SESSION are read by system/run-job
# leadership-report: plain-facts review for a manager or exec, in two modes.
#   monthly    the previous calendar month against the month before it. Runs in the first-Monday week
#              of each month (the first Monday through the Sunday after it).
#   quarterly  the business impact report: the previous quarter against the quarter before it, tied to
#              the Five Key Numbers, the journey stages, time to value, and written targets. Runs in the
#              second-Monday week of January, April, July, and October, a week after that month's
#              monthly report, so the two save as separate reports.
# Sourced by system/run-job from the repo root, with GTM_PRODUCT, GTM_STORE_MODE, and GTM_RUN_DATE exported.
# Scheduled every Monday; any other week is a no-op: NO_SESSION with one line, no session, no decision.
# To run late for a missed period: LEADERSHIP_RUN_ANYWAY=1 FORCE=1 system/run-job leadership-report
# (add LEADERSHIP_MODE=quarterly for the business impact report on the previous full quarter).
# Writes: one saved report through the store, one Decisions block. Edits no files.
# Optional read-only analytics and CRM connectors: list their tool names in os.conf as TOOLS_leadership_report="...".

SCHEDULE="weekly 1 09:50"

# _lr_date DATE OFFSET FORMAT: DATE (YYYY-MM-DD) moved by OFFSET days (+N or -N), printed with FORMAT.
# BSD date (macOS) first, then GNU date (Linux).
_lr_date() {
  date -j -v"$2"d -f %Y-%m-%d "$1" "+$3" 2>/dev/null || date -d "$1 $2 days" "+$3" 2>/dev/null
}

# _lr_qstart DATE: the first day of DATE's calendar quarter (YYYY-MM-01).
_lr_qstart() {
  local y="${1%%-*}" m
  m="${1#*-}"; m="$((10#${m%%-*}))"
  printf '%s-%02d-01' "$y" "$(( (m - 1) / 3 * 3 + 1 ))"
}

LR_DATE="${GTM_RUN_DATE:-$(date +%F)}"
LR_PRODUCT="${GTM_PRODUCT:-all}"

LR_OK=0
if [[ "$LR_DATE" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] && [ "$(_lr_date "$LR_DATE" +0 %F)" = "$LR_DATE" ]; then
  LR_OK=1
fi

LR_MODE=""
if [ "$LR_OK" -eq 1 ]; then
  # First Monday of the month: day 1 plus (8 - weekday of day 1) mod 7.
  LR_FIRST="${LR_DATE%-*}-01"
  LR_DOW1="$(_lr_date "$LR_FIRST" +0 %u)"
  LR_FIRST_MON="$(_lr_date "$LR_FIRST" "+$(( (8 - LR_DOW1) % 7 ))" %F)"
  LR_WEEK_END="$(_lr_date "$LR_FIRST_MON" +6 %F)"
  LR_SECOND_END="$(_lr_date "$LR_FIRST_MON" +13 %F)"
  LR_MONTH="$((10#$(_lr_date "$LR_DATE" +0 %m)))"
  if [[ ! "$LR_DATE" < "$LR_FIRST_MON" ]] && [[ ! "$LR_DATE" > "$LR_WEEK_END" ]]; then
    LR_MODE="monthly"
  elif [ $(( (LR_MONTH - 1) % 3 )) -eq 0 ] && [[ "$LR_DATE" > "$LR_WEEK_END" ]] && [[ ! "$LR_DATE" > "$LR_SECOND_END" ]]; then
    LR_MODE="quarterly"
  fi
  if [ "${LEADERSHIP_RUN_ANYWAY:-0}" = 1 ]; then
    case "${LEADERSHIP_MODE:-}" in
      quarterly) LR_MODE="quarterly" ;;
      monthly) LR_MODE="monthly" ;;
      *) [ -n "$LR_MODE" ] || LR_MODE="monthly" ;;
    esac
  fi
  if [ "$LR_MODE" = quarterly ]; then
    # Reporting period: the previous full quarter, and the quarter before it for comparison.
    LR_PERIOD_END="$(_lr_date "$(_lr_qstart "$LR_DATE")" -1 %F)"
    LR_PERIOD_START="$(_lr_qstart "$LR_PERIOD_END")"
    LR_PREV_END="$(_lr_date "$LR_PERIOD_START" -1 %F)"
    LR_PREV_START="$(_lr_qstart "$LR_PREV_END")"
    _lr_m="${LR_PERIOD_START#*-}"; LR_PERIOD="Q$(( (10#${_lr_m%%-*} + 2) / 3 )) ${LR_PERIOD_START%%-*}"
    _lr_m="${LR_PREV_START#*-}"; LR_PREV="Q$(( (10#${_lr_m%%-*} + 2) / 3 )) ${LR_PREV_START%%-*}"
    unset _lr_m
  else
    # Reporting period: the previous calendar month, and the month before it for comparison.
    LR_PERIOD="$(_lr_date "$LR_FIRST" -1 '%B %Y')"
    LR_PERIOD_END="$(_lr_date "$LR_FIRST" -1 %F)"
    LR_PERIOD_START="${LR_PERIOD_END%-*}-01"
    LR_PREV_END="$(_lr_date "$LR_PERIOD_START" -1 %F)"
    LR_PREV_START="${LR_PREV_END%-*}-01"
    LR_PREV="$(_lr_date "$LR_PERIOD_START" -1 '%B %Y')"
  fi
fi

if [ "$LR_OK" -ne 1 ]; then
  NO_SESSION=1
  WORK() { echo "failure: leadership-report could not read the run date '$LR_DATE' (expected YYYY-MM-DD)"; return 1; }
elif [ -z "$LR_MODE" ]; then
  NO_SESSION=1
  WORK() { echo "leadership-report $LR_PRODUCT: not the first Monday (or the second Monday of a quarter)"; }
else
  if [ "$LR_MODE" = quarterly ]; then
    LR_TITLE="Business Impact Report $LR_PERIOD"
  else
    LR_TITLE="Leadership Report $LR_PERIOD"
  fi
  PROMPT="Run headless, now. Load the job-conventions skill, then the leadership-report skill, and follow both exactly. \
Product: $LR_PRODUCT. Mode: $LR_MODE. Title: $LR_TITLE. Reporting period: $LR_PERIOD ($LR_PERIOD_START to $LR_PERIOD_END), compared with $LR_PREV. \
Analytics and CRM connectors are reads only. Your only write is saving this report through the store (one report per period; \
a rerun replaces it). Edit no other files. Never post, publish, send, or merge. \
Finish by printing the Decisions block (exact pipe format) as the last thing."

  # Reads stay inside the repo: skills, this job, the profile (targets in strategy.md), knowledge, outputs
  # (weekly and monthly reports, feedback records), and memory.
  ALLOWED_TOOLS=("Skill" "Read(skills/**)" "Read(jobs/leadership-report/**)" "Read(jobs/weekly-report/metrics.md)" "Read(profile/**)" "Read(knowledge/**)" "Read(outputs/**)"
    "Read(memory/**)" "Glob(./**)" "Grep(./**)" "Bash(date *)" "Bash(system/store *)")
  # Optional read-only connectors the person lists in os.conf.
  for _lr_t in ${TOOLS_leadership_report:-}; do ALLOWED_TOOLS+=("$_lr_t"); done
  unset _lr_t

  PRE() {
    echo "Run date: $LR_DATE. Product: $LR_PRODUCT. Store: ${GTM_STORE_MODE:-files}. Mode: $LR_MODE."
    echo "Reporting period: $LR_PERIOD ($LR_PERIOD_START to $LR_PERIOD_END). Previous period: $LR_PREV ($LR_PREV_START to $LR_PREV_END)."
    echo "Weekly reports to read: weekly-report reports dated $LR_PERIOD_START to $LR_PERIOD_END, plus the one dated the Monday after the period."
    if [ "$LR_MODE" = quarterly ]; then
      echo "Also read the monthly leadership reports for the three months of $LR_PERIOD (titled 'Leadership Report <Month YYYY>'; skip any 'Business Impact Report'), and the weekly reports of $LR_PREV for the comparison."
    fi
    if [ "${GTM_STORE_MODE:-files}" = quiver ]; then
      echo "Strategy and targets: read the 'Strategy and Targets' artifact through the store (list_artifacts, get_artifact)."
    elif [ ! -f "profile/$LR_PRODUCT/strategy.md" ]; then
      echo "Strategy and targets: profile/$LR_PRODUCT/strategy.md does not exist (the strategy skill writes it)."
    elif grep -qF '<!-- fill me in -->' "profile/$LR_PRODUCT/strategy.md"; then
      echo "Strategy and targets: profile/$LR_PRODUCT/strategy.md is still the template; every target is unknown."
    else
      echo "Strategy and targets: profile/$LR_PRODUCT/strategy.md (company stage, targets)."
    fi
    if [ -n "${TOOLS_leadership_report:-}" ]; then
      echo "Analytics and CRM connectors allowed (reads only): ${TOOLS_leadership_report}"
    else
      echo "Connectors: none configured. Build the numbers from the weekly reports only; revenue influence is unavailable."
    fi
  }
fi

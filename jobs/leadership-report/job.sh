# shellcheck shell=bash disable=SC2034  # SCHEDULE, PROMPT, ALLOWED_TOOLS, NO_SESSION are read by system/run-job
# leadership-report: monthly plain-facts review for a manager or exec.
# Sourced by system/run-job from the repo root, with GTM_PRODUCT, GTM_STORE_MODE, and GTM_RUN_DATE exported.
# Scheduled every Monday; it runs only in the first-Monday week of the month (the first Monday through
# the Sunday after it). Any other date is a no-op: NO_SESSION with one line, no session, no decision.
# To run late for a missed month: LEADERSHIP_RUN_ANYWAY=1 FORCE=1 system/run-job leadership-report
# Writes: one saved report through the store, one Decisions block. Edits no files.
# Optional read-only analytics connectors: list their tool names in os.conf as TOOLS_leadership_report="...".

SCHEDULE="weekly 1 09:50"

# _lr_date DATE OFFSET FORMAT: DATE (YYYY-MM-DD) moved by OFFSET days (+N or -N), printed with FORMAT.
# BSD date (macOS) first, then GNU date (Linux).
_lr_date() {
  date -j -v"$2"d -f %Y-%m-%d "$1" "+$3" 2>/dev/null || date -d "$1 $2 days" "+$3" 2>/dev/null
}

LR_DATE="${GTM_RUN_DATE:-$(date +%F)}"
LR_PRODUCT="${GTM_PRODUCT:-all}"

LR_OK=0
if [[ "$LR_DATE" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] && [ "$(_lr_date "$LR_DATE" +0 %F)" = "$LR_DATE" ]; then
  LR_OK=1
fi

LR_IN_WEEK=0
if [ "$LR_OK" -eq 1 ]; then
  # First Monday of the month: day 1 plus (8 - weekday of day 1) mod 7.
  LR_FIRST="${LR_DATE%-*}-01"
  LR_DOW1="$(_lr_date "$LR_FIRST" +0 %u)"
  LR_FIRST_MON="$(_lr_date "$LR_FIRST" "+$(( (8 - LR_DOW1) % 7 ))" %F)"
  LR_WEEK_END="$(_lr_date "$LR_FIRST_MON" +6 %F)"
  if [[ ! "$LR_DATE" < "$LR_FIRST_MON" ]] && [[ ! "$LR_DATE" > "$LR_WEEK_END" ]]; then
    LR_IN_WEEK=1
  fi
  # Reporting period: the previous calendar month, and the month before it for comparison.
  LR_PERIOD="$(_lr_date "$LR_FIRST" -1 '%B %Y')"
  LR_PERIOD_END="$(_lr_date "$LR_FIRST" -1 %F)"
  LR_PERIOD_START="${LR_PERIOD_END%-*}-01"
  LR_PREV_END="$(_lr_date "$LR_PERIOD_START" -1 %F)"
  LR_PREV_START="${LR_PREV_END%-*}-01"
  LR_PREV="$(_lr_date "$LR_PERIOD_START" -1 '%B %Y')"
fi

if [ "$LR_OK" -ne 1 ]; then
  NO_SESSION=1
  WORK() { echo "failure: leadership-report could not read the run date '$LR_DATE' (expected YYYY-MM-DD)"; return 1; }
elif [ "$LR_IN_WEEK" -ne 1 ] && [ "${LEADERSHIP_RUN_ANYWAY:-0}" != 1 ]; then
  NO_SESSION=1
  WORK() { echo "leadership-report $LR_PRODUCT: not the first Monday"; }
else
  PROMPT="Run headless, now. Load the job-conventions skill, then the leadership-report skill, and follow both exactly. \
Product: $LR_PRODUCT. Reporting period: $LR_PERIOD ($LR_PERIOD_START to $LR_PERIOD_END), compared with $LR_PREV. \
Analytics connectors are reads only. Your only write is saving this report through the store (one report per period; \
a rerun replaces it). Edit no other files. Never post, publish, send, or merge. \
Finish by printing the Decisions block (exact pipe format) as the last thing."

  # Reads stay inside the repo: skills, this job, the profile, knowledge, outputs (weekly reports), and memory.
  ALLOWED_TOOLS=("Skill" "Read(skills/**)" "Read(jobs/leadership-report/**)" "Read(profile/**)" "Read(knowledge/**)" "Read(outputs/**)"
    "Read(memory/**)" "Glob(./**)" "Grep(./**)" "Bash(date *)" "Bash(system/store *)")
  # Optional read-only connectors the person lists in os.conf.
  for _lr_t in ${TOOLS_leadership_report:-}; do ALLOWED_TOOLS+=("$_lr_t"); done
  unset _lr_t

  PRE() {
    echo "Run date: $LR_DATE. Product: $LR_PRODUCT. Store: ${GTM_STORE_MODE:-files}."
    echo "Reporting period: $LR_PERIOD ($LR_PERIOD_START to $LR_PERIOD_END). Previous period: $LR_PREV ($LR_PREV_START to $LR_PREV_END)."
    echo "Weekly reports to read: weekly-report reports dated $LR_PERIOD_START to $LR_PERIOD_END, plus the one dated the Monday after the period."
    if [ -n "${TOOLS_leadership_report:-}" ]; then
      echo "Analytics connectors allowed (reads only): ${TOOLS_leadership_report}"
    else
      echo "Analytics connectors: none configured. Build the numbers from the weekly reports only."
    fi
  }
fi

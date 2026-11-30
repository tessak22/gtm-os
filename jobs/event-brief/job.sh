# shellcheck shell=bash disable=SC2034  # SCHEDULE, PROMPT, ALLOWED_TOOLS are read by system/run-job
# event-brief: a rolling events calendar for planning ahead. Events up to EVENT_HORIZON_MONTHS out
# (os.conf, default 12), every open or announced CFP, and the planning deadlines in between
# (CFP close, early-bird, sponsor deadlines, travel booking), scored for attend, speak, or sponsor. Mondays.
# Sourced by system/run-job, which exports GTM_PRODUCT, GTM_STORE_MODE, GTM_RUN_DATE and adds store tools.
SCHEDULE="weekly 1 09:40"

eb_run_date="${GTM_RUN_DATE:-$(date +%F)}"
eb_fmt() { date -r "$1" "+$2" 2>/dev/null || date -d "@$1" "+$2"; }
eb_months="${EVENT_HORIZON_MONTHS:-12}"
[[ "$eb_months" =~ ^[0-9]+$ ]] && [ "$eb_months" -ge 1 ] && [ "$eb_months" -le 18 ] || eb_months=12

PROMPT="Run headless, now. Load the job-conventions skill, then the event-brief skill, and follow both exactly. \
Product: ${GTM_PRODUCT:-}. Store mode: ${GTM_STORE_MODE:-files}. Max 10 web search and fetch calls in total. \
Your only write is saving the report through the store (same-day rerun replaces it). \
Never register, submit, buy, or contact anyone. \
Finish by printing the Decisions block (exact pipe format) as the last thing, or the one-line silent output."

# Reads stay inside what the skill uses: skills, this job, the profile, and prior briefs; tasks come from
# system/store tasks. Web fetch stays open: event and CFP sites are found during the run.
ALLOWED_TOOLS=("Skill" "Read(skills/**)" "Read(jobs/event-brief/**)" "Read(profile/**)"
  "Read(outputs/reports/**)" "Glob(./**)"
  "Grep(skills/**)" "Grep(jobs/event-brief/**)" "Grep(profile/**)" "Grep(outputs/reports/**)"
  "Bash(date *)" "Bash(system/store *)"
  "WebSearch" "WebFetch")

PRE() {
  local now m n q from dom
  now="$(date -u +%s)"; m=2629746   # average month length in seconds
  echo "Local run date: $eb_run_date. This month: $(eb_fmt "$now" '%B %Y')."
  echo "Planning horizon: $eb_months months, through $(eb_fmt $((now + eb_months * m)) %F)."
  echo "Near window (searched every week): $(eb_fmt "$now" '%B %Y') to $(eb_fmt $((now + 3 * m)) '%B %Y')."
  # Beyond the near window, one 3-month slice per week, rotating by ISO week number, so the whole
  # horizon gets searched every few weeks and long-range events keep getting found and re-checked.
  n=$(( (eb_months - 3 + 2) / 3 ))
  if [ "$n" -ge 1 ]; then
    q=$(( 10#$(eb_fmt "$now" %V) % n ))
    from=$(( 3 + 3 * q ))
    echo "Far window this week: $(eb_fmt $((now + from * m)) '%B %Y') to $(eb_fmt $((now + (from + 3) * m)) '%B %Y')."
  fi
  dom="$(eb_fmt "$now" %d)"
  if [ "$((10#$dom))" -le 7 ]; then
    echo "Full sweep: yes (first Monday of the month: search the whole horizon, not one slice)."
  else
    echo "Full sweep: no."
  fi
}

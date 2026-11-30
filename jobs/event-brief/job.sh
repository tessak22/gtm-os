# shellcheck shell=bash disable=SC2034  # SCHEDULE, PROMPT, ALLOWED_TOOLS are read by system/run-job
# event-brief: events in the next 30 days and CFPs closing within 90 where the product's audience gathers,
# scored for attend, speak, or sponsor. Mondays.
# Sourced by system/run-job, which exports GTM_PRODUCT, GTM_STORE_MODE, GTM_RUN_DATE and adds store tools.
SCHEDULE="weekly 1 09:40"

eb_run_date="${GTM_RUN_DATE:-$(date +%F)}"
eb_fmt() { date -r "$1" "+$2" 2>/dev/null || date -d "@$1" "+$2"; }

PROMPT="Run headless, now. Load the job-conventions skill, then the event-brief skill, and follow both exactly. \
Product: ${GTM_PRODUCT:-}. Store mode: ${GTM_STORE_MODE:-files}. Max 6 web search and fetch calls in total. \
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
  local now dom next; now="$(date -u +%s)"; dom="$(eb_fmt "$now" %d)"
  next=$((now - (10#$dom - 1) * 86400 + 32 * 86400))   # day 1 of this month plus 32 days is always next month
  echo "Local run date: $eb_run_date. This month: $(eb_fmt "$now" %B). Next month: $(eb_fmt "$next" %B)."
  echo "Events window ends $(eb_fmt $((now + 2592000)) %F); CFP window ends $(eb_fmt $((now + 7776000)) %F)."
}

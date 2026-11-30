# shellcheck shell=bash disable=SC2034  # SCHEDULE, PROMPT, ALLOWED_TOOLS are read by system/run-job
# sponsorships: creators and newsletters whose audience matches the product's audience, published numbers only.
# Wednesdays. Research only; never contacts anyone.
# Sourced by system/run-job, which exports GTM_PRODUCT, GTM_STORE_MODE, GTM_RUN_DATE and adds store tools.
SCHEDULE="weekly 3 09:40"

sp_run_date="${GTM_RUN_DATE:-$(date +%F)}"

PROMPT="Run headless, now. Load the job-conventions skill, then the sponsorships skill, and follow both exactly. \
Product: ${GTM_PRODUCT:-}. Store mode: ${GTM_STORE_MODE:-files}. Max 6 web search and fetch calls in total. \
Your only write is saving the report through the store (same-day rerun replaces it). \
Never email, message, or contact anyone, and never spend. \
Finish by printing the Decisions block (exact pipe format) as the last thing, or the one-line silent output."

# Reads stay inside the repo: skills, this job, the profile, knowledge (known relationships), outputs (prior reports, tasks), and memory (exclusions).
ALLOWED_TOOLS=("Skill" "Read(skills/**)" "Read(jobs/sponsorships/**)" "Read(profile/**)"
  "Read(knowledge/**)" "Read(outputs/**)" "Read(memory/**)" "Glob(./**)" "Grep(./**)"
  "Bash(date *)" "Bash(system/store *)"
  "WebSearch" "WebFetch")

PRE() { echo "Local run date: $sp_run_date."; }

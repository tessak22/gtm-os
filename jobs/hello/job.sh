# shellcheck shell=bash disable=SC2034  # SCHEDULE, PROMPT, ALLOWED_TOOLS, NO_SESSION are read by system/run-job
# hello: a tiny job that proves the runner works, and the template for new jobs (/add-a-job copies it).
# Sourced by system/run-job from the repo root, with GTM_PRODUCT, GTM_STORE_MODE, and GTM_RUN_DATE exported.
# Not in ENABLED_JOBS by default. Run it by hand: system/run-job hello
#
# The job contract (every jobs/<name>/job.sh):
#   SCHEDULE        "daily HH:MM", "weekly <0-6, 0 = Sunday> HH:MM", or "every <minutes>"
#   PROMPT          the headless prompt for the session
#   ALLOWED_TOOLS   bash array of tools the session may use (the runner adds the store tools itself);
#                   Read scoped to repo paths, web reads through system/fetch, never raw curl
#   PRE()           optional; its output is appended to the prompt as facts
#   POST()          optional; runs after a successful run, once its decisions are saved
#   NEEDS_SECRETS   optional array of secret handles that must resolve before the run (fetch them in PRE)
#   JOB_TIMEOUT     optional seconds before the run is killed (default 3600)
#   FAIL_HINT       optional; added to a failure decision before the rerun suggestion
#   RUN_ONCE=1      optional; with product "all", run only for the first product
#   NO_SESSION=1    optional; no session: WORK() does the job, and a last line "failure: <reason>"
#                   on a non-zero exit becomes the failure reason

SCHEDULE="daily 09:00"

PROMPT="Run headless, now. Load the job-conventions skill, then the hello skill, and follow both exactly. \
Product: ${GTM_PRODUCT:-}. Store mode: ${GTM_STORE_MODE:-files}. \
Never post, publish, send, or contact anyone. \
Finish by printing the Decisions block (exact pipe format) as the last thing."

# Scope Read to the repo paths the job uses; never a bare "Read". Web jobs add "Bash(system/fetch *)",
# never raw curl.
ALLOWED_TOOLS=("Skill" "Read(skills/**)" "Read(jobs/hello/**)" "Read(profile/**)" "Glob(./**)" "Grep(./**)" "Bash(date *)")

# A real job needs a session: delete NO_SESSION and WORK below.
NO_SESSION=1

WORK() {
  local root evidence
  root="$(pwd)"
  evidence="file://$(printf '%s' "$root/jobs/hello/README.md" | sed 's/ /%20/g')"
  echo "Hello from GTM OS."
  echo "Product: ${GTM_PRODUCT:-}. Store: ${GTM_STORE_MODE:-files}. Run date: ${GTM_RUN_DATE:-}."
  echo "The runner works: it read jobs/hello/job.sh, ran it, and saves the Decisions block below for the morning queue."
  echo
  echo "## Decisions"
  echo "- D1 | ${GTM_PRODUCT:-} | hello | The runner works for ${GTM_PRODUCT:-}; mark this test item done? | recommend: yes | evidence: $evidence | artifact: none"
}

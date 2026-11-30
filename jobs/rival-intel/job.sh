# shellcheck shell=bash disable=SC2034  # SCHEDULE, PROMPT, ALLOWED_TOOLS are read by system/run-job
# rival-intel: competitor brief from competitor-watch diffs (files mode) or Quiver scans (quiver mode).
# Daily mode every day; on Mondays a weekly summary runs first, then the daily pass.
# Sourced by system/run-job, which exports GTM_PRODUCT, GTM_STORE_MODE, GTM_RUN_DATE and adds store tools.
SCHEDULE="daily 09:00"

ri_run_date="${GTM_RUN_DATE:-$(date +%F)}"
ri_weekday() { date -j -f %F "$1" +%u 2>/dev/null || date -d "$1" +%u 2>/dev/null || date +%u; }
ri_iso() { date -u -r "$1" +%FT%TZ 2>/dev/null || date -u -d "@$1" +%FT%TZ; }

if [ "$(ri_weekday "$ri_run_date")" = 1 ]; then
  RI_MODE_TEXT="It is Monday: run WEEKLY mode first, then DAILY mode (two separate reports)."
else
  RI_MODE_TEXT="Run DAILY mode."
fi

PROMPT="Run headless, now. Load the job-conventions skill, then the rival-intel skill, and follow both exactly. \
Product: ${GTM_PRODUCT:-}. Store mode: ${GTM_STORE_MODE:-files}. $RI_MODE_TEXT \
Your only writes are saving the report through the store (same-day rerun replaces it), plus at most one \
context proposal in weekly mode (a Decision line in files mode, propose_context_update in quiver mode; never apply). \
Never post, publish, send, or contact anyone. \
Finish by printing the Decisions block (exact pipe format) as the last thing, or the one-line silent output."

# Reads stay inside what the skill uses: skills, this job, the profile (competitors), competitor-watch
# changes and snapshots, and prior reports. Web fetch stays open: competitor sites differ per product.
ALLOWED_TOOLS=("Skill" "Read(skills/**)" "Read(jobs/rival-intel/**)" "Read(profile/**)"
  "Read(knowledge/competitors/**)" "Read(outputs/reports/**)" "Glob(./**)"
  "Grep(skills/**)" "Grep(jobs/rival-intel/**)" "Grep(profile/**)" "Grep(knowledge/competitors/**)" "Grep(outputs/reports/**)"
  "Bash(date *)" "Bash(system/store *)" "Bash(system/memory seen *)" "Bash(system/memory mark-seen *)"
  "WebSearch" "WebFetch")

# Optional connectors, turned on in os.conf: CONNECTORS="mentiondrop producthunt"
case " ${CONNECTORS:-} " in *" mentiondrop "*)
  ALLOWED_TOOLS+=("mcp__mentiondrop__list_keywords" "mcp__mentiondrop__get_competitor_signals") ;;
esac
case " ${CONNECTORS:-} " in *" producthunt "*)
  ALLOWED_TOOLS+=("mcp__producthunt__search_products" "mcp__producthunt__get_launch" "mcp__producthunt__get_launch_context"
    "mcp__producthunt__get_product_profile" "mcp__producthunt__get_product_leaderboard" "mcp__producthunt__get_alternatives") ;;
esac

# ri_wait_for_watch: in files mode competitor-watch (08:50) writes today's change file, but quiet hours
# or a late wake can start both jobs at the same moment. When competitor-watch is enabled, wait for
# today's competitor-watch day lock (state/runs/competitor-watch/<product>/<date>.done), or for its
# run lock to clear, polling every 30 seconds for up to RIVAL_INTEL_WAIT_MINUTES (os.conf, default 20,
# 0 to never wait). Then go on with whatever exists and print one fact line saying which it was.
# If competitor-watch has not started at all, it gets a short grace (2 minutes) to take its lock.
# GTM_RI_WAIT_SECONDS, GTM_RI_POLL_SECONDS, and GTM_RI_GRACE_SECONDS override the timings (tests).
ri_wait_for_watch() {
  case " ${ENABLED_JOBS:-} " in *" competitor-watch "*) ;; *) return 0 ;; esac
  local state product="${GTM_PRODUCT:-}" done_f lock_f mins wait poll grace waited=0 pid _start started=0
  if declare -F gtm_state >/dev/null; then state="$(gtm_state)"; else state="${GTM_STATE_ROOT:-$PWD/state}"; fi
  done_f="$state/runs/competitor-watch/$product/$ri_run_date.done"
  lock_f="$state/locks/competitor-watch.$product.lock"
  mins="${RIVAL_INTEL_WAIT_MINUTES:-20}"
  [[ "$mins" =~ ^[0-9]+$ ]] || mins=20
  wait="${GTM_RI_WAIT_SECONDS:-$((10#$mins * 60))}"
  poll="${GTM_RI_POLL_SECONDS:-30}"
  grace="${GTM_RI_GRACE_SECONDS:-120}"
  [[ "$wait" =~ ^[0-9]+$ ]] || wait=1200
  [[ "$poll" =~ ^[1-9][0-9]*$ ]] || poll=30
  [[ "$grace" =~ ^[0-9]+$ ]] || grace=120
  [ "$grace" -gt "$wait" ] && grace="$wait"
  # ri_lock_held: the competitor-watch run lock exists and its process is alive.
  ri_lock_held() {
    [ -f "$lock_f" ] || return 1
    read -r pid _start < "$lock_f" 2>/dev/null || return 1
    [[ "$pid" =~ ^[0-9]+$ ]] && kill -0 "$pid" 2>/dev/null
  }
  while :; do
    if [ -f "$done_f" ]; then
      echo "competitor-watch finished today ($ri_run_date): today's changes are included."
      return 0
    fi
    if ri_lock_held; then
      started=1
    elif [ "$started" = 1 ] || [ "$waited" -ge "$grace" ]; then
      if [ "$started" = 1 ]; then
        echo "competitor-watch ended today without finishing (no day lock for $ri_run_date): today's changes are not included; using the newest change files there are."
      else
        echo "competitor-watch has not run today ($ri_run_date): today's changes are not included; using the newest change files there are."
      fi
      return 0
    fi
    if [ "$waited" -ge "$wait" ]; then
      echo "competitor-watch was still running after waiting $waited second(s) (RIVAL_INTEL_WAIT_MINUTES in os.conf): today's changes are not included; using the newest change files there are."
      return 0
    fi
    sleep "$poll"
    waited=$((waited + poll))
  done
}

PRE() {
  local now
  [ "${GTM_STORE_MODE:-files}" = files ] && ri_wait_for_watch
  now="$(date -u +%s)"
  echo "Local run date: $ri_run_date (weekday $(ri_weekday "$ri_run_date"), 1 is Monday)."
  echo "Daily window: $(ri_iso $((now - 86400))) to $(ri_iso "$now")."
  if [ "$(ri_weekday "$ri_run_date")" = 1 ]; then
    echo "Weekly window: $(ri_iso $((now - 604800))) to $(ri_iso "$now")."
  fi
  if [ "${GTM_STORE_MODE:-files}" = files ]; then
    local root dir
    if declare -F gtm_root >/dev/null; then root="$(gtm_root)"; else root="$PWD"; fi
    dir="knowledge/competitors/${GTM_PRODUCT:-}/changes"
    if [ -d "$root/$dir" ] && compgen -G "$root/$dir/*.json" >/dev/null; then
      echo "competitor-watch change files (newest first):"
      (cd "$root" && printf '%s\n' "$dir"/*.json | sort -r | head -8 | sed 's/^/  /')
    else
      echo "No competitor-watch change files yet at $dir."
    fi
  fi
}

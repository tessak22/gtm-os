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

# Reads stay inside the repo: skills, this job, the profile, knowledge (competitor-watch changes and
# snapshots), outputs (prior reports), and memory.
ALLOWED_TOOLS=("Skill" "Read(skills/**)" "Read(jobs/rival-intel/**)" "Read(profile/**)"
  "Read(knowledge/**)" "Read(outputs/**)" "Read(memory/**)" "Glob(./**)" "Grep(./**)"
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

PRE() {
  local now; now="$(date -u +%s)"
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

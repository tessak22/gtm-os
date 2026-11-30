# shellcheck shell=bash disable=SC2034  # SCHEDULE, PROMPT, ALLOWED_TOOLS are read by system/run-job
# community-signals: conversations on HN, Reddit, GitHub, and dev.to from people who fit the product's
# audience, with reply drafts the person posts themselves. Dedupes with system/memory seen.
# Sourced by system/run-job, which exports GTM_PRODUCT, GTM_STORE_MODE, GTM_RUN_DATE and adds store tools.
SCHEDULE="daily 09:10"

cs_run_date="${GTM_RUN_DATE:-$(date +%F)}"
cs_day() { date -r "$1" +%F 2>/dev/null || date -d "@$1" +%F; }

PROMPT="Run headless, now. Load the job-conventions skill, then the community-signals skill, and follow both exactly. \
Product: ${GTM_PRODUCT:-}. Store mode: ${GTM_STORE_MODE:-files}. Use the window start in the run facts instead of computing it. \
Your only writes are saving the report through the store (same-day rerun replaces it), up to 3 research entries \
(knowledge/inbox/ in files mode, save_research_entry in quiver mode), and system/memory mark-seen for items you report. \
Public JSON calls: curl -s with the URL in double quotes (Reddit: curl -s -A \"gtm-os/1.0\" \"<url>\"). \
Never post, reply, publish, send, or contact anyone; reply drafts are for the person to post. \
Finish by printing the Decisions block (exact pipe format) as the last thing, or the one-line silent output."

ALLOWED_TOOLS=("Skill" "Read" "Glob" "Grep"
  "Bash(date *)" "Bash(system/store *)" "Bash(system/memory seen *)" "Bash(system/memory mark-seen *)"
  "Bash(curl -s *)" "Bash(gh search issues *)" "Bash(gh search repos *)"
  "WebSearch" "WebFetch")

# Optional connectors, turned on in os.conf: CONNECTORS="mentiondrop producthunt"
case " ${CONNECTORS:-} " in *" mentiondrop "*)
  ALLOWED_TOOLS+=("mcp__mentiondrop__list_keywords" "mcp__mentiondrop__get_digest" "mcp__mentiondrop__get_recent_mentions"
    "mcp__mentiondrop__get_pain_signals" "mcp__mentiondrop__get_mention" "mcp__mentiondrop__search_mentions") ;;
esac
case " ${CONNECTORS:-} " in *" producthunt "*)
  ALLOWED_TOOLS+=("mcp__producthunt__search_products" "mcp__producthunt__get_launch" "mcp__producthunt__get_launch_context"
    "mcp__producthunt__list_comments" "mcp__producthunt__get_comment_thread") ;;
esac

PRE() {
  local now; now="$(date -u +%s)"
  echo "Local run date: $cs_run_date."
  echo "48-hour window start (unix): $((now - 172800))."
  echo "7-day start (YYYY-MM-DD) for GitHub pushed: and created: filters: $(cs_day $((now - 604800)))."
}

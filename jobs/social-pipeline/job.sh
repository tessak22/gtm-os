# shellcheck shell=bash disable=SC2034  # SCHEDULE, PROMPT, ALLOWED_TOOLS, NO_SESSION are read by system/run-job
# social-pipeline: weekly LinkedIn and X drafts (and forum answer drafts) from this week's content. Drafts only.
# Sourced by system/run-job from the repo root, with GTM_PRODUCT, GTM_STORE_MODE, and GTM_RUN_DATE exported.
# Window: last week's Monday to this week's Sunday. Content comes from the Quiver content calendar (quiver
# mode) or from outputs/drafts/*.md front matter publish_date (files mode). In files mode with no piece in
# the window, no session starts and the job prints the silent line.
# Writes: one saved report through the store (and, with Quiver, one log_performance). Never posts.
# Optional read-only social analytics connectors: os.conf TOOLS_social_pipeline="...".

SCHEDULE="weekly 4 09:40"

# _sp_date DATE OFFSET FORMAT: DATE (YYYY-MM-DD) moved by OFFSET days (+N or -N), printed with FORMAT.
# BSD date (macOS) first, then GNU date (Linux).
_sp_date() {
  date -j -v"$2"d -f %Y-%m-%d "$1" "+$3" 2>/dev/null || date -d "$1 $2 days" "+$3" 2>/dev/null
}

# sp_front FILE: one tab-separated line "publish_date<TAB>published<TAB>title<TAB>file" from YAML front matter.
sp_front() {
  awk -v f="$1" '
    NR == 1 && $0 != "---" { exit }
    NR > 1 && $0 == "---" { done = 1; exit }
    NR > 1 {
      k = $0; sub(/:.*/, "", k)
      v = $0; sub(/^[^:]*:[ \t]*/, "", v); gsub(/^["\047]|["\047]$/, "", v)
      if (k == "publish_date") d = substr(v, 1, 10)
      else if (k == "published") p = v
      else if (k == "title") t = v
    }
    END { if (done && d != "") printf "%s\t%s\t%s\t%s\n", d, (p == "" ? "false" : p), t, f }
  ' "$1"
}

SP_DATE="${GTM_RUN_DATE:-$(date +%F)}"
SP_PRODUCT="${GTM_PRODUCT:-all}"
SP_MODE="${GTM_STORE_MODE:-files}"
SP_DRAFTS="outputs/drafts"
SP_START=""; SP_END=""; SP_PIECES=""

_sp_dow="$(_sp_date "$SP_DATE" +0 %u)"
if [ -n "$_sp_dow" ]; then
  _sp_mon="$(_sp_date "$SP_DATE" "-$(( _sp_dow - 1 ))" %F)"
  SP_START="$(_sp_date "$_sp_mon" -7 %F)"
  SP_END="$(_sp_date "$_sp_mon" +6 %F)"
  unset _sp_mon
fi
unset _sp_dow

if [ -z "$SP_START" ]; then
  NO_SESSION=1
  WORK() { echo "failure: social-pipeline could not read the run date '$SP_DATE' (expected YYYY-MM-DD)"; return 1; }
else
  if [ "$SP_MODE" = files ] && [ -d "$SP_DRAFTS" ]; then
    for _sp_f in "$SP_DRAFTS"/*.md; do
      [ -f "$_sp_f" ] || continue
      _sp_line="$(sp_front "$_sp_f")"
      [ -n "$_sp_line" ] || continue
      _sp_d="${_sp_line%%$'\t'*}"
      if [[ ! "$_sp_d" < "$SP_START" ]] && [[ ! "$_sp_d" > "$SP_END" ]]; then
        SP_PIECES="$SP_PIECES$_sp_line"$'\n'
      fi
    done
    unset _sp_f _sp_line _sp_d
  fi

  if [ "$SP_MODE" = files ] && [ -z "$SP_PIECES" ]; then
    NO_SESSION=1
    WORK() { echo "social-pipeline $SP_PRODUCT: nothing new (threshold 1)."; }
  else
    PROMPT="Run headless, now. Load the job-conventions skill, then the social-pipeline skill, and follow both exactly. \
Product: $SP_PRODUCT. Drafts only: never post, publish, schedule, or create social posts anywhere. Your only writes \
are saving this report through the store (a same-day rerun replaces it) and, with Quiver, one log_performance with \
real numbers. Edit no other files. Finish by printing the Decisions block (exact pipe format) as the last thing, \
or the one-line silent output."

    # Reads stay inside the repo: skills, this job, the profile, outputs (drafts, prior and community-signals reports), and memory.
    ALLOWED_TOOLS=("Skill" "Read(skills/**)" "Read(jobs/social-pipeline/**)" "Read(profile/**)" "Read(outputs/**)"
      "Read(memory/**)" "Glob(./**)" "Grep(./**)" "Bash(date *)" "Bash(system/store *)")
    # Optional read-only connectors the person lists in os.conf.
    for _sp_t in ${TOOLS_social_pipeline:-}; do ALLOWED_TOOLS+=("$_sp_t"); done
    unset _sp_t

    PRE() {
      echo "Run date: $SP_DATE. Product: $SP_PRODUCT. Store: $SP_MODE."
      echo "Window: $SP_START (last week's Monday) to $SP_END (this week's Sunday)."
      if [ "$SP_MODE" = files ]; then
        echo "Pieces in the window from $SP_DRAFTS/ (publish_date, published, title, file):"
        printf '%s' "$SP_PIECES" | sort
      else
        echo "Pieces: read the Quiver content calendar for the window (get_content_calendar, then get_content per piece)."
      fi
      if [ -n "${TOOLS_social_pipeline:-}" ]; then
        echo "Social analytics connectors allowed (reads only): ${TOOLS_social_pipeline}"
      else
        echo "Social analytics connectors: none configured. Leave out the Last week's results table."
      fi
    }
  fi
fi

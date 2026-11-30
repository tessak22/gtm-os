# shellcheck shell=bash disable=SC2034  # SCHEDULE, PROMPT, ALLOWED_TOOLS, NO_SESSION are read by system/run-job
# weekly-report: Monday scorecard per product, week over week with a 4-week trend.
# Sourced by system/run-job from the repo root, with GTM_PRODUCT, GTM_STORE_MODE, and GTM_RUN_DATE exported.
# Numbers come from optional read-only analytics connectors (os.conf TOOLS_weekly_report="...") and, with or
# without them, from the person's manual scorecard: outputs/weekly-numbers-<product>.md if it exists, else
# outputs/weekly-numbers.md. PRE copies weekly-numbers.template.md there on the first run and says whether
# this week's numbers are filled in. Empty: the report still ships and raises a decision to fill it in.
# Writes: one saved report through the store (and, first run only, outputs/weekly-numbers.md). Never silent.

SCHEDULE="weekly 1 09:45"

# _wr_date DATE OFFSET FORMAT: DATE (YYYY-MM-DD) moved by OFFSET days (+N or -N), printed with FORMAT.
# BSD date (macOS) first, then GNU date (Linux).
_wr_date() {
  date -j -v"$2"d -f %Y-%m-%d "$1" "+$3" 2>/dev/null || date -d "$1 $2 days" "+$3" 2>/dev/null
}

WR_DATE="${GTM_RUN_DATE:-$(date +%F)}"
WR_PRODUCT="${GTM_PRODUCT:-all}"
WR_TEMPLATE="jobs/weekly-report/weekly-numbers.template.md"

PROMPT="Run headless, now. Load the job-conventions skill, then the weekly-report skill, and follow both exactly. \
Product: $WR_PRODUCT. Analytics connectors are reads only. Your only write is saving this report through the store \
(a same-day rerun replaces it). Edit no other files; never edit the weekly numbers file. Never post, publish, send, \
or merge. The report ships even when sources fail. Finish by printing the Decisions block (exact pipe format) as the \
last thing, or no block if nothing merits one."

# Reads stay inside the repo: skills, this job, the profile, outputs (weekly numbers, prior reports), and memory.
ALLOWED_TOOLS=("Skill" "Read(skills/**)" "Read(jobs/weekly-report/**)" "Read(profile/**)" "Read(outputs/**)"
  "Read(memory/**)" "Glob(./**)" "Grep(./**)" "Bash(date *)" "Bash(system/store *)")
# Optional read-only connectors the person lists in os.conf.
for _wr_t in ${TOOLS_weekly_report:-}; do ALLOWED_TOOLS+=("$_wr_t"); done
unset _wr_t

# wr_numbers_file: the manual scorecard path for this product.
wr_numbers_file() {
  if [ -f "outputs/weekly-numbers-$WR_PRODUCT.md" ]; then
    echo "outputs/weekly-numbers-$WR_PRODUCT.md"
  else
    echo "outputs/weekly-numbers.md"
  fi
}

# wr_week_filled FILE MONDAY: exit 0 when FILE has a "## Week of MONDAY" section with at least one
# filled Value cell (second column of a table row, not the header or the separator).
wr_week_filled() {
  awk -v want="## Week of $2" '
    /^## / { inweek = ($0 == want) ; next }
    inweek && /^\|/ {
      n = split($0, c, "|")
      if (n < 4) next
      v = c[3]; gsub(/^[ \t]+|[ \t]+$/, "", v)
      if (v == "" || v == "Value" || v ~ /^-+$/) next
      found = 1
    }
    END { exit found ? 0 : 1 }
  ' "$1"
}

PRE() {
  local dow mon this_start this_end last_start last_end trend_start nf
  dow="$(_wr_date "$WR_DATE" +0 %u)" || dow=""
  if [ -z "$dow" ]; then
    echo "Run date '$WR_DATE' could not be read; use the last full Monday to Sunday before today."
    return 0
  fi
  mon="$(_wr_date "$WR_DATE" "-$(( dow - 1 ))" %F)"
  this_start="$(_wr_date "$mon" -7 %F)"; this_end="$(_wr_date "$mon" -1 %F)"
  last_start="$(_wr_date "$mon" -14 %F)"; last_end="$(_wr_date "$mon" -8 %F)"
  trend_start="$(_wr_date "$mon" -28 %F)"
  echo "Run date: $WR_DATE. Product: $WR_PRODUCT. Store: ${GTM_STORE_MODE:-files}."
  echo "This week (last full Mon to Sun): $this_start to $this_end. Last week: $last_start to $last_end. 4-week trend starts $trend_start."

  if [ -n "${TOOLS_weekly_report:-}" ]; then
    echo "Analytics connectors allowed (reads only): ${TOOLS_weekly_report}"
  else
    echo "Analytics connectors: none configured."
  fi

  if [ "${GTM_STORE_MODE:-files}" = quiver ]; then
    echo "Strategy and targets: read the 'Strategy and Targets' artifact through the store (list_artifacts, get_artifact). Show the Targets section per metrics.md."
  elif [ -f "profile/$WR_PRODUCT/strategy.md" ] && ! grep -qF '<!-- fill me in -->' "profile/$WR_PRODUCT/strategy.md"; then
    echo "Strategy and targets: profile/$WR_PRODUCT/strategy.md. Show the Targets section per metrics.md."
  else
    echo "Strategy and targets: none written (profile/$WR_PRODUCT/strategy.md missing or still the template); leave out the Targets section."
  fi

  nf="$(wr_numbers_file)"
  if [ ! -f "$nf" ]; then
    mkdir -p outputs
    if [ -f "$WR_TEMPLATE" ] && cp "$WR_TEMPLATE" "$nf"; then
      echo "Weekly numbers: $nf did not exist; created it from the template. It is empty for the week of $this_start."
    else
      echo "Weekly numbers: $nf is missing and the template could not be copied."
    fi
    echo "Raise the fill-in decision: ask the person to fill in $nf for the week of $this_start, then rerun weekly-report."
  elif wr_week_filled "$nf" "$this_start"; then
    echo "Weekly numbers: $nf has numbers for the week of $this_start. Read that section and the three weeks before it."
  else
    echo "Weekly numbers: $nf is empty for the week of $this_start (no '## Week of $this_start' section with a filled Value)."
    echo "Raise the fill-in decision: ask the person to fill in $nf for the week of $this_start, then rerun weekly-report."
  fi
  return 0
}

# shellcheck shell=bash disable=SC2034  # SCHEDULE, PROMPT, ALLOWED_TOOLS, NO_SESSION are read by system/run-job
# content-recycle: weekly recycling calendar for published pieces. At +2 weeks, +6 weeks, and +3 months after a
# piece goes live, draft it again in a format it has not used yet (thread, community answer, docs snippet,
# short video script), best performers first, max 3 per run.
# Sourced by system/run-job from the repo root, with GTM_PRODUCT, GTM_STORE_MODE, and GTM_RUN_DATE exported.
# Files mode: published pieces are outputs/drafts/*.md with front matter "published: true" and publish_date
# (optional slug, url, score). Raised stages live in state/content-recycle/<product>.tsv, written by POST only
# after the session succeeds and saves a report, so a failed or empty run raises them again next week. Nothing due: no session, one line.
# Quiver mode: the session lists published content itself and reads prior content-recycle reports for stages.
# Writes: one saved report through the store; state/content-recycle/<product>.tsv (POST, files mode).

SCHEDULE="weekly 5 09:25"

# _cr_date DATE OFFSET FORMAT: DATE (YYYY-MM-DD) moved by OFFSET days (+N or -N), printed with FORMAT.
# BSD date (macOS) first, then GNU date (Linux).
_cr_date() {
  date -j -v"$2"d -f %Y-%m-%d "$1" "+$3" 2>/dev/null || date -d "$1 $2 days" "+$3" 2>/dev/null
}

# cr_front FILE: "publish_date<TAB>published<TAB>slug<TAB>score<TAB>title" from YAML front matter.
cr_front() {
  awk -v base="$(basename "$1" .md)" '
    NR == 1 && $0 != "---" { exit }
    NR > 1 && $0 == "---" { done = 1; exit }
    NR > 1 {
      k = $0; sub(/:.*/, "", k)
      v = $0; sub(/^[^:]*:[ \t]*/, "", v); gsub(/^["\047]|["\047]$/, "", v)
      if (k == "publish_date") d = substr(v, 1, 10)
      else if (k == "published") p = v
      else if (k == "slug") s = v
      else if (k == "score") sc = v
      else if (k == "title") t = v
    }
    END {
      if (!done || d == "") exit
      if (s == "") s = base
      if (p == "") p = "false"
      if (sc !~ /^[0-9]+(\.[0-9]+)?$/) sc = 0
      printf "%s\t%s\t%s\t%s\t%s\n", d, p, s, sc, t
    }
  ' "$1"
}

CR_DATE="${GTM_RUN_DATE:-$(date +%F)}"
CR_PRODUCT="${GTM_PRODUCT:-all}"
CR_MODE="${GTM_STORE_MODE:-files}"
CR_STATE="${GTM_STATE_ROOT:-state}/content-recycle/$CR_PRODUCT.tsv"
CR_FORMATS="thread|community answer|docs snippet|short video script"
CR_DUE=""

CR_NOW="$(_cr_date "$CR_DATE" +0 %s)"

if [ -z "$CR_NOW" ]; then
  NO_SESSION=1
  WORK() { echo "failure: content-recycle could not read the run date '$CR_DATE' (expected YYYY-MM-DD)"; return 1; }
elif [ "$CR_MODE" = files ]; then
  _cr_rows=""
  for _cr_f in outputs/drafts/*.md; do
    [ -f "$_cr_f" ] || continue
    _cr_line="$(cr_front "$_cr_f")"
    [ -n "$_cr_line" ] || continue
    IFS=$'\t' read -r _cr_d _cr_p _cr_slug _cr_score _cr_title <<EOF
$_cr_line
EOF
    [ "$_cr_p" = true ] || continue
    _cr_then="$(_cr_date "$_cr_d" +0 %s)"
    [ -n "$_cr_then" ] || continue
    _cr_age=$(( (CR_NOW - _cr_then + 43200) / 86400 ))
    if [ "$_cr_age" -ge 90 ]; then _cr_stage=3m
    elif [ "$_cr_age" -ge 42 ]; then _cr_stage=6w
    elif [ "$_cr_age" -ge 14 ]; then _cr_stage=2w
    else continue
    fi
    # Skip a stage already raised for this piece.
    if [ -f "$CR_STATE" ] && awk -F'\t' -v s="$_cr_slug" -v g="$_cr_stage" '$1 == s && $2 == g { f = 1 } END { exit !f }' "$CR_STATE"; then
      continue
    fi
    # First format in CR_FORMATS order this piece has not used.
    _cr_fmt=""
    _cr_old_ifs="$IFS"; IFS='|'
    for _cr_try in $CR_FORMATS; do
      if [ -f "$CR_STATE" ] && awk -F'\t' -v s="$_cr_slug" -v m="$_cr_try" '$1 == s && $3 == m { f = 1 } END { exit !f }' "$CR_STATE"; then
        continue
      fi
      _cr_fmt="$_cr_try"; break
    done
    IFS="$_cr_old_ifs"
    [ -n "$_cr_fmt" ] || continue
    _cr_rows="$_cr_rows$(printf '%s\t%s\t%s\t%s\t%s\t%s\t%s' "$_cr_score" "$_cr_d" "$_cr_slug" "$_cr_stage" "$_cr_fmt" "$_cr_title" "$_cr_f")"$'\n'
  done
  # Best score first, then the oldest piece; max 3.
  if [ -n "$_cr_rows" ]; then
    CR_DUE="$(printf '%s' "$_cr_rows" | sort -t "$(printf '\t')" -k1,1nr -k2,2 | head -n 3)"
  fi
  unset _cr_rows _cr_f _cr_line _cr_d _cr_p _cr_slug _cr_score _cr_title _cr_then _cr_age _cr_stage _cr_fmt _cr_old_ifs _cr_try

  if [ -z "$CR_DUE" ]; then
    NO_SESSION=1
    WORK() { echo "content-recycle $CR_PRODUCT: nothing new (threshold 1)."; }
  fi
fi

if [ "${NO_SESSION:-0}" != 1 ]; then
  PROMPT="Run headless, now. Load the job-conventions skill, then the content-recycle skill, and follow both exactly \
for the recycle items in the facts. Product: $CR_PRODUCT. Drafts only: never post, publish, or send. Your only write \
is saving this report through the store (a same-day rerun replaces it). Edit no other files. Finish by printing the \
Decisions block (exact pipe format) as the last thing, or the one-line silent output."

  # Reads stay inside what the skill uses: skills, this job, the profile, drafts, and prior reports.
  # Web fetch stays open: it reads the person's own published piece when the body is missing.
  ALLOWED_TOOLS=("Skill" "Read(skills/**)" "Read(jobs/content-recycle/**)" "Read(profile/**)"
    "Read(outputs/drafts/**)" "Read(outputs/reports/**)" "Glob(./**)"
    "Grep(skills/**)" "Grep(jobs/content-recycle/**)" "Grep(profile/**)" "Grep(outputs/drafts/**)" "Grep(outputs/reports/**)"
    "Bash(date *)" "Bash(system/store *)" "WebFetch")

  PRE() {
    echo "Run date: $CR_DATE. Product: $CR_PRODUCT. Store: $CR_MODE."
    echo "Stages: 2w at 14+ days after publish_date, 6w at 42+, 3m at 90+. Formats in order: thread, community answer, docs snippet, short video script."
    if [ "$CR_MODE" = files ]; then
      echo "Recycle items (tab-separated: score, publish_date, slug, stage, format, title, file), priority order:"
      printf '%s\n' "$CR_DUE"
    else
      echo "Recycle items: list published content in Quiver (list_content, get_content, get_content_metrics). Read the"
      echo "prior content-recycle reports for stages and formats already raised. Pick at most 3 due items yourself."
    fi
  }

  if [ "$CR_MODE" = files ]; then
    # Record the raised stages only after the session succeeded.
    # Record the raised stages only when this run saved a report or artifact (REPORTS and ARTIFACTS
    # come from system/run-job). A session that ended silent or saved nothing raises them again next week.
    POST() {
      if [ -z "${REPORTS:-}${ARTIFACTS:-}" ]; then
        echo "content-recycle $CR_PRODUCT: no report or artifact saved; stages not recorded."
        return 0
      fi
      mkdir -p "$(dirname "$CR_STATE")"
      printf '%s\n' "$CR_DUE" | awk -F'\t' -v d="$CR_DATE" 'NF >= 5 { printf "%s\t%s\t%s\t%s\n", $3, $4, $5, d }' >> "$CR_STATE"
    }
  fi
fi

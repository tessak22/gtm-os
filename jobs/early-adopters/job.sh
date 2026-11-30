# shellcheck shell=bash disable=SC2034  # SCHEDULE, PROMPT, ALLOWED_TOOLS are read by system/run-job
# early-adopters: weekly look at the early adopter program (alpha, beta, advocate tiers) and the Technical
# Advisory Board (TAB), from a roster the person keeps on their own computer:
# outputs/early-adopters/<product>/roster.md (gitignored with the rest of outputs/). PRE creates it from
# roster.template.md on the first run, then lists members without their names (jobs/early-adopters/roster.sh):
# who went quiet (21+ days since the last touch), who looks ready for a case study or the TAB, and whether
# the next quarterly TAB meeting needs prep. Items already raised (system/memory seen) are left out.
# Sourced by system/run-job from the repo root, with GTM_PRODUCT, GTM_STORE_MODE, and GTM_RUN_DATE exported.
# Writes: drafts in outputs/early-adopters/<product>/drafts-<date>.md (local only), one report through the
# store with no names, and system/memory mark-seen for each item raised. Never edits the roster, never
# contacts anyone: check-ins, asks, invites, and the TAB agenda are drafts raised as decisions.
# Settings (os.conf, optional): TOOLS_early_adopters: read-only connector tools (CRM, meeting notes, analytics)
# that can show a more recent touch than the roster has.

SCHEDULE="weekly 3 09:45"

# shellcheck source=../../system/lib/untrusted.sh
. system/lib/untrusted.sh

EA_DATE="${GTM_RUN_DATE:-$(date +%F)}"
EA_PRODUCT="${GTM_PRODUCT:-all}"
EA_MODE="${GTM_STORE_MODE:-files}"
EA_DIR="outputs/early-adopters/$EA_PRODUCT"
EA_ROSTER="$EA_DIR/roster.md"
EA_DRAFTS="$EA_DIR/drafts-$EA_DATE.md"
EA_SH="jobs/early-adopters/roster.sh"
EA_TEMPLATE="jobs/early-adopters/roster.template.md"

PROMPT="Run headless, now. Load the job-conventions skill, then the early-adopters skill, and follow both exactly. \
Product: $EA_PRODUCT. Store mode: $EA_MODE. The roster facts below carry no names; never copy a name, email, or handle \
from the roster or any connector into the report, a decision, or a research entry. Connectors are reads only. \
Your only writes are $EA_DRAFTS (drafts the person may send), system/memory mark-seen for each item you raise, and \
saving this report through the store (a same-day rerun replaces it). Never edit the roster. Never send, post, invite, \
or contact anyone. Finish by printing the Decisions block (exact pipe format) as the last thing, or the one-line silent output."

# Reads stay inside what the skill uses: skills, this job, the profile, the roster and drafts, feedback records
# (themes for the TAB agenda), and prior reports.
ALLOWED_TOOLS=("Skill" "Read(skills/**)" "Read(jobs/early-adopters/**)" "Read(profile/**)"
  "Read($EA_DIR/**)" "Read(outputs/feedback/**)" "Read(outputs/reports/**)"
  "Write($EA_DRAFTS)" "Edit($EA_DRAFTS)" "Glob(./**)"
  "Grep(skills/**)" "Grep(jobs/early-adopters/**)" "Grep($EA_DIR/**)" "Grep(outputs/feedback/**)" "Grep(outputs/reports/**)"
  "Bash(date *)" "Bash(system/store *)" "Bash(system/memory seen *)" "Bash(system/memory mark-seen *)"
  "Bash(jobs/early-adopters/roster.sh *)")
# Optional read-only connectors the person lists in os.conf (CRM, meeting notes, analytics).
for _ea_t in ${TOOLS_early_adopters:-}; do ALLOWED_TOOLS+=("$_ea_t"); done
unset _ea_t

# _ea_seen KEY: exit 0 when early-adopters already raised KEY for this product.
_ea_seen() {
  [ -x system/memory ] && system/memory seen early-adopters "$EA_PRODUCT" "$1" >/dev/null 2>&1
}

PRE() {
  local rows quiet cands key line id days basis kind members q
  echo "Local run date: $EA_DATE. Product: $EA_PRODUCT. Store: $EA_MODE."
  echo "Roster: $EA_ROSTER (local, gitignored). Drafts file for this run: $EA_DRAFTS"
  if [ -n "${TOOLS_early_adopters:-}" ]; then
    echo "Connectors allowed (reads only): ${TOOLS_early_adopters}"
  else
    echo "Connectors: none configured; the roster is the only source for touches and sessions."
  fi

  if [ ! -f "$EA_ROSTER" ]; then
    mkdir -p "$EA_DIR"
    if [ -f "$EA_TEMPLATE" ] && cp "$EA_TEMPLATE" "$EA_ROSTER"; then
      echo "Roster: did not exist; created it from the template. It is empty."
    else
      echo "Roster: missing and the template could not be copied."
    fi
    echo "Raise the fill-in decision (first run only): ask the person to fill in $EA_ROSTER, then rerun early-adopters."
    return 0
  fi
  if grep -qF '<!-- fill me in -->' "$EA_ROSTER"; then
    echo "Roster: still the template (the fill-me-in line is there). Nothing to check: use the silent output."
    return 0
  fi

  rows="$("$EA_SH" list "$EA_ROSTER")"
  echo "Members (id, company, tier, joined, last touch, feedback, sessions, case study, TAB; '-' is empty):"
  printf '%s\n' "${rows:-  (no rows)}" | gtm_data_block "roster rows"

  quiet=""
  while IFS="$(printf '\t')" read -r id days basis _rest; do
    [ -n "$id" ] || continue
    key="checkin-$id-$basis"
    _ea_seen "$key" && continue
    quiet="$quiet  $id	$days	$basis	key=$key"$'\n'
  done < <("$EA_SH" quiet "$EA_ROSTER" "$EA_DATE" 21)
  echo "Quiet 21+ days and not yet raised for this quiet spell (id, days, since, seen key):"
  printf '%s' "${quiet:-  (none)
}"

  cands=""
  while IFS="$(printf '\t')" read -r kind id; do
    [ -n "$id" ] || continue
    if [ "$kind" = tab ]; then key="tab-invite-$id"; else key="case-study-$id"; fi
    _ea_seen "$key" && continue
    cands="$cands  $kind	$id	key=$key"$'\n'
  done < <("$EA_SH" candidates "$EA_ROSTER" "$EA_DATE")
  echo "Case study and TAB candidates not yet raised (kind, id, seen key):"
  printf '%s' "${cands:-  (none)
}"

  members="$("$EA_SH" tab-members "$EA_ROSTER")"
  q="$("$EA_SH" tab-due "$EA_DATE" 21)"
  if [ -n "$q" ] && [ "${members:-0}" -gt 0 ] && ! _ea_seen "tab-prep-$q"; then
    echo "TAB meeting prep is due: the $q meeting starts the next quarter, within 21 days. TAB members: $members. Seen key: tab-prep-$q"
  else
    echo "TAB meeting prep: not due (next quarter ${q:-more than 21 days away}; TAB members: ${members:-0})."
  fi
  line="$(system/store prior-report "$EA_PRODUCT" feedback-loop 2>/dev/null)" || line=""
  echo "Newest feedback-loop report, for themes: ${line:-none (files mode only; in Quiver mode use list_artifacts)}"
  return 0
}

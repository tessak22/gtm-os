# shellcheck shell=bash
# cron backend for system/schedule (Linux, or anywhere with cron). Sourced; expects ROOT, LOGS, DRY,
# SCHED_JOBS, SCHED_SPECS, and parse_spec from system/schedule.
# One marked block in the user crontab:
#   # >>> gtm-os (managed by system/schedule; edits inside are replaced)
#   <min> <hour> * * <dow> cd '<root>' && /bin/bash system/run-job <job> >> '<state>/logs/<job>.log' 2>&1
#   # <<< gtm-os
# The runner reads PATH from state/runner-path, so the cron line does not set it.

CRON_BEGIN="# >>> gtm-os"
CRON_END="# <<< gtm-os"
read -r -a CRONTAB_CMD <<< "${GTM_CRONTAB_CMD:-crontab}"

cron_current() { "${CRONTAB_CMD[@]}" -l 2>/dev/null || true; }

# The crontab without the GTM OS block.
cron_strip() {
  awk -v b="$CRON_BEGIN" -v e="$CRON_END" '
    index($0, b) == 1 { skip = 1; next }
    index($0, e) == 1 { skip = 0; next }
    !skip'
}

# cron_expr: the five time fields, from the parse_spec results. Return 1 if cron cannot express it.
cron_expr() {
  case "$SP_KIND" in
    daily) printf '%d %d * * *' "$SP_MM" "$SP_HH" ;;
    weekly) printf '%d %d * * %d' "$SP_MM" "$SP_HH" "$SP_DOW" ;;
    every)
      if [ "$SP_MIN" -lt 60 ]; then printf '*/%d * * * *' "$SP_MIN"
      elif [ $((SP_MIN % 60)) -eq 0 ] && [ "$SP_MIN" -lt 1440 ]; then printf '0 */%d * * *' $((SP_MIN / 60))
      elif [ "$SP_MIN" -eq 1440 ]; then printf '0 0 * * *'
      else return 1
      fi ;;
  esac
}

cron_quote_ok() { case "$1" in *"'"*|*%*) return 1 ;; esac; }

cron_block() {
  local i job spec expr errors=0
  echo "$CRON_BEGIN (managed by system/schedule; edits inside are replaced)"
  for i in "${!SCHED_JOBS[@]}"; do
    job="${SCHED_JOBS[$i]}"; spec="${SCHED_SPECS[$i]}"
    parse_spec "$spec" || continue
    if ! expr="$(cron_expr)"; then
      echo "skip $job: cron cannot run 'every $SP_MIN' minutes; use a divisor of 60, or whole hours" >&2; errors=1; continue
    fi
    echo "$expr cd '$ROOT' && /bin/bash system/run-job $job >> '$LOGS/$job.log' 2>&1"
  done
  echo "$CRON_END"
  return "$errors"
}

backend_install() {
  local block rest errors=0
  if ! cron_quote_ok "$ROOT" || ! cron_quote_ok "$LOGS"; then
    echo "schedule: the repo path must not contain a single quote or %, which cron cannot run: $ROOT" >&2
    return 1
  fi
  block="$(cron_block)" || errors=1
  if [ "$DRY" = 1 ]; then
    echo "### crontab block"
    printf '%s\n' "$block"
    return "$errors"
  fi
  rest="$(cron_current | cron_strip)"
  if ! { [ -n "$rest" ] && printf '%s\n' "$rest"; printf '%s\n' "$block"; } | "${CRONTAB_CMD[@]}" -; then
    echo "schedule: writing the crontab failed" >&2
    return 1
  fi
  echo "scheduled ${#SCHED_JOBS[@]} job(s) in the crontab"
  return "$errors"
}

backend_remove() {
  local cur rest
  cur="$(cron_current)"
  if ! printf '%s\n' "$cur" | grep -q "^$CRON_BEGIN"; then echo "No GTM OS block in the crontab."; return 0; fi
  if [ "$DRY" = 1 ]; then
    echo "would remove from the crontab:"
    printf '%s\n' "$cur" | awk -v b="$CRON_BEGIN" -v e="$CRON_END" 'index($0, b) == 1 { on = 1 } on { print } index($0, e) == 1 { on = 0 }'
    return 0
  fi
  rest="$(printf '%s\n' "$cur" | cron_strip)"
  { [ -n "$rest" ] && printf '%s\n' "$rest"; true; } | "${CRONTAB_CMD[@]}" - || { echo "schedule: writing the crontab failed" >&2; return 1; }
  echo "removed the GTM OS block from the crontab"
}

backend_list() {
  local lines
  lines="$(cron_current | awk -v b="$CRON_BEGIN" -v e="$CRON_END" 'index($0, b) == 1 { on = 1; next } index($0, e) == 1 { on = 0 } on')"
  if [ -z "$lines" ]; then echo "No GTM OS schedules installed (cron). Turn them on with: system/schedule install"; return 0; fi
  printf '%s\n' "$lines"
}

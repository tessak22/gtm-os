# shellcheck shell=bash
# GTM OS run locks. Source after lib/config.sh: . "$HERE/lib/lock.sh"
# Works in bash 3.2 (macOS default).
#
#   gtm_lock <name> <timeout-seconds>   take state/locks/<name>.lock; exit 0 taken, 1 held by a live run
#   gtm_unlock <name>                   release it (only if this process holds it)
#
# The lock file holds "<pid> <start_epoch>". A lock is stale, and taken over, when its PID
# is gone or it is older than the timeout (a crashed or hung run never blocks forever).
# GTM_LOCK_PID overrides the PID written (default: this shell's $$).

_gtm_lock_file() {
  local d
  d="$(gtm_state)/locks"
  mkdir -p "$d"
  printf '%s/%s.lock' "$d" "$1"
}

gtm_lock() {
  local name="$1" timeout="${2:-3600}" f pid start now tries=0 me
  if ! [[ "$name" =~ ^[A-Za-z0-9._-]+$ ]]; then
    echo "lock: bad lock name '$name'" >&2
    return 2
  fi
  f="$(_gtm_lock_file "$name")"
  me="${GTM_LOCK_PID:-$$}"
  while [ "$tries" -lt 3 ]; do
    tries=$((tries + 1))
    # noclobber makes the create atomic: only one process wins.
    if ( set -C; printf '%s %s\n' "$me" "$(date +%s)" > "$f" ) 2>/dev/null; then
      return 0
    fi
    read -r pid start < "$f" 2>/dev/null || { pid=""; start=""; }
    now="$(date +%s)"
    if [[ "$pid" =~ ^[0-9]+$ ]] && [[ "$start" =~ ^[0-9]+$ ]] \
      && kill -0 "$pid" 2>/dev/null && [ $((now - start)) -le "$timeout" ]; then
      return 1
    fi
    # Stale (dead PID, too old, or unreadable): remove and try again.
    rm -f "$f"
  done
  return 1
}

gtm_unlock() {
  local f pid _rest
  f="$(_gtm_lock_file "$1")"
  [ -f "$f" ] || return 0
  read -r pid _rest < "$f" 2>/dev/null || pid=""
  if [ "$pid" = "${GTM_LOCK_PID:-$$}" ]; then rm -f "$f"; fi
  return 0
}

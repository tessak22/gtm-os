# shellcheck shell=bash
# launchd backend for system/schedule (macOS). Sourced; expects ROOT, LOGS, DRY, SCHED_JOBS,
# SCHED_SPECS, and parse_spec from system/schedule.
# One agent per job: ~/Library/LaunchAgents/dev.gtm-os.<job>.plist, running system/run-job <job>.

LD_DIR="${GTM_LAUNCHD_DIR:-$HOME/Library/LaunchAgents}"
LD_PREFIX="dev.gtm-os"
LD_DOMAIN="gui/$(id -u)"
LAUNCHCTL="${GTM_LAUNCHCTL:-launchctl}"

ld_xml() { printf '%s' "$1" | sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g'; }

# ld_calendar: the schedule part of a plist, from the parse_spec results.
ld_calendar() {
  case "$SP_KIND" in
    daily)
      printf '  <key>StartCalendarInterval</key>\n  <dict><key>Hour</key><integer>%d</integer><key>Minute</key><integer>%d</integer></dict>\n' "$SP_HH" "$SP_MM" ;;
    weekly)
      printf '  <key>StartCalendarInterval</key>\n  <dict><key>Weekday</key><integer>%d</integer><key>Hour</key><integer>%d</integer><key>Minute</key><integer>%d</integer></dict>\n' "$SP_DOW" "$SP_HH" "$SP_MM" ;;
    every)
      printf '  <key>StartInterval</key><integer>%d</integer>\n' $((SP_MIN * 60)) ;;
  esac
}

ld_plist() { # ld_plist <job> <spec>
  local job="$1" xroot logf
  parse_spec "$2" || return 1
  xroot="$(ld_xml "$ROOT")"; logf="$(ld_xml "$LOGS/$job.log")"
  cat <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>$LD_PREFIX.$job</string>
  <key>ProgramArguments</key>
  <array><string>/bin/bash</string><string>$xroot/system/run-job</string><string>$job</string></array>
$(ld_calendar)
  <key>EnvironmentVariables</key>
  <dict><key>PATH</key><string>$(ld_xml "$PATH")</string><key>HOME</key><string>$(ld_xml "$HOME")</string></dict>
  <key>WorkingDirectory</key><string>$xroot</string>
  <key>StandardOutPath</key><string>$logf</string>
  <key>StandardErrorPath</key><string>$logf</string>
</dict>
</plist>
PLIST
}

ld_unload() { "$LAUNCHCTL" bootout "$LD_DOMAIN/$1" >/dev/null 2>&1 || true; }

backend_install() {
  local i job spec label dest p errors=0 keep=" "
  [ "$DRY" = 1 ] || mkdir -p "$LD_DIR"
  for i in "${!SCHED_JOBS[@]}"; do
    job="${SCHED_JOBS[$i]}"; spec="${SCHED_SPECS[$i]}"; label="$LD_PREFIX.$job"
    keep="$keep$job "
    if [ "$DRY" = 1 ]; then
      echo "### $LD_DIR/$label.plist ($spec)"
      ld_plist "$job" "$spec"
      continue
    fi
    dest="$LD_DIR/$label.plist"
    ld_plist "$job" "$spec" > "$dest.tmp.$$" && mv "$dest.tmp.$$" "$dest"
    if command -v plutil >/dev/null 2>&1 && ! plutil -lint -s "$dest"; then
      echo "invalid plist $dest" >&2; errors=1; continue
    fi
    ld_unload "$label"
    if "$LAUNCHCTL" bootstrap "$LD_DOMAIN" "$dest"; then
      echo "scheduled $job ($spec)"
    else
      echo "FAILED to load $label; try: launchctl bootstrap $LD_DOMAIN $dest" >&2; errors=1
    fi
  done
  # Agents for jobs that are no longer enabled.
  for p in "$LD_DIR/$LD_PREFIX".*.plist; do
    [ -e "$p" ] || continue
    job="$(basename "$p" .plist)"; job="${job#"$LD_PREFIX".}"
    case "$keep" in *" $job "*) continue ;; esac
    if [ "$DRY" = 1 ]; then echo "would remove $LD_PREFIX.$job (no longer enabled)"; continue; fi
    ld_unload "$LD_PREFIX.$job"; rm -f "$p"; echo "removed $job (no longer enabled)"
  done
  return "$errors"
}

backend_remove() {
  local p label
  for p in "$LD_DIR/$LD_PREFIX".*.plist; do
    [ -e "$p" ] || continue
    label="$(basename "$p" .plist)"
    if [ "$DRY" = 1 ]; then echo "would remove $label"; continue; fi
    ld_unload "$label"; rm -f "$p"; echo "removed $label"
  done
  return 0
}

backend_list() {
  local p label job spec state n=0
  for p in "$LD_DIR/$LD_PREFIX".*.plist; do
    [ -e "$p" ] || continue
    n=$((n + 1))
    label="$(basename "$p" .plist)"; job="${label#"$LD_PREFIX".}"
    spec="?"; [ -f "$ROOT/jobs/$job/job.sh" ] && spec="$(job_schedule "$job")"
    if "$LAUNCHCTL" print "$LD_DOMAIN/$label" >/dev/null 2>&1; then state=loaded; else state="not loaded"; fi
    printf '%-24s %-18s %s\n' "$job" "$spec" "$state"
  done
  [ "$n" -gt 0 ] || echo "No GTM OS schedules installed (launchd). Turn them on with: system/schedule install"
  return 0
}

# shellcheck shell=bash
# Local-files store, used when QUIVER is off. Sourced by system/store, which defines
# ROOT, PROFILE_FILES, TEMPLATE_MARKER, today, and die.

# Print the five profile files under "## <file>" headings. Exit 4 and list any file
# that is missing or still a template (contains the fill-me-in marker).
files_context() {
  local p="$1" f path missing=""
  for f in $PROFILE_FILES; do
    path="$ROOT/profile/$p/$f.md"
    if [ ! -f "$path" ] || grep -qF -- "$TEMPLATE_MARKER" "$path"; then
      missing="${missing}missing: profile/$p/$f.md"$'\n'
      continue
    fi
    printf '## %s\n\n' "$f"
    cat "$path"
    printf '\n'
  done
  if [ -n "$missing" ]; then
    printf '%s' "$missing" >&2
    return 4
  fi
}

files_save_report() {
  local p="$1" job="$2" src="$3" d dir dest
  d="$(today)"
  dir="$ROOT/outputs/reports/${d:0:4}/${d:5:2}"
  mkdir -p "$dir" || die "cannot create $dir"
  dest="$dir/$job-$p-$d.md"
  if ! { cp "$src" "$dest.tmp.$$" && mv "$dest.tmp.$$" "$dest"; }; then die "cannot write $dest"; fi
  echo "$dest"
}

files_prior_report() {
  local p="$1" job="$2"
  [ -d "$ROOT/outputs/reports" ] || return 0
  find "$ROOT/outputs/reports" -type f -name "$job-$p-*.md" 2>/dev/null \
    | grep -E "/$job-$p-[0-9]{4}-[0-9]{2}-[0-9]{2}\.md$" \
    | awk -F/ '{print $NF "\t" $0}' | sort | tail -n 1 | cut -f2
}

# With more than one product, task titles carry a "[<product>] " prefix so tasks can filter.
files_multi_product() { [ "$(gtm_products | wc -l | tr -d ' ')" -gt 1 ]; }

files_add_task() {
  local p="$1" title="$2" due="$3" url="$4" line
  title="$(printf '%s' "$title" | tr '\n' ' ')"
  files_multi_product && title="[$p] $title"
  line="- [ ] $title (due $due)"
  [ -n "$url" ] && line="$line $url"
  mkdir -p "$ROOT/outputs"
  printf '%s\n' "$line" >> "$ROOT/outputs/tasks.md" || die "cannot write outputs/tasks.md"
}

# Open tasks for a product: its tagged lines plus untagged lines (shared).
files_tasks() {
  local p="$1" f="$ROOT/outputs/tasks.md" line rest
  [ -f "$f" ] || return 0
  while IFS= read -r line; do
    case "$line" in "- [ ] "*) ;; *) continue ;; esac
    rest="${line#- \[ \] }"
    if [[ "$rest" =~ ^\[([a-z0-9-]+)\]\ (.*)$ ]]; then
      [ "${BASH_REMATCH[1]}" = "$p" ] && echo "${BASH_REMATCH[2]}"
    else
      echo "$rest"
    fi
  done < "$f"
}

#!/usr/bin/env bash
# Read a competitors.md profile file into a page list.
#
# Usage: jobs/competitor-watch/parse-competitors.sh <product | path/to/competitors.md>
# Format read: one "## <Competitor name>" heading per competitor, then "- <type>: <url>"
# lines. Types: homepage, pricing, changelog, docs, blog, careers, github, profile.
# Text inside <!-- --> comments is ignored. Unknown types are skipped with a warning.
# Prints one page per line: slug<TAB>name<TAB>type<TAB>url
# Exit 0 with pages, 4 when the file is missing, still a template, or lists no pages.
set -uo pipefail

TYPES=" homepage pricing changelog docs blog careers github profile "

if [ "$#" -ne 1 ]; then
  echo "usage: parse-competitors.sh <product | path/to/competitors.md>" >&2
  exit 2
fi

if [ -f "$1" ]; then
  file="$1"
else
  root="${GTM_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
  file="$root/profile/$1/competitors.md"
fi

if [ ! -f "$file" ]; then
  echo "missing: $file" >&2
  exit 4
fi
if grep -qF '<!-- fill me in -->' "$file"; then
  echo "still a template: $file (remove the fill-me-in marker when it is filled in)" >&2
  exit 4
fi

slugify() {
  printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//'
}

trim() {
  printf '%s' "$1" | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//'
}

name="" slug="" in_comment=0 count=0
while IFS= read -r line || [ -n "$line" ]; do
  # Drop HTML comments, including ones that span lines.
  if [ "$in_comment" = 1 ]; then
    case "$line" in *"-->"*) line="${line#*-->}"; in_comment=0 ;; *) continue ;; esac
  fi
  while case "$line" in *"<!--"*) true ;; *) false ;; esac; do
    case "${line#*<!--}" in
      *"-->"*) line="${line%%<!--*}${line#*-->}" ;;
      *) line="${line%%<!--*}"; in_comment=1 ;;
    esac
  done

  if [[ "$line" =~ ^##[[:space:]]+(.+)$ ]]; then
    name="$(trim "${BASH_REMATCH[1]}")"
    slug="$(slugify "$name")"
    continue
  fi
  if [[ "$line" =~ ^[[:space:]]*[-*][[:space:]]+([A-Za-z]+)[[:space:]]*:[[:space:]]*(https?://[^[:space:]]+) ]]; then
    type="$(printf '%s' "${BASH_REMATCH[1]}" | tr '[:upper:]' '[:lower:]')"
    url="${BASH_REMATCH[2]}"
    if [ -z "$slug" ]; then
      echo "skipped (no ## competitor heading above it): $line" >&2
      continue
    fi
    case "$TYPES" in
      *" $type "*) ;;
      *) echo "skipped unknown page type '$type' for $name (use one of:$TYPES)" >&2; continue ;;
    esac
    printf '%s\t%s\t%s\t%s\n' "$slug" "$name" "$type" "$url"
    count=$((count + 1))
  fi
done < "$file"

if [ "$count" -eq 0 ]; then
  echo "no competitor pages listed in $file" >&2
  exit 4
fi
exit 0

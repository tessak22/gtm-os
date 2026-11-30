#!/usr/bin/env bash
# Print the changelog contributor-credit line for one person and one public issue or PR.
#
# Usage: credit-line.sh <reporting|contributing> <github-handle> <issue-or-pr-url>
#
# Output, one line (renders as "Thanks to @handle for reporting (#12)."):
#   Thanks to [@handle](https://github.com/handle) for reporting ([#12](<url>)).
# Exit: 0 printed; 1 handle is a bot (print nothing, skip the credit); 2 bad input.
# Public GitHub handles belong only in the public changelog, never in internal notes.
set -euo pipefail
die() { echo "credit-line: $*" >&2; exit 2; }
[ $# -eq 3 ] || die "usage: credit-line.sh <reporting|contributing> <github-handle> <issue-or-pr-url>"
kind="$1"; handle="${2#@}"; url="$3"
case "$kind" in reporting|contributing) ;; *) die "kind must be reporting or contributing, got [$kind]" ;; esac
case "$(printf '%s' "$handle" | tr '[:upper:]' '[:lower:]')" in
  *'[bot]'|dependabot|renovate|github-actions) exit 1 ;;
esac
[ "${#handle}" -le 39 ] || die "invalid GitHub handle [$handle]"
[[ "$handle" =~ ^[A-Za-z0-9]([A-Za-z0-9]|-[A-Za-z0-9]){0,38}$ ]] || die "invalid GitHub handle [$handle]"
[[ "$url" =~ ^https://github\.com/[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+/(issues|pull)/([0-9]+)$ ]] \
  || die "not a GitHub issue or PR URL [$url]"
n="${BASH_REMATCH[2]}"
echo "Thanks to [@$handle](https://github.com/$handle) for $kind ([#$n]($url))."

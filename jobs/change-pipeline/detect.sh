#!/usr/bin/env bash
# List merged pull requests and published releases in product repos, read-only through gh.
#
# Usage: jobs/change-pipeline/detect.sh <since YYYY-MM-DD> <owner/repo> [<owner/repo>...]
# Prints one change per line, tab-separated:
#   pr       <repo> <number> <merged date> <url> <title> <labels, comma-separated> <files, first 15, comma-separated>
#   release  <repo> <tag>    <published date> <url> <name> <prerelease: yes|no> -
#   error    <repo> -        -               -     <what failed>
# Drafts are skipped. A repo that is not owner/repo, or that gh cannot read, prints one error line.
# GTM_GH overrides the gh command (tests). Exit: 0 (errors are lines), 2 bad usage or no jq.
set -uo pipefail

GH="${GTM_GH:-gh}"
command -v jq >/dev/null 2>&1 || { echo "detect.sh: jq is not installed (brew install jq, or apt install jq)" >&2; exit 2; }

[ "$#" -ge 2 ] || { sed -n '2,11p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//' >&2; exit 2; }
since="$1"; shift
[[ "$since" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] || { echo "detect.sh: since must be YYYY-MM-DD" >&2; exit 2; }

for repo in "$@"; do
  if ! [[ "$repo" =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ ]]; then
    printf 'error\t%s\t-\t-\t-\tnot owner/repo\n' "$repo"; continue
  fi
  if ! prs="$("$GH" pr list -R "$repo" --state merged --search "merged:>=$since" --limit 50 \
      --json number,title,url,mergedAt,labels,files 2>/dev/null)"; then
    printf 'error\t%s\t-\t-\t-\tgh could not list merged pull requests\n' "$repo"; continue
  fi
  printf '%s' "$prs" | jq -r --arg repo "$repo" '.[]?
    | ["pr", $repo, (.number | tostring), ((.mergedAt // "") | .[0:10]), .url,
       (.title | gsub("[\t\n\r]"; " ")),
       ([.labels[]?.name] | join(",")),
       ([.files[]?.path] | .[0:15] | join(","))]
    | join("\t")' 2>/dev/null || printf 'error\t%s\t-\t-\t-\tgh returned pull requests that are not JSON\n' "$repo"
  if rels="$("$GH" release list -R "$repo" --limit 10 --json tagName,name,publishedAt,isDraft,isPrerelease 2>/dev/null)"; then
    printf '%s' "$rels" | jq -r --arg repo "$repo" --arg since "$since" '.[]?
      | select((.isDraft | not) and ((.publishedAt // "") | .[0:10]) >= $since)
      | ["release", $repo, .tagName, (.publishedAt | .[0:10]),
         ("https://github.com/" + $repo + "/releases/tag/" + .tagName),
         ((.name // .tagName) | gsub("[\t\n\r]"; " ")),
         (if .isPrerelease then "yes" else "no" end), "-"]
      | join("\t")' 2>/dev/null || printf 'error\t%s\t-\t-\t-\tgh returned releases that are not JSON\n' "$repo"
  else
    printf 'error\t%s\t-\t-\t-\tgh could not list releases\n' "$repo"
  fi
done
exit 0

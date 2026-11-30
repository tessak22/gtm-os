# shellcheck shell=bash
# Reply drafts read like a person typing in the thread: at most one link, and no
# version numbers, issue numbers, token counts, dates, or exact figures.
# A reply draft is a line starting "Draft:", "Reply:", "Draft reply:", or "Reply draft:"
# (optionally a bullet, optionally bold), or "Comment:" under a replies heading.

check_reply_drafts() {
  local file="$1" n text links scrub kind pat
  while IFS=$'\t' read -r n text; do
    [ -n "$text" ] || continue
    links="$(printf '%s\n' "$text" | grep -oE 'https?://[^ )>|]+' | wc -l | tr -d ' ')"
    [ "$links" -le 1 ] || chk_fail reply-drafts "line $n: $links links in one reply (at most one link)"
    scrub="$(printf '%s' "$text" | sed -E 's#https?://[^ )>|]+# #g')"
    while IFS='|' read -r kind pat; do
      if printf '%s\n' "$scrub" | grep -qiE -- "$pat"; then
        chk_fail reply-drafts "line $n: $kind in a reply draft: $(chk_excerpt "$scrub")"
      fi
    done <<'PATTERNS'
version number|(^|[^[:alnum:]_])v[0-9]+(\.[0-9]+)*([^[:alnum:]_]|$)|[0-9]+\.[0-9]+\.[0-9]+|version [0-9]
issue number|(^|[^[:alnum:]_/&])#[0-9]+|(^|[^[:alnum:]_])(issue|pr|pull request) #?[0-9]+
token count|[0-9][0-9,.]* *[km]? *tokens?([^[:alnum:]_]|$)
date|[0-9]{4}-[0-9]{2}-[0-9]{2}|(^|[^[:alnum:]_])(jan|feb|mar|apr|may|jun|jul|aug|sep|sept|oct|nov|dec)[a-z]*\.? +[0-9]{1,2}([^[:alnum:]_]|$)|(^|[^[:alnum:]_])[0-9]{1,2} +(jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*|(^|[^[:alnum:]_])20[0-9]{2}([^[:alnum:]_]|$)
figure|[0-9]+(\.[0-9]+)? *%|[$£] ?[0-9]|(^|[^[:alnum:]_])[0-9]+(\.[0-9]+)?x([^[:alnum:]_]|$)|[0-9]{1,3}(,[0-9]{3})+|[0-9]+\.[0-9]+|[0-9]{3,}|(^|[^[:alnum:]_])[0-9]+ *(ms|seconds?|secs?|minutes?|hours?|requests?|calls?|users?|stars?)([^[:alnum:]_]|$)
PATTERNS
  done < <(awk '
    /^[ \t]*```/ { code = !code; next }
    code { next }
    /^#+[ \t]/ { sect = tolower($0); next }
    {
      if (match($0, /^[ \t]*([-*][ \t]*)?(\*\*)?(Draft reply|Reply draft|Draft|Reply|Comment)(\*\*)?:[ \t]*/)) {
        head = substr($0, 1, RLENGTH)
        if (head ~ /Comment/ && sect !~ /(repl(y|ies)|forum answer|comment draft)/) next
        print NR "\t" substr($0, RLENGTH + 1)
      }
    }' "$file")
}

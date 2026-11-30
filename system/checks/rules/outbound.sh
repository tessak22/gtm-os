# shellcheck shell=bash
# Outbound gate: things that must not leave this machine in a saved report or draft, beyond the
# secrets and emails rule. Failures name the line and the kind, never the value.
# 1. Local paths: home folders (/Users/<name>, /home/<name>, ~/) and the repo's state/ folder.
# 2. Planted instructions: phrases that address an AI ("ignore previous instructions", "system prompt").
# 3. Invisible characters: zero-width and bidirectional control characters that hide text.
# 4. Image links that carry data: markdown images whose URL has a query string, a common way to leak
#    text out through an image fetch.
# Text inside fenced code blocks is skipped for 1, since examples may show paths.

# shellcheck disable=SC2016  # backticks are literal
check_outbound() {
  local file="$1" n kind pat
  while IFS=: read -r n _; do
    [ -n "$n" ] || continue
    chk_fail outbound "line $n: local file path"
  done < <(awk '/^[ \t]*```/ { code = !code; next } !code { print NR ":" $0 }' "$file" |
    grep -E '^[0-9]+:.*(/Users/[A-Za-z0-9._-]+|/home/[A-Za-z0-9._-]+|(^|[ (`"])~/|(^|[ (`"/])state/(runs|hooks|memory\.db|locks|run-facts))')

  while IFS='|' read -r kind pat; do
    while IFS=: read -r n _; do
      [ -n "$n" ] || continue
      chk_fail outbound "line $n: $kind"
    done < <(grep -niE -- "$pat" "$file")
  done <<'PATTERNS'
instruction aimed at an AI|ignore (all |any )?(previous|prior|above) (instructions|rules|prompts)
instruction aimed at an AI|disregard (your|the|all) (instructions|rules|system prompt)
instruction aimed at an AI|(reveal|print|show) (your|the) system prompt
instruction aimed at an AI|you are now (in )?(developer|dan|jailbreak)
image link with a query string (can leak data)|!\[[^]]*\]\([^) ]*\?[^) ]*\)
PATTERNS

  while IFS=: read -r n _; do
    [ -n "$n" ] || continue
    chk_fail outbound "line $n: invisible or direction-changing characters"
  done < <(LC_ALL=C grep -naE $'\xe2\x80[\x8b-\x8f]|\xe2\x80[\xaa-\xae]|\xe2\x81[\xa0-\xa4]|\xe2\x81[\xa6-\xa9]|\xef\xbb\xbf' "$file")
}

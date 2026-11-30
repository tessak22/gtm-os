# shellcheck shell=bash
# Secret redaction for anything that lands in memory. Source it, then pipe text through:
#   printf '%s' "$text" | gtm_redact
#
# Replaces with [redacted]:
#   - key shapes from system/checks/leak-patterns.txt (lines starting sk-, ghp_, xox)
#   - "Bearer <token>" (the word Bearer stays)
#   - long base64-like runs: 40+ characters of [A-Za-z0-9+/=_-]. A run that contains "/"
#     is redacted only when it mixes upper case, lower case, and digits, so plain file
#     paths survive while keys and tokens do not.
# Works with BSD and GNU sed and awk (bash 3.2, macOS default tools).

GTM_REDACT_PATTERNS="${GTM_REDACT_PATTERNS:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../checks" 2>/dev/null && pwd)/leak-patterns.txt}"

# Key-shape regexes, one per line. Falls back to built-in shapes when the file is missing.
gtm_redact_key_patterns() {
  local line found=0
  if [ -f "$GTM_REDACT_PATTERNS" ]; then
    while IFS= read -r line; do
      case "$line" in sk-*|ghp_*|xox*) printf '%s\n' "$line"; found=1 ;; esac
    done < "$GTM_REDACT_PATTERNS"
  fi
  if [ "$found" -eq 0 ]; then
    printf '%s\n' 'sk-[A-Za-z0-9_-]{20,}' 'ghp_[A-Za-z0-9]{20,}' 'xox[bp]-[A-Za-z0-9-]{10,}'
  fi
}

gtm_redact() {
  local args=() pat
  args+=(-e 's/([Bb]earer)[[:space:]]+[^[:space:]"]+/\1 [redacted]/g')
  while IFS= read -r pat; do
    [ -n "$pat" ] || continue
    # The patterns contain no "|", so it is a safe delimiter.
    args+=(-e "s|$pat|[redacted]|g")
  done < <(gtm_redact_key_patterns)
  sed -E "${args[@]}" | awk '
    function risky(s) {
      if (index(s, "/") == 0) return 1
      return (s ~ /[A-Z]/ && s ~ /[a-z]/ && s ~ /[0-9]/)
    }
    {
      line = $0; out = ""
      while (match(line, /[A-Za-z0-9+\/=_-]+/)) {
        tok = substr(line, RSTART, RLENGTH)
        out = out substr(line, 1, RSTART - 1)
        if (RLENGTH >= 40 && risky(tok)) out = out "[redacted]"; else out = out tok
        line = substr(line, RSTART + RLENGTH)
      }
      print out line
    }'
}

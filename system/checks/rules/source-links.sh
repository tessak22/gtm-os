# shellcheck shell=bash
# Sources on everything that makes a claim:
# 1. Every decision's evidence field is a link (http://, https://, file://), a repo path
#    under outputs/, knowledge/, or profile/, or "none" on a setup decision (artifact: none).
# 2. A bullet or table row with a figure in it (a number that is not a date, version,
#    ID, list marker, or a period label like "4-week") sits in a section that links a source somewhere. Sections named
#    Decisions, Coverage, Log, Deferred, Method, Sources, Notes, Window, Inputs, or any
#    kind of drafts are exempt, and so are reply drafts and table header rows.

check_source_links() {
  local file="$1" n line ev rows
  while IFS=$'\t' read -r n line; do
    if [[ "$line" =~ evidence:\ ([^ |]+) ]]; then
      ev="${BASH_REMATCH[1]}"
      if [[ "$ev" =~ ^(https?|file):// ]]; then :
      elif [[ "$ev" =~ ^(outputs|knowledge|profile)/[^[:space:]]+$ ]]; then :
      elif [ "$ev" = none ] && [[ "$line" =~ artifact:\ none ]]; then :
      else chk_fail source-links "line $n: decision evidence is not a link or repo path: $ev"
      fi
    else
      chk_fail source-links "line $n: decision has no evidence link"
    fi
  done < <(chk_decisions "$file")

  rows="$CHK_TMP/source-rows"
  # Candidate rows: "<line><TAB><line text>" for rows in non-exempt sections with no link
  # of their own, whose section has no link anywhere.
  awk '
    function islink(s) { return (s ~ /https?:\/\// || s ~ /\]\(file:\/\//) }
    /^[ \t]*```/ { code = !code; next }
    code { next }
    /^#+[ \t]/ {
      sect++; title = tolower($0); sub(/^#+[ \t]+/, "", title)
      exempt[sect] = (title ~ /^(decisions|coverage|log|deferred|method|methodology|sources|notes|window|inputs|reply drafts?|drafts?|social drafts?|forum answers?)([^a-z]|$)/)
      next
    }
    {
      if (islink($0)) linked[sect] = 1
      if ($0 ~ /^[ \t]*\|[ \t:|-]+\|[ \t]*$/) { if (prevrow) header[prevrow] = 1; prevrow = 0; next }
      prevrow = 0
      if (exempt[sect]) next
      if ($0 ~ /^[ \t]*([-*][ \t]+)?(\*\*)?(Draft|Reply|Draft reply|Reply draft|Comment)(\*\*)?:/) next
      if ($0 ~ /^[ \t]*[-*][ \t]+[^`]/ || $0 ~ /^[ \t]*\|/) {
        if ($0 ~ /^[ \t]*\|/) prevrow = NR
        if (!islink($0)) { n++; rown[n] = NR; rows[n] = $0; rsect[n] = sect }
      }
    }
    END {
      for (i = 1; i <= n; i++)
        if (!linked[rsect[i]] && !header[rown[i]]) print rown[i] "\t" rows[i]
    }' "$file" > "$rows"
  # Remove things that are not figures, then keep rows that still have a digit.
  while IFS=$'\t' read -r n line; do
    # shellcheck disable=SC2016
    if printf '%s\n' "$line" | sed -E \
      -e 's/`[^`]*`/ /g' \
      -e 's/[0-9]{4}-[0-9]{2}-[0-9]{2}(T[0-9:.]+Z?)?/ /g' \
      -e 's/(^|[^A-Za-z0-9/])#[0-9]+/\1 /g' \
      -e 's/[vV]?[0-9]+\.[0-9]+(\.[0-9]+)+/ /g' \
      -e 's/[vV][0-9]+(\.[0-9]+)*/ /g' \
      -e 's/[A-Z]{2,}-[0-9]+/ /g' \
      -e 's/(^|[^A-Za-z0-9])[0-9a-f]{7,40}([^A-Za-z0-9]|$)/\1 \2/g' \
      -e 's/(^|[^A-Za-z0-9])D[0-9]+/\1 /g' \
      -e 's/(Week|Q|H)[0-9]+/ /g' \
      -e 's/[0-9]+-(day|week|month|quarter|year)s?([^A-Za-z]|$)/ \2/g' \
      -e 's/[0-9]+(st|nd|rd|th)([^A-Za-z]|$)/ \2/g' \
      -e 's/^[[:space:]]*[0-9]+\.[[:space:]]//' \
      | grep -q '[0-9]'; then
      chk_fail source-links "line $n: figure with no source link in its section: $(chk_excerpt "$line")"
    fi
  done < "$rows"
}

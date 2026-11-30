# shellcheck shell=bash
# No email addresses (except example.com, example.org, example.net) and no secret key
# shapes. Failures name the line and the kind, never the value.

check_secrets_emails() {
  local file="$1" n m domain kind pat
  while IFS=: read -r n m; do
    [ -n "$n" ] || continue
    domain="${m##*@}"
    case "$(printf '%s' "$domain" | tr '[:upper:]' '[:lower:]')" in
      example.com|example.org|example.net) continue ;;
    esac
    chk_fail secrets-emails "line $n: email address at $domain"
  done < <(grep -noE '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}' "$file")

  while IFS='|' read -r kind pat; do
    while IFS=: read -r n _; do
      [ -n "$n" ] || continue
      chk_fail secrets-emails "line $n: looks like a secret key ($kind)"
    done < <(grep -nE -- "$pat" "$file")
  done <<'PATTERNS'
sk- key|(^|[^A-Za-z0-9])sk-[A-Za-z0-9_-]{20,}
GitHub token|(ghp|gho|ghs|ghu)_[A-Za-z0-9]{20,}
GitHub token|github_pat_[A-Za-z0-9_]{20,}
Slack token|xox[abprs]-[A-Za-z0-9-]{10,}
AWS key|AKIA[0-9A-Z]{16}
private key|-----BEGIN [A-Z ]*PRIVATE KEY-----
bearer token|[Bb]earer [A-Za-z0-9._~+/=-]{20,}
PATTERNS
}

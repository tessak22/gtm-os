# shellcheck shell=bash
# Public-URL check shared by system/fetch and system/checks/links. Works in bash 3.2.
#
#   urlcheck_syntax <url>    exit 0 when the URL is a plain http(s) URL with a public-looking host;
#                            otherwise prints the reason and returns 1
#   urlcheck <url>           urlcheck_syntax, then resolve the host and check every address.
#                            On success prints the curl --resolve value "host:port:addr" that pins
#                            the checked address (empty when no resolver tool exists; see below).
#                            Returns 1 (reason printed) when the URL or any address is not public,
#                            and 4 (reason printed) when the host does not resolve.
#   urlcheck_ip_public <ip>  exit 0 when an IPv4 or IPv6 address is public
#
# Refused: loopback (127/8, ::1), private (10/8, 172.16/12, 192.168/16), link-local (169.254/16,
# fe80::/10), CGNAT (100.64/10), unique-local IPv6 (fc00::/7), unspecified (0.0.0.0, ::), the rest of
# 0/8 and ::/8 (IPv4-mapped and compatible forms), and multicast or reserved (224/3, ff00::/8, fec0::/10).
# A host refused for any one of its addresses is refused, so a name cannot mix a public and a local one.
#
# Resolvers, first that answers: dig +short, getent ahosts, host; python3 socket.getaddrinfo only
# when none of those three is installed.
# With none of them installed, hosts are checked by name only (urlcheck_syntax refuses localhost,
# .local, .internal, numeric hosts, and the like), and urlcheck prints an empty pin: a public-looking
# name that a local DNS points at a private address would get through. Every common system has at
# least one of these tools, so this fallback is for odd minimal systems only.

# urlcheck_ipv4_public <a.b.c.d>: dotted decimal, no leading zeros.
urlcheck_ipv4_public() {
  local a b c d extra o
  IFS=. read -r a b c d extra <<< "$1"
  [ -z "$extra" ] || return 1
  for o in "$a" "$b" "$c" "$d"; do
    [[ "$o" =~ ^(0|[1-9][0-9]{0,2})$ ]] && [ "$o" -le 255 ] || return 1
  done
  [ "$a" -eq 0 ] && return 1                                   # 0/8, including 0.0.0.0
  [ "$a" -eq 10 ] && return 1                                  # private
  [ "$a" -eq 127 ] && return 1                                 # loopback
  [ "$a" -ge 224 ] && return 1                                 # multicast and reserved
  [ "$a" -eq 169 ] && [ "$b" -eq 254 ] && return 1             # link-local
  [ "$a" -eq 172 ] && [ "$b" -ge 16 ] && [ "$b" -le 31 ] && return 1
  [ "$a" -eq 192 ] && [ "$b" -eq 168 ] && return 1
  [ "$a" -eq 100 ] && [ "$b" -ge 64 ] && [ "$b" -le 127 ] && return 1   # CGNAT
  return 0
}

# urlcheck_ipv6_public <addr>: judged by its first 16 bits.
urlcheck_ipv6_public() {
  local a first v
  a="$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]')"
  a="${a%%\%*}"                                                # drop a zone id (fe80::1%en0)
  [[ "$a" =~ ^[0-9a-f:.]+$ ]] && [[ "$a" == *:* ]] || return 1
  case "$a" in ::*) return 1 ;; esac                           # ::, ::1, ::ffff:a.b.c.d, ::a.b.c.d
  first="${a%%:*}"
  [ "${#first}" -le 4 ] || return 1
  v=$((16#$first))
  [ "$v" -lt 256 ] && return 1                                 # ::/8 written out (0:0:...:1 and kin)
  [ "$v" -ge 64512 ] && [ "$v" -le 65023 ] && return 1         # fc00::/7 unique-local
  [ "$v" -ge 65152 ] && [ "$v" -le 65279 ] && return 1         # fe80::/10 link-local, fec0::/10 site-local
  [ "$v" -ge 65280 ] && return 1                               # ff00::/8 multicast
  return 0
}

urlcheck_ip_public() {
  case "$1" in
    *:*) urlcheck_ipv6_public "$1" ;;
    *) urlcheck_ipv4_public "$1" ;;
  esac
}

# urlcheck_syntax <url>: the URL is a plain http(s) URL whose host looks public.
urlcheck_syntax() {
  local u="$1" rest authority host port last lc
  [ "${#u}" -le 2048 ] || { echo "URL longer than 2048 characters"; return 1; }
  case "$u" in -*) echo "options are not allowed, only a URL"; return 1 ;; esac
  case "$u" in *$'\n'*|*$'\r'*) echo "URL holds a line break"; return 1 ;; esac
  if printf '%s' "$u" | LC_ALL=C grep -q '[[:space:][:cntrl:]\\]'; then
    echo "URL holds spaces, control characters, or backslashes"; return 1
  fi
  # LC_ALL=C: bytes, so non-ASCII hosts never slip past the character classes below.
  if ! printf '%s' "$u" | LC_ALL=C grep -qE '^https?://[^/?#]+([/?#].*)?$'; then
    echo "only http:// and https:// URLs are allowed"; return 1
  fi
  rest="${u#*://}"
  authority="${rest%%[/?#]*}"
  case "$authority" in *@*) echo "user names and passwords in URLs are not allowed"; return 1 ;; esac
  case "$authority" in \[*) echo "IP address hosts are not allowed"; return 1 ;; esac
  host="${authority%%:*}"
  if [ "$host" != "$authority" ]; then
    port="${authority#*:}"
    [[ "$port" =~ ^[0-9]{1,5}$ ]] || { echo "bad port"; return 1; }
  fi
  [ -n "$host" ] || { echo "no host"; return 1; }
  # A trailing dot would make the pinned address (curl --resolve) miss the host curl looks up.
  case "$host" in *.) echo "host '$host' ends with a dot"; return 1 ;; esac
  lc="$(printf '%s' "$host" | tr '[:upper:]' '[:lower:]')"
  if ! printf '%s' "$lc" | LC_ALL=C grep -qE '^[a-z0-9]([a-z0-9-]*[a-z0-9])?(\.[a-z0-9]([a-z0-9-]*[a-z0-9])?)*$'; then
    echo "host '$host' is not a plain domain name"; return 1
  fi
  case "$lc" in
    localhost|*.localhost|*.local|*.internal|*.home.arpa|*.lan)
      echo "local hosts are not allowed"; return 1 ;;
  esac
  if [[ "$lc" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    if ! [[ "$lc" =~ ^(0|[1-9][0-9]{0,2})(\.(0|[1-9][0-9]{0,2})){3}$ ]]; then
      echo "IP address with leading zeros"; return 1
    fi
    urlcheck_ipv4_public "$lc" || { echo "private, loopback, and link-local addresses are not allowed"; return 1; }
    return 0
  fi
  # A name must end in a letter-only (or punycode) top-level label. This refuses numeric and
  # hex host forms such as 2130706433 or 0x7f.1 that curl would treat as an IP address.
  last="${lc##*.}"
  if ! [[ "$last" =~ ^[a-z]{2,63}$ ]] && ! [[ "$last" =~ ^xn--[a-z0-9-]+$ ]]; then
    echo "host '$host' has no valid top-level domain"; return 1
  fi
  return 0
}

# urlcheck_lookup <host>: the host's addresses, one per line, from the first resolver that answers.
# Returns 3 when no resolver tool is installed.
urlcheck_lookup() {
  local h="$1" out="" tried=0
  if command -v dig >/dev/null 2>&1; then
    tried=1
    out="$( { dig +short +time=3 +tries=1 A "$h"; dig +short +time=3 +tries=1 AAAA "$h"; } 2>/dev/null)"
  fi
  if [ -z "$(printf '%s\n' "$out" | urlcheck_only_ips)" ] && command -v getent >/dev/null 2>&1; then
    tried=1
    out="$(getent ahosts "$h" 2>/dev/null | awk '{ print $1 }')"
  fi
  if [ -z "$(printf '%s\n' "$out" | urlcheck_only_ips)" ] && command -v host >/dev/null 2>&1; then
    tried=1
    out="$(host -W 3 "$h" 2>/dev/null | awk '/ has (IPv6 )?address / { print $NF }')"
  fi
  # python3 only when no DNS tool exists (on a Mac without developer tools, python3 is a stub
  # that opens an install dialog).
  if [ "$tried" = 0 ] && command -v python3 >/dev/null 2>&1; then
    tried=1
    out="$(python3 -I -c 'import socket, sys
try:
    infos = socket.getaddrinfo(sys.argv[1], None)
except Exception:
    sys.exit(0)
for a in sorted({i[4][0] for i in infos}):
    print(a)' "$h" 2>/dev/null)"
  fi
  [ "$tried" = 1 ] || return 3
  printf '%s\n' "$out" | urlcheck_only_ips
  return 0
}

# Keep the lines that are IP addresses (resolvers also print CNAME targets and notes).
urlcheck_only_ips() {
  LC_ALL=C grep -E '^([0-9]{1,3}(\.[0-9]{1,3}){3}|[0-9A-Fa-f:]*:[0-9A-Fa-f:.]*(%[A-Za-z0-9._-]+)?)$' | awk '!seen[$0]++'
}

# urlcheck <url>: syntax, then every resolved address. Prints the pin ("host:port:addr") on success.
urlcheck() {
  local u="$1" why rest authority host port addrs a pick="" rc
  why="$(urlcheck_syntax "$u")" || { printf '%s\n' "$why"; return 1; }
  rest="${u#*://}"
  authority="${rest%%[/?#]*}"
  host="${authority%%:*}"
  if [ "$host" != "$authority" ]; then port="${authority#*:}"
  else case "$u" in [Hh][Tt][Tt][Pp][Ss]:*) port=443 ;; *) port=80 ;; esac
  fi
  if [[ "$host" =~ ^[0-9.]+$ ]]; then
    printf '%s:%s:%s\n' "$host" "$port" "$host"
    return 0
  fi
  addrs="$(urlcheck_lookup "$host")"
  rc=$?
  if [ "$rc" -eq 3 ]; then
    # No resolver tool: checked by name only (see the top of this file).
    return 0
  fi
  if [ -z "$addrs" ]; then
    echo "host '$host' did not resolve"
    return 4
  fi
  while IFS= read -r a; do
    [ -n "$a" ] || continue
    if ! urlcheck_ip_public "$a"; then
      echo "host '$host' points at a private, loopback, or link-local address ($a)"
      return 1
    fi
    case "$a" in
      *:*) [ -n "$pick" ] || pick="[$a]" ;;
      *) case "$pick" in ''|\[*) pick="$a" ;; esac ;;
    esac
  done <<< "$addrs"
  printf '%s:%s:%s\n' "$host" "$port" "$pick"
  return 0
}

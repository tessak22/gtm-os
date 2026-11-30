# shellcheck shell=bash
# GTM OS shared config. Source it: . "$(dirname "$0")/lib/config.sh"
# Works in bash 3.2 (macOS default).

# Repo root. GTM_ROOT wins; otherwise the folder above system/.
# From a git worktree, resolves to the main checkout so state/ and os.conf are shared.
gtm_root() {
  if [ -n "${GTM_ROOT:-}" ]; then echo "$GTM_ROOT"; return; fi
  local here root common
  here="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
  root="$here"
  if common="$(git -C "$here" rev-parse --path-format=absolute --git-common-dir 2>/dev/null)"; then
    case "$common" in
      */.git) root="${common%/.git}" ;;
    esac
  fi
  echo "$root"
}

# State dir (gitignored runtime). GTM_STATE_ROOT wins. Created if missing.
gtm_state() {
  local s="${GTM_STATE_ROOT:-$(gtm_root)/state}"
  mkdir -p "$s"
  echo "$s"
}

# Load os.conf and validate. Prints a plain-English problem and returns 2 on error.
gtm_load_conf() {
  local conf
  conf="${GTM_CONF:-$(gtm_root)/os.conf}"
  if [ ! -f "$conf" ]; then
    echo "os.conf: not found at $conf" >&2
    return 2
  fi
  # shellcheck source=/dev/null
  . "$conf"
  local p
  if [ -z "${PRODUCTS:-}" ]; then
    echo "os.conf: PRODUCTS is empty; add at least one product name" >&2
    return 2
  fi
  for p in $PRODUCTS; do
    if ! [[ "$p" =~ ^[a-z0-9-]+$ ]]; then
      echo "os.conf: product name '$p' must use lowercase letters, numbers, and hyphens only" >&2
      return 2
    fi
    if [ "$p" = voices ]; then
      echo "os.conf: 'voices' is reserved for profile/voices/; pick another product name" >&2
      return 2
    fi
  done
  case "${QUIVER:-off}" in off|hosted) ;; *)
    echo "os.conf: QUIVER must be \"off\" or \"hosted\" (got \"$QUIVER\")" >&2; return 2 ;;
  esac
  case "${QUIVER_FEEDBACK:-ask}" in ask|auto|off) ;; *)
    echo "os.conf: QUIVER_FEEDBACK must be ask, auto, or off (got \"$QUIVER_FEEDBACK\")" >&2; return 2 ;;
  esac
  case "${MEMORY_BACKEND:-sqlite}" in sqlite|postgres|none) ;; *)
    echo "os.conf: MEMORY_BACKEND must be sqlite, postgres, or none (got \"$MEMORY_BACKEND\")" >&2; return 2 ;;
  esac
  return 0
}

# gtm_conf KEY [DEFAULT]
gtm_conf() {
  local v
  eval "v=\${$1:-}"
  if [ -n "$v" ]; then echo "$v"; else echo "${2:-}"; fi
}

# One product per line.
gtm_products() {
  local p
  for p in ${PRODUCTS:-}; do echo "$p"; done
}

# Variable-safe form of a name: hyphens become underscores.
gtm_varname() { echo "$1" | tr '-' '_'; }

# gtm_product_var PRODUCT KEY -> KEY_<product> or KEY
gtm_product_var() {
  local key v; key="$2_$(gtm_varname "$1")"
  eval "v=\${$key:-}"
  if [ -n "$v" ]; then echo "$v"; else gtm_conf "$2"; fi
}

# Exit 0 if JOB is in ENABLED_JOBS.
gtm_job_enabled() {
  local j
  for j in ${ENABLED_JOBS:-}; do [ "$j" = "$1" ] && return 0; done
  return 1
}

# Model for a job: MODEL_<job> or MODEL_DEFAULT (default "sonnet").
gtm_model() {
  local key v; key="MODEL_$(gtm_varname "$1")"
  eval "v=\${$key:-}"
  if [ -n "$v" ]; then echo "$v"; else echo "${MODEL_DEFAULT:-sonnet}"; fi
}

# Store mode for a product: "quiver" when QUIVER for it is hosted, else "files".
gtm_store_mode() {
  if [ "$(gtm_product_var "$1" QUIVER)" = hosted ]; then echo quiver; else echo files; fi
}

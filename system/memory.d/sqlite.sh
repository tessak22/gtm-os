# shellcheck shell=bash
# SQLite backend for system/memory. Sourced; expects gtm_state and MEM_DIR.
#
# Values never get built into SQL text. Each one is hex-encoded and bound with
# `.param set :name x'<hex>'`, so only [0-9a-f] reaches the parser, and the SQL
# reads it back with CAST(:name AS TEXT). Integers are validated by the caller.

MEM_DB="$(gtm_state)/memory.db"

# Bind a text value: _p NAME VALUE
_p() { printf ".param set :%s x'%s'\n" "$1" "$(printf '%s' "$2" | od -An -v -tx1 | tr -d ' \n')"; }
# Bind text, or NULL when empty.
_pn() { if [ -n "$2" ]; then _p "$1" "$2"; else printf '.param set :%s NULL\n' "$1"; fi; }
# Bind a validated integer, or NULL when empty.
_pi() { printf '.param set :%s %s\n' "$1" "${2:-NULL}"; }

# WAL lets hooks and jobs read while another process writes. Set once per file.
_init() {
  [ -s "$MEM_DB" ] && return 0
  sqlite3 -init /dev/null -batch "$MEM_DB" '.timeout 5000' 'PRAGMA journal_mode = WAL;' >/dev/null
}

# Run a script from stdin against the database. The schema (all IF NOT EXISTS) runs
# first in the same process, so first use and concurrent first use both work.
_sql() {
  _init || return 1
  { printf '.timeout 5000\n'; cat "$MEM_DIR/memory.d/schema.sql"; printf '.headers off\n.mode list\n'; cat; } |
    sqlite3 -init /dev/null -batch -bail "$MEM_DB"
}

# Same, with rows printed as JSONL.
_sql_jsonl() {
  { printf '.mode json\n'; cat; } | _sql | jq -c '.[]'
}

# Read a bound text value back in SQL: $(_t name) -> CAST(:name AS TEXT)
_t() { printf 'CAST(:%s AS TEXT)' "$1"; }

mem_add() {
  {
    _p kind "$1"; _p title "$2"; _pn body "$3"; _pn source "$4"; _pn product "$5"; _pn job "$6"
    _pn session "$7"; _pn tags "$8"; _pn trust "$9"; _pn links "${10}"; _pi sup "${11}"
    cat <<SQL
INSERT INTO observations (kind, title, body, source, product, job, session_id, tags, trust, links, supersedes_id)
VALUES ($(_t kind), $(_t title), $(_t body), $(_t source), $(_t product), $(_t job),
        $(_t session), $(_t tags), $(_t trust), $(_t links), :sup)
RETURNING id;
SQL
  } | _sql
}

mem_search() {
  {
    _p q "$1"; _pi n "$2"
    cat <<SQL
SELECT o.id, o.created_at, o.kind, o.title,
       snippet(observations_fts, -1, '', '', '...', 16) AS snippet
FROM observations_fts
JOIN observations o ON o.id = observations_fts.rowid
WHERE observations_fts MATCH $(_t q)
  AND NOT EXISTS (SELECT 1 FROM observations s WHERE s.supersedes_id = o.id)
ORDER BY bm25(observations_fts), o.created_at DESC, o.id DESC
LIMIT :n;
SQL
  } | _sql_jsonl
}

mem_seen() {
  local hit
  hit="$({
    _p j "$1"; _p p "$2"; _p k "$3"
    echo "SELECT 1 FROM seen WHERE job = $(_t j) AND product = $(_t p) AND item_key = $(_t k) LIMIT 1;"
  } | _sql)" || return 2
  [ "$hit" = 1 ]
}

mem_mark_seen() {
  {
    _p j "$1"; _p p "$2"; _p k "$3"; _pi o "$4"
    cat <<SQL
INSERT INTO seen (job, product, item_key, observation_id)
VALUES ($(_t j), $(_t p), $(_t k), :o)
ON CONFLICT (job, product, item_key) DO UPDATE SET
  last_seen = excluded.last_seen,
  observation_id = COALESCE(excluded.observation_id, seen.observation_id);
SQL
  } | _sql
}

mem_recent() {
  {
    _pn k "$1"; _pi n "$2"
    cat <<SQL
SELECT id, created_at, session_id, source, product, job, kind, title, body, tags, trust, links, supersedes_id
FROM observations
WHERE :k IS NULL OR kind = $(_t k)
ORDER BY created_at DESC, id DESC
LIMIT :n;
SQL
  } | _sql_jsonl
}

mem_run_start() {
  {
    _p j "$1"; _p p "$2"; _pn m "$3"; _pn h "$4"
    echo "INSERT INTO runs (job, product, model, job_hash) VALUES ($(_t j), $(_t p), $(_t m), $(_t h)) RETURNING id;"
  } | _sql
}

mem_run_end() {
  {
    _pi id "$1"; _pi e "$2"; _pi c "$3"; _pn l "$4"
    cat <<SQL
UPDATE runs SET ended_at = strftime('%Y-%m-%dT%H:%M:%fZ', 'now'),
  exit_code = :e, decision_count = :c, log_path = $(_t l)
WHERE id = :id;
SQL
  } | _sql
}

mem_decision_upsert() {
  {
    _p d "$1"; _pi n "$2"; _pn p "$3"; _pn s "$4"; _pn q "$5"; _p r "$6"; _p st "$7"; _pn h "$8"; _pn res "$9"
    cat <<SQL
INSERT INTO decisions (date, number, product, skill, question, recommend, status, line_hash, result, approved_at)
VALUES ($(_t d), :n, $(_t p), $(_t s), $(_t q), $(_t r), $(_t st), $(_t h), $(_t res),
        CASE WHEN $(_t st) = 'open' THEN NULL ELSE strftime('%Y-%m-%dT%H:%M:%fZ', 'now') END)
ON CONFLICT (date, number) DO UPDATE SET
  product = excluded.product, skill = excluded.skill, question = excluded.question,
  recommend = excluded.recommend, status = excluded.status, line_hash = excluded.line_hash,
  result = COALESCE(excluded.result, decisions.result),
  approved_at = CASE
    WHEN excluded.status = 'open' THEN NULL
    ELSE COALESCE(decisions.approved_at, excluded.approved_at)
  END;
SQL
  } | _sql
}

mem_export() {
  _sql_jsonl <<'SQL'
SELECT 'observations' AS "table", * FROM observations ORDER BY id;
SELECT 'seen' AS "table", * FROM seen ORDER BY rowid;
SELECT 'runs' AS "table", * FROM runs ORDER BY id;
SELECT 'decisions' AS "table", * FROM decisions ORDER BY id;
SQL
}

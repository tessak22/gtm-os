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

# Columns added to runs after the first release, as "name TYPE" lines. schema.sql has them for new files;
# _migrate adds any that an older file is missing.
_RUN_COLS="duration_ms INTEGER
cost_usd REAL
num_turns INTEGER
input_tokens INTEGER
output_tokens INTEGER
cache_read_tokens INTEGER
cache_write_tokens INTEGER
tool_calls TEXT
checks_failed INTEGER
trace_path TEXT
harness_version TEXT
shared_hash TEXT
prompt_bytes INTEGER"

# Add missing runs columns to an existing database, once per process. If a concurrent run added a column
# first, its ALTER fails with "duplicate column"; that is ignored, since the column is there either way.
_MIGRATED=0
_migrate() {
  [ "$_MIGRATED" = 1 ] && return 0
  _MIGRATED=1
  [ -s "$MEM_DB" ] || return 0
  local have col typ script=""
  have="$(sqlite3 -init /dev/null -batch "$MEM_DB" '.timeout 5000' \
    "SELECT group_concat(name, ' ') FROM pragma_table_info('runs');" 2>/dev/null)"
  [ -n "$have" ] || return 0 # no runs table yet: schema.sql creates it with every column
  while read -r col typ; do
    [ -n "$col" ] || continue
    case " $have " in *" $col "*) ;; *) script="${script}ALTER TABLE runs ADD COLUMN $col $typ;"$'\n' ;; esac
  done < <(printf '%s\n' "$_RUN_COLS")
  [ -n "$script" ] || return 0
  # No -bail: one duplicate column does not stop the rest.
  printf '.timeout 5000\n%s' "$script" | sqlite3 -init /dev/null -batch "$MEM_DB" >/dev/null 2>&1
  return 0
}

# Run a script from stdin against the database. The schema (all IF NOT EXISTS) runs
# first in the same process, so first use and concurrent first use both work.
_sql() {
  _init || return 1
  _migrate
  { printf '.timeout 5000\n'; cat "$MEM_DIR/memory.d/schema.sql"; printf '.headers off\n.mode list\n'; cat; } |
    sqlite3 -init /dev/null -batch -bail "$MEM_DB"
}

# Same, with rows printed as JSONL.
_sql_jsonl() (
  set -o pipefail
  { printf '.mode json\n'; cat; } | _sql | jq -c '.[]'
)

# Read a bound text value back in SQL: $(_t name) -> CAST(:name AS TEXT)
_t() { printf 'CAST(:%s AS TEXT)' "$1"; }

# SQL condition: observation <alias> is current (no newer version supersedes it, not forgotten).
_current() {
  printf '(NOT EXISTS (SELECT 1 FROM observations s WHERE s.supersedes_id = %s.id) AND NOT EXISTS (SELECT 1 FROM forgotten f WHERE f.observation_id = %s.id))' "$1" "$1"
}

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
    _p q "$1"; _pi n "$2"; _pi all "${3:-0}"
    cat <<SQL
SELECT o.id, o.created_at, o.kind, o.title,
       snippet(observations_fts, -1, '', '', '...', 16) AS snippet
FROM observations_fts
JOIN observations o ON o.id = observations_fts.rowid
WHERE observations_fts MATCH $(_t q)
  AND (:all OR $(_current o))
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
    _pn k "$1"; _pi n "$2"; _pi all "${3:-0}"
    cat <<SQL
SELECT id, created_at, session_id, source, product, job, kind, title, body, tags, trust, links, supersedes_id
FROM observations o
WHERE (:k IS NULL OR kind = $(_t k)) AND (:all OR $(_current o))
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
    _pi id "$1"; _pi e "$2"; _pi c "$3"; _pn l "$4"; _pn mx "${5:-}"
    cat <<SQL
UPDATE runs SET ended_at = strftime('%Y-%m-%dT%H:%M:%fZ', 'now'),
  exit_code = :e, decision_count = :c, log_path = $(_t l),
  duration_ms        = json_extract($(_t mx), '\$.duration_ms'),
  cost_usd           = json_extract($(_t mx), '\$.cost_usd'),
  num_turns          = json_extract($(_t mx), '\$.num_turns'),
  input_tokens       = json_extract($(_t mx), '\$.input_tokens'),
  output_tokens      = json_extract($(_t mx), '\$.output_tokens'),
  cache_read_tokens  = json_extract($(_t mx), '\$.cache_read_tokens'),
  cache_write_tokens = json_extract($(_t mx), '\$.cache_write_tokens'),
  tool_calls         = CASE WHEN json_type($(_t mx), '\$.tool_calls') = 'object'
                            THEN json_extract($(_t mx), '\$.tool_calls') END,
  checks_failed      = json_extract($(_t mx), '\$.checks_failed'),
  trace_path         = json_extract($(_t mx), '\$.trace'),
  harness_version    = json_extract($(_t mx), '\$.harness_version'),
  shared_hash        = json_extract($(_t mx), '\$.shared_hash'),
  prompt_bytes       = json_extract($(_t mx), '\$.prompt_bytes')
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
SELECT 'observation_history' AS "table", * FROM observation_history ORDER BY id;
SELECT 'forgotten' AS "table", * FROM forgotten ORDER BY observation_id;
SQL
}

# Search for recall's re-ranking: current observations only, with rank (higher is better),
# product, and the lowercased start of the text so the caller can weight query words.
mem_search_scored() {
  {
    _p q "$1"; _pi n "$2"
    cat <<SQL
SELECT o.id, o.created_at, o.kind, o.title, o.product,
       snippet(observations_fts, -1, '', '', '...', 16) AS snippet,
       -bm25(observations_fts) AS rank,
       lower(o.title || ' ' || coalesce(o.tags, '') || ' ' || substr(coalesce(o.body, ''), 1, 2000)) AS text
FROM observations_fts
JOIN observations o ON o.id = observations_fts.rowid
WHERE observations_fts MATCH $(_t q)
  AND $(_current o)
ORDER BY bm25(observations_fts), o.created_at DESC, o.id DESC
LIMIT :n;
SQL
  } | _sql_jsonl
}

# mem_update <id> <reason> <set_title 0|1> <title> <set_body> <body> <set_tags> <tags> <set_trust> <trust>
# Copies the current version into observation_history, then changes the fields that are set.
# An empty body, tags, or trust becomes NULL. Prints the id, or nothing when there is no
# current observation with that id (missing or forgotten).
mem_update() {
  {
    _pi id "$1"; _p reason "$2"
    _pi st "$3"; _p title "$4"; _pi sb "$5"; _pn body "$6"
    _pi sg "$7"; _pn tags "$8"; _pi sr "$9"; _pn trust "${10}"
    cat <<SQL
BEGIN IMMEDIATE;
INSERT INTO observation_history (observation_id, title, body, tags, trust, reason)
SELECT o.id, o.title, o.body, o.tags, o.trust, $(_t reason) FROM observations o
WHERE o.id = :id AND NOT EXISTS (SELECT 1 FROM forgotten f WHERE f.observation_id = o.id);
UPDATE observations SET
  title = CASE WHEN :st THEN $(_t title) ELSE title END,
  body  = CASE WHEN :sb THEN $(_t body) ELSE body END,
  tags  = CASE WHEN :sg THEN $(_t tags) ELSE tags END,
  trust = CASE WHEN :sr THEN $(_t trust) ELSE trust END
WHERE id = :id AND NOT EXISTS (SELECT 1 FROM forgotten f WHERE f.observation_id = observations.id)
RETURNING id;
COMMIT;
SQL
  } | _sql
}

# mem_forget <id> <reason>: tombstone a current observation. Prints the id, or nothing when
# there is no such observation or it is already forgotten.
mem_forget() {
  {
    _pi id "$1"; _p reason "$2"
    cat <<SQL
INSERT INTO forgotten (observation_id, reason, hard)
SELECT o.id, $(_t reason), 0 FROM observations o
WHERE o.id = :id AND NOT EXISTS (SELECT 1 FROM forgotten f WHERE f.observation_id = o.id)
RETURNING observation_id;
SQL
  } | _sql
}

# mem_forget_hard <id> [reason]: delete the observation, its history, and its full-text entry
# (the delete trigger removes that), clear references to it, and leave a content-free
# tombstone. secure_delete zeroes the freed pages; the FTS merge and WAL checkpoint keep old
# copies out of index segments and the write-ahead log. Prints the id, or nothing when the
# observation does not exist.
mem_forget_hard() {
  local out
  out="$({
    _pi id "$1"; _pn reason "$2"
    # The pragma echoes its new value; .output keeps that out of the id we print.
    cat <<SQL
.output /dev/null
PRAGMA secure_delete = ON;
.output stdout
BEGIN IMMEDIATE;
INSERT INTO forgotten (observation_id, reason, hard)
SELECT o.id, $(_t reason), 1 FROM observations o WHERE o.id = :id
ON CONFLICT (observation_id) DO UPDATE SET
  hard = 1, forgotten_at = excluded.forgotten_at, reason = COALESCE(excluded.reason, forgotten.reason);
UPDATE seen SET observation_id = NULL WHERE observation_id = :id;
UPDATE observations SET supersedes_id = NULL WHERE supersedes_id = :id;
DELETE FROM observation_history WHERE observation_id = :id;
DELETE FROM observations WHERE id = :id RETURNING id;
COMMIT;
SQL
  } | _sql)" || return 1
  [ -n "$out" ] || return 0
  printf '%s\n' \
    'PRAGMA secure_delete = ON;' \
    "INSERT INTO observations_fts(observations_fts) VALUES ('optimize');" \
    'PRAGMA wal_checkpoint(TRUNCATE);' | _sql >/dev/null || return 1
  printf '%s\n' "$out"
}

# mem_history <id>: JSONL, newest first. {"v":"current", ...} for the live row, then one
# {"v":"old", ...} per replaced version, then {"v":"forgotten", ...} when there is a tombstone.
mem_history() {
  {
    _pi id "$1"
    cat <<SQL
SELECT 'current' AS v, id, created_at, title, body, tags, trust, supersedes_id,
       (SELECT min(s.id) FROM observations s WHERE s.supersedes_id = o.id) AS superseded_by
FROM observations o WHERE id = :id;
SELECT 'old' AS v, observation_id AS id, replaced_at, title, body, tags, trust, reason
FROM observation_history h WHERE h.observation_id = :id ORDER BY h.id DESC;
SELECT 'forgotten' AS v, observation_id AS id, forgotten_at, reason, hard
FROM forgotten WHERE observation_id = :id;
SQL
  } | _sql_jsonl
}

# shellcheck shell=bash
# SQLite backend for system/memory. Sourced; expects gtm_state and MEM_DIR.
#
# Values never get built into SQL text. Each one is hex-encoded and bound with
# `.param set :name x'<hex>'`, so only [0-9a-f] reaches the parser, and the SQL
# reads it back with CAST(:name AS TEXT). Integers are validated by the caller.
#
# Full-text search needs FTS5, which some sqlite3 builds leave out (the GitHub Actions macOS
# runner's, for one). Without it memory still works: search falls back to simple word
# matching, and writes mark the index stale. With it, the write functions keep the index in
# step themselves (no triggers, so a sqlite3 without FTS5 can still write to the same file),
# and _prepare makes or rebuilds the index whenever it is missing or stale.

MEM_DB="$(gtm_state)/memory.db"

# FTS5 probe, once per process. GTM_SQLITE_NO_FTS=1 forces the fallback, for tests.
if [ "${GTM_SQLITE_NO_FTS:-0}" != 1 ] &&
  sqlite3 -init /dev/null -batch :memory: 'CREATE VIRTUAL TABLE temp.x USING fts5(y);' >/dev/null 2>&1; then
  MEM_FTS=1
else
  MEM_FTS=0
fi
mem_fts_available() { [ "$MEM_FTS" = 1 ]; }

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
# _prepare adds any that an older file is missing.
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

# Once per process: add missing runs columns to an existing database, and decide whether the
# full-text index needs schema-fts.sql (FTS5 is available and the index is missing or stale).
# If a concurrent run added a column first, its ALTER fails with "duplicate column"; that is
# ignored, since the column is there either way.
_PREPARED=0
_FTS_SYNC=0
_prepare() {
  [ "$_PREPARED" = 1 ] && return 0
  _PREPARED=1
  _FTS_SYNC="$MEM_FTS" # a new file needs the index made
  [ -s "$MEM_DB" ] || return 0
  local state have col typ script=""
  # One process for all three facts. The memory_meta query comes last: on a database from before
  # memory_meta it fails, the line is missing, and the index gets one rebuild.
  state="$(sqlite3 -init /dev/null -batch "$MEM_DB" '.timeout 5000' \
    "SELECT coalesce((SELECT group_concat(name, ' ') FROM pragma_table_info('runs')), '');
     SELECT count(*) FROM sqlite_master WHERE type = 'table' AND name = 'observations_fts';
     SELECT count(*) FROM memory_meta WHERE key = 'fts_stale';" 2>/dev/null)"
  if [ "$MEM_FTS" = 1 ] && [ "$(printf '%s\n' "$state" | sed -n '2,3p' | tr '\n' ' ')" = "1 0 " ]; then
    _FTS_SYNC=0
  fi
  have="$(printf '%s\n' "$state" | sed -n 1p)"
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
# first in the same process, so first use and concurrent first use both work; so does the
# full-text schema when _prepare says the index needs it.
_sql() {
  _init || return 1
  _prepare
  {
    printf '.timeout 5000\n'
    cat "$MEM_DIR/memory.d/schema.sql"
    if [ "$_FTS_SYNC" = 1 ]; then cat "$MEM_DIR/memory.d/schema-fts.sql"; fi
    printf '.headers off\n.mode list\n'
    cat
  } | sqlite3 -init /dev/null -batch -bail "$MEM_DB"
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

# Index upkeep for the write functions. With FTS5, _fts_del and _fts_ins remove and add the
# observations matched by a WHERE clause on alias o (remove before a change, add after it).
# Without FTS5 they mark the index stale instead, so the next run with FTS5 rebuilds it.
_fts_stale() { echo "INSERT OR REPLACE INTO memory_meta (key, value) VALUES ('fts_stale', '1');"; }
_fts_del() {
  if [ "$MEM_FTS" = 1 ]; then
    printf "INSERT INTO observations_fts(observations_fts, rowid, title, body, tags)\n  SELECT 'delete', o.id, o.title, o.body, o.tags FROM observations o WHERE %s;\n" "$1"
  else
    _fts_stale
  fi
}
_fts_ins() {
  if [ "$MEM_FTS" = 1 ]; then
    printf 'INSERT INTO observations_fts(rowid, title, body, tags)\n  SELECT o.id, o.title, o.body, o.tags FROM observations o WHERE %s;\n' "$1"
  else
    _fts_stale
  fi
}

# Fallback search, when sqlite3 has no FTS5. The words of a full-text query ("a" OR "b"),
# lowercased and trimmed of punctuation, as a JSON array for :w.
_words_json() {
  jq -cn --arg q "$1" '[$q | scan("\"([^\"]*)\"") | .[0] | ascii_downcase
    | gsub("^[[:punct:]]+|[[:punct:]]+$"; "") | select(length > 0)] | unique'
}

# _like_hits <condition on o>: a WITH clause giving hits(id, nw, nt, pos) for observations
# whose title, tags, or body contain at least one word of :w, case-insensitive. nw: words
# found anywhere; nt: words found in the title; pos: where the earliest body match starts.
# Callers order by nw + nt (a title word counts double), then newest first.
_like_hits() {
  cat <<SQL
WITH w(w) AS (SELECT DISTINCT CAST(value AS TEXT) FROM json_each($(_t w))),
hits AS (
  SELECT o.id, count(*) AS nw,
         sum(instr(lower(o.title), w.w) > 0) AS nt,
         min(nullif(instr(lower(coalesce(o.body, '')), w.w), 0)) AS pos
  FROM observations o JOIN w
    ON instr(lower(o.title || ' ' || coalesce(o.tags, '') || ' ' || coalesce(o.body, '')), w.w) > 0
  WHERE $1
  GROUP BY o.id
)
SQL
}

# Snippet for a fallback hit (aliases h and o): about 120 characters of the body around its
# first match, or the start of the body (the title when there is none) for a title or tag match.
_like_snippet() {
  cat <<'SQL'
CASE WHEN h.pos IS NULL THEN
  substr(coalesce(o.body, o.title), 1, 120) || CASE WHEN length(coalesce(o.body, o.title)) > 120 THEN '...' ELSE '' END
ELSE
  CASE WHEN h.pos > 40 THEN '...' ELSE '' END || substr(o.body, max(h.pos - 40, 1), 120)
  || CASE WHEN length(o.body) >= max(h.pos - 40, 1) + 120 THEN '...' ELSE '' END
END
SQL
}

mem_add() {
  {
    _p kind "$1"; _p title "$2"; _pn body "$3"; _pn source "$4"; _pn product "$5"; _pn job "$6"
    _pn session "$7"; _pn tags "$8"; _pn trust "$9"; _pn links "${10}"; _pi sup "${11}"
    cat <<SQL
BEGIN IMMEDIATE;
INSERT INTO observations (kind, title, body, source, product, job, session_id, tags, trust, links, supersedes_id)
VALUES ($(_t kind), $(_t title), $(_t body), $(_t source), $(_t product), $(_t job),
        $(_t session), $(_t tags), $(_t trust), $(_t links), :sup)
RETURNING id;
$(_fts_ins "o.id = last_insert_rowid()")
COMMIT;
SQL
  } | _sql
}

mem_search() {
  if [ "$MEM_FTS" != 1 ]; then
    {
      _p w "$(_words_json "$1")"; _pi n "$2"; _pi all "${3:-0}"
      _like_hits "(:all OR $(_current o))"
      cat <<SQL
SELECT o.id, o.created_at, o.kind, o.title, $(_like_snippet) AS snippet
FROM hits h JOIN observations o ON o.id = h.id
ORDER BY h.nw + h.nt DESC, o.created_at DESC, o.id DESC
LIMIT :n;
SQL
    } | _sql_jsonl
    return
  fi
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
  if [ "$MEM_FTS" != 1 ]; then
    {
      _p w "$(_words_json "$1")"; _pi n "$2"
      _like_hits "$(_current o)"
      cat <<SQL
SELECT o.id, o.created_at, o.kind, o.title, o.product,
       $(_like_snippet) AS snippet,
       (h.nw + h.nt) * 1.0 AS rank,
       lower(o.title || ' ' || coalesce(o.tags, '') || ' ' || substr(coalesce(o.body, ''), 1, 2000)) AS text
FROM hits h JOIN observations o ON o.id = h.id
ORDER BY h.nw + h.nt DESC, o.created_at DESC, o.id DESC
LIMIT :n;
SQL
    } | _sql_jsonl
    return
  fi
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
$(_fts_del "o.id = :id AND NOT EXISTS (SELECT 1 FROM forgotten f WHERE f.observation_id = o.id)")
UPDATE observations SET
  title = CASE WHEN :st THEN $(_t title) ELSE title END,
  body  = CASE WHEN :sb THEN $(_t body) ELSE body END,
  tags  = CASE WHEN :sg THEN $(_t tags) ELSE tags END,
  trust = CASE WHEN :sr THEN $(_t trust) ELSE trust END
WHERE id = :id AND NOT EXISTS (SELECT 1 FROM forgotten f WHERE f.observation_id = observations.id)
RETURNING id;
$(_fts_ins "o.id = :id AND NOT EXISTS (SELECT 1 FROM forgotten f WHERE f.observation_id = o.id)")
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

# mem_forget_hard <id> [reason]: delete the observation, its history, and its full-text entry,
# clear references to it, and leave a content-free tombstone. secure_delete zeroes the freed
# pages; the FTS merge and WAL checkpoint keep old copies out of index segments and the
# write-ahead log. Without FTS5 the entry cannot be removed on its own, so when the database
# has a full-text index the whole index is dropped and made again, without the deleted row,
# the next time FTS5 is available. Prints the id, or
# nothing when the observation does not exist.
mem_forget_hard() {
  local out t wipe="" unlock="" fts_step=""
  if [ "$MEM_FTS" = 1 ]; then
    fts_step="INSERT INTO observations_fts(observations_fts) VALUES ('optimize');"
  elif [ -s "$MEM_DB" ] && [ "$(sqlite3 -init /dev/null -batch "$MEM_DB" '.timeout 5000' \
      "SELECT count(*) FROM sqlite_master WHERE type = 'table' AND name = 'observations_fts_data';" 2>/dev/null)" = 1 ]; then
    # Drop the whole index: its tables are plain tables underneath, and the virtual table entry
    # owns no pages. Emptying the tables instead leaves an index FTS5 reads as corrupt.
    for t in data idx docsize config; do
      wipe="${wipe}DROP TABLE IF EXISTS observations_fts_$t;"$'\n'
    done
    wipe="${wipe}PRAGMA writable_schema = ON;"$'\n'
    wipe="${wipe}DELETE FROM sqlite_master WHERE type = 'table' AND name = 'observations_fts';"$'\n'
    wipe="${wipe}PRAGMA writable_schema = OFF;"$'\n'
    # Some builds (Ubuntu's sqlite3) run in defensive mode, which blocks both steps.
    unlock=".dbconfig defensive off"
  fi
  out="$({
    _pi id "$1"; _pn reason "$2"
    # The pragma and .dbconfig echo their new values; .output keeps that out of the id we print.
    cat <<SQL
.output /dev/null
PRAGMA secure_delete = ON;
${unlock}
.output stdout
BEGIN IMMEDIATE;
INSERT INTO forgotten (observation_id, reason, hard)
SELECT o.id, $(_t reason), 1 FROM observations o WHERE o.id = :id
ON CONFLICT (observation_id) DO UPDATE SET
  hard = 1, forgotten_at = excluded.forgotten_at, reason = COALESCE(excluded.reason, forgotten.reason);
UPDATE seen SET observation_id = NULL WHERE observation_id = :id;
UPDATE observations SET supersedes_id = NULL WHERE supersedes_id = :id;
DELETE FROM observation_history WHERE observation_id = :id;
${wipe}$(_fts_del "o.id = :id")
DELETE FROM observations WHERE id = :id RETURNING id;
COMMIT;
SQL
  } | _sql)" || return 1
  [ -n "$out" ] || return 0
  printf '%s\n' \
    'PRAGMA secure_delete = ON;' \
    "$fts_step" \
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

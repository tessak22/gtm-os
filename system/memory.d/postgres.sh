# shellcheck shell=bash
# Postgres backend for system/memory (Supabase, Neon, or any Postgres 12+).
# Sourced; expects MEM_DIR. The connection string comes from your secret manager:
#   system/secret set memory-postgres-url
#
# Values never get built into SQL text: each is passed with `psql -v name=value`
# and read back as :'name', which psql quotes. Empty optional values become NULL.
# Same tables as schema.sql, with a tsvector column and GIN index in place of FTS5.

if ! command -v psql >/dev/null 2>&1; then
  echo "memory: MEMORY_BACKEND=postgres needs psql on PATH (install the Postgres client)" >&2
  exit 2
fi
if ! MEM_PG_URL="$("$MEM_DIR/secret" get memory-postgres-url)"; then
  exit 2
fi

_PG_SCHEMA="
SET client_min_messages = warning;
CREATE TABLE IF NOT EXISTS observations (
  id            BIGSERIAL PRIMARY KEY,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  session_id    TEXT,
  source        TEXT,
  product       TEXT,
  job           TEXT,
  kind          TEXT NOT NULL,
  title         TEXT NOT NULL,
  body          TEXT,
  tags          TEXT,
  trust         TEXT CHECK (trust IS NULL OR trust IN ('verified', 'reported', 'guess')),
  links         TEXT,
  supersedes_id BIGINT REFERENCES observations(id),
  fts           TSVECTOR GENERATED ALWAYS AS (
    to_tsvector('simple', coalesce(title, '') || ' ' || coalesce(body, '') || ' ' || coalesce(tags, ''))
  ) STORED
);
CREATE INDEX IF NOT EXISTS observations_fts_idx ON observations USING GIN (fts);
CREATE INDEX IF NOT EXISTS observations_kind_created ON observations(kind, created_at);
CREATE TABLE IF NOT EXISTS seen (
  job            TEXT NOT NULL,
  product        TEXT NOT NULL,
  item_key       TEXT NOT NULL,
  first_seen     TIMESTAMPTZ NOT NULL DEFAULT now(),
  last_seen      TIMESTAMPTZ NOT NULL DEFAULT now(),
  observation_id BIGINT REFERENCES observations(id),
  UNIQUE (job, product, item_key)
);
CREATE TABLE IF NOT EXISTS runs (
  id             BIGSERIAL PRIMARY KEY,
  job            TEXT NOT NULL,
  product        TEXT NOT NULL,
  started_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
  ended_at       TIMESTAMPTZ,
  exit_code      INTEGER,
  model          TEXT,
  job_hash       TEXT,
  decision_count INTEGER,
  log_path       TEXT
);
-- Run metrics (system/runs), added after the first release: safe on new and existing tables.
ALTER TABLE runs ADD COLUMN IF NOT EXISTS duration_ms BIGINT;
ALTER TABLE runs ADD COLUMN IF NOT EXISTS cost_usd DOUBLE PRECISION;
ALTER TABLE runs ADD COLUMN IF NOT EXISTS num_turns INTEGER;
ALTER TABLE runs ADD COLUMN IF NOT EXISTS input_tokens BIGINT;
ALTER TABLE runs ADD COLUMN IF NOT EXISTS output_tokens BIGINT;
ALTER TABLE runs ADD COLUMN IF NOT EXISTS cache_read_tokens BIGINT;
ALTER TABLE runs ADD COLUMN IF NOT EXISTS cache_write_tokens BIGINT;
ALTER TABLE runs ADD COLUMN IF NOT EXISTS tool_calls TEXT;
ALTER TABLE runs ADD COLUMN IF NOT EXISTS checks_failed INTEGER;
ALTER TABLE runs ADD COLUMN IF NOT EXISTS trace_path TEXT;
ALTER TABLE runs ADD COLUMN IF NOT EXISTS harness_version TEXT;
ALTER TABLE runs ADD COLUMN IF NOT EXISTS shared_hash TEXT;
ALTER TABLE runs ADD COLUMN IF NOT EXISTS prompt_bytes INTEGER;
CREATE TABLE IF NOT EXISTS decisions (
  id          BIGSERIAL PRIMARY KEY,
  date        TEXT NOT NULL,
  number      INTEGER NOT NULL,
  product     TEXT,
  skill       TEXT,
  question    TEXT,
  recommend   TEXT CHECK (recommend IN ('yes', 'no')),
  status      TEXT NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'done', 'skipped', 'failed')),
  approved_at TIMESTAMPTZ,
  result      TEXT,
  line_hash   TEXT,
  UNIQUE (date, number)
);
-- Older versions written by update, and tombstones written by forget (see schema.sql).
CREATE TABLE IF NOT EXISTS observation_history (
  id             BIGSERIAL PRIMARY KEY,
  observation_id BIGINT NOT NULL REFERENCES observations(id),
  title          TEXT NOT NULL,
  body           TEXT,
  tags           TEXT,
  trust          TEXT,
  replaced_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  reason         TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS observation_history_obs ON observation_history(observation_id, id);
CREATE TABLE IF NOT EXISTS forgotten (
  observation_id BIGINT PRIMARY KEY,
  forgotten_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
  reason         TEXT,
  hard           BOOLEAN NOT NULL DEFAULT false
);
"

# SQL condition: observation <alias> is current (no newer version supersedes it, not forgotten).
_current() {
  printf '(NOT EXISTS (SELECT 1 FROM observations s WHERE s.supersedes_id = %s.id) AND NOT EXISTS (SELECT 1 FROM forgotten f WHERE f.observation_id = %s.id))' "$1" "$1"
}

# ISO 8601 UTC, matching the SQLite backend.
_iso() { printf "to_char(%s AT TIME ZONE 'UTC', 'YYYY-MM-DD\"T\"HH24:MI:SS.MS\"Z\"')" "$1"; }

# _pg [-v name=value ...] < script
_pg() {
  { printf '%s\n' "$_PG_SCHEMA"; cat; } |
    psql "$MEM_PG_URL" -X -q -t -A -v ON_ERROR_STOP=1 "$@" -f -
}

# Columns for observation rows, without the tsvector.
_OBS_COLS="id, $(_iso created_at) AS created_at, session_id, source, product, job, kind, title, body, tags, trust, links, supersedes_id"

mem_add() {
  _pg -v kind="$1" -v title="$2" -v body="$3" -v source="$4" -v product="$5" -v job="$6" \
      -v session="$7" -v tags="$8" -v trust="$9" -v links="${10}" -v sup="${11}" <<'SQL'
INSERT INTO observations (kind, title, body, source, product, job, session_id, tags, trust, links, supersedes_id)
VALUES (:'kind', :'title', NULLIF(:'body', ''), NULLIF(:'source', ''), NULLIF(:'product', ''),
        NULLIF(:'job', ''), NULLIF(:'session', ''), NULLIF(:'tags', ''), NULLIF(:'trust', ''),
        NULLIF(:'links', ''), NULLIF(:'sup', '')::BIGINT)
RETURNING id;
SQL
}

mem_search() {
  # websearch_to_tsquery never raises a syntax error; the caller already quotes each word.
  _pg -v q="${1// OR / or }" -v n="$2" -v all="${3:-0}" <<SQL
WITH query AS (SELECT websearch_to_tsquery('simple', :'q') AS tsq)
SELECT row_to_json(t) FROM (
  SELECT o.id, $(_iso o.created_at) AS created_at, o.kind, o.title,
         ts_headline('simple', coalesce(nullif(o.body, ''), o.title), query.tsq,
                     'StartSel="",StopSel="",MaxWords=16,MinWords=5') AS snippet
  FROM observations o, query
  WHERE o.fts @@ query.tsq
    AND (:'all' = '1' OR $(_current o))
  ORDER BY ts_rank(o.fts, query.tsq) DESC, o.created_at DESC, o.id DESC
  LIMIT (:'n')::INT
) t;
SQL
}

mem_seen() {
  local hit
  hit="$(_pg -v j="$1" -v p="$2" -v k="$3" <<'SQL'
SELECT 1 FROM seen WHERE job = :'j' AND product = :'p' AND item_key = :'k' LIMIT 1;
SQL
)" || return 2
  [ "$hit" = 1 ]
}

mem_mark_seen() {
  _pg -v j="$1" -v p="$2" -v k="$3" -v o="$4" <<'SQL'
INSERT INTO seen (job, product, item_key, observation_id)
VALUES (:'j', :'p', :'k', NULLIF(:'o', '')::BIGINT)
ON CONFLICT (job, product, item_key) DO UPDATE SET
  last_seen = now(),
  observation_id = COALESCE(excluded.observation_id, seen.observation_id);
SQL
}

mem_recent() {
  _pg -v k="$1" -v n="$2" -v all="${3:-0}" <<SQL
SELECT row_to_json(t) FROM (
  SELECT $_OBS_COLS FROM observations o
  WHERE (NULLIF(:'k', '') IS NULL OR kind = :'k') AND (:'all' = '1' OR $(_current o))
  ORDER BY created_at DESC, id DESC
  LIMIT (:'n')::INT
) t;
SQL
}

mem_run_start() {
  _pg -v j="$1" -v p="$2" -v m="$3" -v h="$4" <<'SQL'
INSERT INTO runs (job, product, model, job_hash)
VALUES (:'j', :'p', NULLIF(:'m', ''), NULLIF(:'h', '')) RETURNING id;
SQL
}

mem_run_end() {
  _pg -v id="$1" -v e="$2" -v c="$3" -v l="$4" -v mx="${5:-}" <<'SQL'
UPDATE runs SET ended_at = now(), exit_code = (:'e')::INT, decision_count = (:'c')::INT,
  log_path = NULLIF(:'l', ''),
  duration_ms        = (x.m->>'duration_ms')::BIGINT,
  cost_usd           = (x.m->>'cost_usd')::DOUBLE PRECISION,
  num_turns          = (x.m->>'num_turns')::INT,
  input_tokens       = (x.m->>'input_tokens')::BIGINT,
  output_tokens      = (x.m->>'output_tokens')::BIGINT,
  cache_read_tokens  = (x.m->>'cache_read_tokens')::BIGINT,
  cache_write_tokens = (x.m->>'cache_write_tokens')::BIGINT,
  tool_calls         = CASE WHEN jsonb_typeof(x.m->'tool_calls') = 'object' THEN (x.m->'tool_calls')::TEXT END,
  checks_failed      = (x.m->>'checks_failed')::INT,
  trace_path         = x.m->>'trace',
  harness_version    = x.m->>'harness_version',
  shared_hash        = x.m->>'shared_hash',
  prompt_bytes       = (x.m->>'prompt_bytes')::INT
FROM (SELECT (NULLIF(:'mx', ''))::JSONB AS m) x
WHERE runs.id = (:'id')::BIGINT;
SQL
}

mem_decision_upsert() {
  _pg -v d="$1" -v n="$2" -v p="$3" -v s="$4" -v q="$5" -v r="$6" -v st="$7" -v h="$8" -v res="$9" <<'SQL'
INSERT INTO decisions (date, number, product, skill, question, recommend, status, line_hash, result, approved_at)
VALUES (:'d', (:'n')::INT, NULLIF(:'p', ''), NULLIF(:'s', ''), NULLIF(:'q', ''), :'r', :'st',
        NULLIF(:'h', ''), NULLIF(:'res', ''), CASE WHEN :'st' = 'open' THEN NULL ELSE now() END)
ON CONFLICT (date, number) DO UPDATE SET
  product = excluded.product, skill = excluded.skill, question = excluded.question,
  recommend = excluded.recommend, status = excluded.status, line_hash = excluded.line_hash,
  result = COALESCE(excluded.result, decisions.result),
  approved_at = CASE
    WHEN excluded.status = 'open' THEN NULL
    ELSE COALESCE(decisions.approved_at, excluded.approved_at)
  END;
SQL
}

mem_export() {
  _pg <<SQL
SELECT row_to_json(t) FROM (SELECT 'observations' AS "table", $_OBS_COLS FROM observations ORDER BY id) t;
SELECT row_to_json(t) FROM (SELECT 'seen' AS "table", job, product, item_key,
  $(_iso first_seen) AS first_seen, $(_iso last_seen) AS last_seen, observation_id FROM seen) t;
SELECT row_to_json(t) FROM (SELECT 'runs' AS "table", id, job, product, $(_iso started_at) AS started_at,
  $(_iso ended_at) AS ended_at, exit_code, model, job_hash, decision_count, log_path, duration_ms, cost_usd,
  num_turns, input_tokens, output_tokens, cache_read_tokens, cache_write_tokens, tool_calls, checks_failed,
  trace_path, harness_version, shared_hash, prompt_bytes FROM runs ORDER BY id) t;
SELECT row_to_json(t) FROM (SELECT 'decisions' AS "table", id, date, number, product, skill, question,
  recommend, status, $(_iso approved_at) AS approved_at, result, line_hash FROM decisions ORDER BY id) t;
SELECT row_to_json(t) FROM (SELECT 'observation_history' AS "table", id, observation_id, title, body, tags, trust,
  $(_iso replaced_at) AS replaced_at, reason FROM observation_history ORDER BY id) t;
SELECT row_to_json(t) FROM (SELECT 'forgotten' AS "table", observation_id, $(_iso forgotten_at) AS forgotten_at,
  reason, hard FROM forgotten ORDER BY observation_id) t;
SQL
}

# Search for recall's re-ranking; see sqlite.sh. rank is ts_rank (higher is better).
mem_search_scored() {
  _pg -v q="${1// OR / or }" -v n="$2" <<SQL
WITH query AS (SELECT websearch_to_tsquery('simple', :'q') AS tsq)
SELECT row_to_json(t) FROM (
  SELECT o.id, $(_iso o.created_at) AS created_at, o.kind, o.title, o.product,
         ts_headline('simple', coalesce(nullif(o.body, ''), o.title), query.tsq,
                     'StartSel="",StopSel="",MaxWords=16,MinWords=5') AS snippet,
         ts_rank(o.fts, query.tsq) AS rank,
         lower(o.title || ' ' || coalesce(o.tags, '') || ' ' || left(coalesce(o.body, ''), 2000)) AS text
  FROM observations o, query
  WHERE o.fts @@ query.tsq AND $(_current o)
  ORDER BY ts_rank(o.fts, query.tsq) DESC, o.created_at DESC, o.id DESC
  LIMIT (:'n')::INT
) t;
SQL
}

# mem_update <id> <reason> <set_title 0|1> <title> <set_body> <body> <set_tags> <tags> <set_trust> <trust>
mem_update() {
  _pg -v id="$1" -v reason="$2" -v st="$3" -v title="$4" -v sb="$5" -v body="$6" \
      -v sg="$7" -v tags="$8" -v sr="$9" -v trust="${10}" <<'SQL'
BEGIN;
INSERT INTO observation_history (observation_id, title, body, tags, trust, reason)
SELECT o.id, o.title, o.body, o.tags, o.trust, :'reason' FROM observations o
WHERE o.id = (:'id')::BIGINT AND NOT EXISTS (SELECT 1 FROM forgotten f WHERE f.observation_id = o.id)
FOR UPDATE OF o;
UPDATE observations SET
  title = CASE WHEN :'st' = '1' THEN :'title' ELSE title END,
  body  = CASE WHEN :'sb' = '1' THEN NULLIF(:'body', '') ELSE body END,
  tags  = CASE WHEN :'sg' = '1' THEN NULLIF(:'tags', '') ELSE tags END,
  trust = CASE WHEN :'sr' = '1' THEN NULLIF(:'trust', '') ELSE trust END
WHERE id = (:'id')::BIGINT AND NOT EXISTS (SELECT 1 FROM forgotten f WHERE f.observation_id = observations.id)
RETURNING id;
COMMIT;
SQL
}

mem_forget() {
  _pg -v id="$1" -v reason="$2" <<'SQL'
INSERT INTO forgotten (observation_id, reason, hard)
SELECT o.id, :'reason', false FROM observations o
WHERE o.id = (:'id')::BIGINT AND NOT EXISTS (SELECT 1 FROM forgotten f WHERE f.observation_id = o.id)
RETURNING observation_id;
SQL
}

# Hard forget: delete the row (the generated tsvector goes with it), its history, and references,
# then VACUUM so the dead row versions are cleaned up rather than left until autovacuum.
mem_forget_hard() {
  local out
  out="$(_pg -v id="$1" -v reason="$2" <<'SQL'
BEGIN;
INSERT INTO forgotten (observation_id, reason, hard)
SELECT o.id, NULLIF(:'reason', ''), true FROM observations o WHERE o.id = (:'id')::BIGINT
ON CONFLICT (observation_id) DO UPDATE SET
  hard = true, forgotten_at = now(), reason = COALESCE(excluded.reason, forgotten.reason);
UPDATE seen SET observation_id = NULL WHERE observation_id = (:'id')::BIGINT;
UPDATE observations SET supersedes_id = NULL WHERE supersedes_id = (:'id')::BIGINT;
DELETE FROM observation_history WHERE observation_id = (:'id')::BIGINT;
DELETE FROM observations WHERE id = (:'id')::BIGINT RETURNING id;
COMMIT;
SQL
)" || return 1
  [ -n "$out" ] || return 0
  printf 'VACUUM observations;\nVACUUM observation_history;\n' | _pg >/dev/null 2>&1 || true
  printf '%s\n' "$out"
}

mem_history() {
  _pg -v id="$1" <<SQL
SELECT row_to_json(t) FROM (
  SELECT 'current' AS v, o.id, $(_iso o.created_at) AS created_at, o.title, o.body, o.tags, o.trust,
         o.supersedes_id, (SELECT min(s.id) FROM observations s WHERE s.supersedes_id = o.id) AS superseded_by
  FROM observations o WHERE o.id = (:'id')::BIGINT
) t;
SELECT row_to_json(t) FROM (
  SELECT 'old' AS v, h.observation_id AS id, $(_iso h.replaced_at) AS replaced_at, h.title, h.body, h.tags,
         h.trust, h.reason
  FROM observation_history h WHERE h.observation_id = (:'id')::BIGINT ORDER BY h.id DESC
) t;
SELECT row_to_json(t) FROM (
  SELECT 'forgotten' AS v, f.observation_id AS id, $(_iso f.forgotten_at) AS forgotten_at, f.reason, f.hard
  FROM forgotten f WHERE f.observation_id = (:'id')::BIGINT
) t;
SQL
}

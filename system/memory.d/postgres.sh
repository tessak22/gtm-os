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
"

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
  _pg -v q="${1// OR / or }" -v n="$2" <<SQL
WITH query AS (SELECT websearch_to_tsquery('simple', :'q') AS tsq)
SELECT row_to_json(t) FROM (
  SELECT o.id, $(_iso o.created_at) AS created_at, o.kind, o.title,
         ts_headline('simple', coalesce(nullif(o.body, ''), o.title), query.tsq,
                     'StartSel="",StopSel="",MaxWords=16,MinWords=5') AS snippet
  FROM observations o, query
  WHERE o.fts @@ query.tsq
    AND NOT EXISTS (SELECT 1 FROM observations s WHERE s.supersedes_id = o.id)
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
  _pg -v k="$1" -v n="$2" <<SQL
SELECT row_to_json(t) FROM (
  SELECT $_OBS_COLS FROM observations
  WHERE NULLIF(:'k', '') IS NULL OR kind = :'k'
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
  _pg -v id="$1" -v e="$2" -v c="$3" -v l="$4" <<'SQL'
UPDATE runs SET ended_at = now(), exit_code = (:'e')::INT, decision_count = (:'c')::INT,
  log_path = NULLIF(:'l', '')
WHERE id = (:'id')::BIGINT;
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
  $(_iso ended_at) AS ended_at, exit_code, model, job_hash, decision_count, log_path FROM runs ORDER BY id) t;
SELECT row_to_json(t) FROM (SELECT 'decisions' AS "table", id, date, number, product, skill, question,
  recommend, status, $(_iso approved_at) AS approved_at, result, line_hash FROM decisions ORDER BY id) t;
SQL
}

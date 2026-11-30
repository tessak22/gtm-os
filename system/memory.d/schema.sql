-- GTM OS memory schema (SQLite). The Postgres backend creates the same tables,
-- with a tsvector column and GIN index in place of the FTS5 table (see postgres.sh).
-- Works on any sqlite3; the FTS5 table is in schema-fts.sql.
-- Every statement is safe to run again; sqlite.sh runs this before each command
-- and sets WAL mode once when it creates the file.

BEGIN;

-- Events: runs, reports, decisions, changes, session summaries, notes.
CREATE TABLE IF NOT EXISTS observations (
  id            INTEGER PRIMARY KEY AUTOINCREMENT,
  created_at    TEXT    NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
  session_id    TEXT,
  source        TEXT,             -- job, hook, person, import
  product       TEXT,
  job           TEXT,
  kind          TEXT    NOT NULL, -- run, report, decision, change, session-summary, note
  title         TEXT    NOT NULL,
  body          TEXT,
  tags          TEXT,             -- comma separated
  trust         TEXT CHECK (trust IS NULL OR trust IN ('verified', 'reported', 'guess')),
  links         TEXT,
  supersedes_id INTEGER REFERENCES observations(id)
);
CREATE INDEX IF NOT EXISTS observations_kind_created ON observations(kind, created_at);

-- Full-text search lives in schema-fts.sql, applied only when sqlite3 has FTS5, and the
-- adapter (sqlite.sh) keeps the index in step from its write functions. Older databases had
-- triggers that wrote to the index on every change; a sqlite3 without FTS5 cannot run them, so
-- they are dropped here. The index they kept stays and is maintained by the adapter instead.
DROP TRIGGER IF EXISTS observations_ai;
DROP TRIGGER IF EXISTS observations_ad;
DROP TRIGGER IF EXISTS observations_au;

-- Internal flags. fts_stale: a sqlite3 without FTS5 changed observations, so the full-text
-- index (if any) is behind and gets rebuilt the next time FTS5 is available.
CREATE TABLE IF NOT EXISTS memory_meta (
  key   TEXT PRIMARY KEY,
  value TEXT
);

-- Items a job already reported (normalized URL or ID).
CREATE TABLE IF NOT EXISTS seen (
  job            TEXT NOT NULL,
  product        TEXT NOT NULL,
  item_key       TEXT NOT NULL,
  first_seen     TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
  last_seen      TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
  observation_id INTEGER REFERENCES observations(id),
  UNIQUE (job, product, item_key)
);

-- One row per job run.
CREATE TABLE IF NOT EXISTS runs (
  id             INTEGER PRIMARY KEY AUTOINCREMENT,
  job            TEXT NOT NULL,
  product        TEXT NOT NULL,
  started_at     TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
  ended_at       TEXT,
  exit_code      INTEGER,
  model          TEXT,
  job_hash       TEXT,
  decision_count INTEGER,
  log_path       TEXT,
  -- Run metrics (system/runs). Null when unknown: no session, or output that was not a stream.
  -- Older databases get these columns from the migration in sqlite.sh.
  duration_ms        INTEGER,
  cost_usd           REAL,
  num_turns          INTEGER,
  input_tokens       INTEGER,
  output_tokens      INTEGER,
  cache_read_tokens  INTEGER,
  cache_write_tokens INTEGER,
  tool_calls         TEXT,    -- JSON object: calls per tool name
  checks_failed      INTEGER,
  trace_path         TEXT,
  harness_version    TEXT,
  shared_hash        TEXT,
  prompt_bytes       INTEGER
);

-- Morning queue decisions, one row per (date, number).
CREATE TABLE IF NOT EXISTS decisions (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  date        TEXT    NOT NULL,
  number      INTEGER NOT NULL,
  product     TEXT,
  skill       TEXT,
  question    TEXT,
  recommend   TEXT CHECK (recommend IN ('yes', 'no')),
  status      TEXT NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'done', 'skipped', 'failed')),
  approved_at TEXT,
  result      TEXT,
  line_hash   TEXT,
  UNIQUE (date, number)
);

-- Older versions of an observation, written by `system/memory update`. The observation keeps
-- its id and holds the current version; each row here is a version it replaced, with the
-- time it stopped being current and the reason it changed. Not searched.
CREATE TABLE IF NOT EXISTS observation_history (
  id             INTEGER PRIMARY KEY AUTOINCREMENT,
  observation_id INTEGER NOT NULL REFERENCES observations(id),
  title          TEXT    NOT NULL,
  body           TEXT,
  tags           TEXT,
  trust          TEXT,
  replaced_at    TEXT    NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
  reason         TEXT    NOT NULL
);
CREATE INDEX IF NOT EXISTS observation_history_obs ON observation_history(observation_id, id);

-- Tombstones from `system/memory forget`. A forgotten observation stays in observations but is
-- left out of search, recent, and recall. hard = 1: the observation, its history, and its
-- full-text entry were deleted; only this row (no content) remains. No foreign key, so the
-- tombstone outlives a hard delete.
CREATE TABLE IF NOT EXISTS forgotten (
  observation_id INTEGER PRIMARY KEY,
  forgotten_at   TEXT    NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
  reason         TEXT,
  hard           INTEGER NOT NULL DEFAULT 0
);

PRAGMA user_version = 3;

COMMIT;

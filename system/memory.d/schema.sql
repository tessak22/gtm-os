-- GTM OS memory schema (SQLite). The Postgres backend creates the same tables,
-- with a tsvector column and GIN index in place of the FTS5 table (see postgres.sh).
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

-- Full-text search over title, body, tags, kept in sync by triggers.
CREATE VIRTUAL TABLE IF NOT EXISTS observations_fts USING fts5(
  title, body, tags, content = 'observations', content_rowid = 'id'
);
CREATE TRIGGER IF NOT EXISTS observations_ai AFTER INSERT ON observations BEGIN
  INSERT INTO observations_fts(rowid, title, body, tags) VALUES (new.id, new.title, new.body, new.tags);
END;
CREATE TRIGGER IF NOT EXISTS observations_ad AFTER DELETE ON observations BEGIN
  INSERT INTO observations_fts(observations_fts, rowid, title, body, tags)
    VALUES ('delete', old.id, old.title, old.body, old.tags);
END;
CREATE TRIGGER IF NOT EXISTS observations_au AFTER UPDATE ON observations BEGIN
  INSERT INTO observations_fts(observations_fts, rowid, title, body, tags)
    VALUES ('delete', old.id, old.title, old.body, old.tags);
  INSERT INTO observations_fts(rowid, title, body, tags) VALUES (new.id, new.title, new.body, new.tags);
END;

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
  log_path       TEXT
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

PRAGMA user_version = 1;

COMMIT;

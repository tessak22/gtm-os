-- GTM OS memory full-text index (SQLite FTS5). sqlite.sh appends this to schema.sql only when
-- sqlite3 has FTS5 and the index needs work: it does not exist yet (a new database, or one
-- made by a sqlite3 without FTS5), or memory_meta says a sqlite3 without FTS5 changed
-- observations since. Either way the index is rebuilt from observations, so rows written
-- without FTS5 become searchable. Normal writes keep it in step from sqlite.sh; no triggers,
-- so a sqlite3 without FTS5 can still write to a database that has this table.

BEGIN IMMEDIATE;

CREATE VIRTUAL TABLE IF NOT EXISTS observations_fts USING fts5(
  title, body, tags, content = 'observations', content_rowid = 'id'
);
INSERT INTO observations_fts(observations_fts) VALUES ('rebuild');
DELETE FROM memory_meta WHERE key = 'fts_stale';

COMMIT;

# shellcheck shell=bash
# Shared test helpers. In a .bats file: load helpers

REPO_SRC="$(cd "$(dirname "${BATS_TEST_FILENAME}")/.." && pwd)"

# Copy the repo into a temp dir and point GTM OS at it.
setup_repo() {
  export GTM_ROOT="$BATS_TEST_TMPDIR/repo"
  mkdir -p "$GTM_ROOT"
  (cd "$REPO_SRC" && tar --exclude=./.git --exclude=./state --exclude=./outputs -cf - .) | (cd "$GTM_ROOT" && tar -xf -)
  export GTM_STATE_ROOT="$GTM_ROOT/state"
  mkdir -p "$GTM_STATE_ROOT"
  export GTM_CONF="$GTM_ROOT/os.conf"
  export HOME="$BATS_TEST_TMPDIR/home"
  mkdir -p "$HOME"
  # Tests never touch the network: no link checks unless a test turns them on.
  sed -i.bak 's/^CHECK_LINKS=.*/CHECK_LINKS="off"/' "$GTM_CONF" && rm -f "$GTM_CONF.bak"
}

# Overwrite or add one KEY="value" line in the test os.conf.
set_conf() {
  local key="$1" val="$2"
  grep -v "^$key=" "$GTM_CONF" > "$GTM_CONF.tmp" || true
  printf '%s="%s"\n' "$key" "$val" >> "$GTM_CONF.tmp"
  mv "$GTM_CONF.tmp" "$GTM_CONF"
}

# Put a fake binary on PATH. Usage: fake_bin claude 'echo hi'
fake_bin() {
  mkdir -p "$BATS_TEST_TMPDIR/bin"
  printf '#!/usr/bin/env bash\n%s\n' "$2" > "$BATS_TEST_TMPDIR/bin/$1"
  chmod +x "$BATS_TEST_TMPDIR/bin/$1"
  export PATH="$BATS_TEST_TMPDIR/bin:$PATH"
}

# Memory tests run in two modes: with full-text search, and with the fallback that a sqlite3
# without FTS5 gets. Run the suite a second time with GTM_SQLITE_NO_FTS=1 exported to cover the
# fallback; the macOS CI runner's sqlite3 has no FTS5, so CI covers it there on its own.
# sqlite_has_fts5: the sqlite3 on PATH has FTS5. mem_fts: memory runs with full-text search.
sqlite_has_fts5() { sqlite3 -init /dev/null -batch :memory: 'CREATE VIRTUAL TABLE temp.x USING fts5(y);' >/dev/null 2>&1; }
mem_fts() { [ "${GTM_SQLITE_NO_FTS:-0}" != 1 ] && sqlite_has_fts5; }

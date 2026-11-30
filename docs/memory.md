# Memory

GTM OS saves what gets worked on, automatically. Jobs know what they already reported, Claude knows what you decided last week, and your preferences carry from one session to the next. This page explains what is saved, where, and how to upgrade it.

## Four kinds of memory

Each kind has one home.

| Kind | Example | Home |
|---|---|---|
| Preferences | "Never use em dashes"; "lead with the action list" | `memory/*.md`, one fact per file, indexed in `memory/MEMORY.md` |
| Events | A job ran; a report was saved; item 3 was approved; a session worked on the launch post | Memory database, `observations` table |
| Seen items | This Reddit thread was already reported | Memory database, `seen` table |
| Business knowledge | Positioning, competitors, research | `knowledge/` or hosted Quiver |

**Preferences** are plain markdown, so any harness can read them. When you correct Claude or say how you want something done, it writes or updates a note per the memory rule in `AGENTS.md`: check `memory/MEMORY.md` for an existing note first, update it instead of adding a duplicate, one fact per file. You can open, edit, or delete these files yourself. See [One current value per preference](#one-current-value-per-preference).

**Events and seen items** live in a small database, `state/memory.db`, written by scripts and hooks. You never edit it by hand.

**Business knowledge** is the knowledge base. See [how-it-works.md](how-it-works.md#the-knowledge-base).

## What is captured automatically

No extra software needed.

**From jobs and the queue:**

- The job runner records every run (start, end, exit code, model, a fingerprint of the job folder, decision count) and writes one observation per saved report, decision, and failed check.
- `system/decisions` records every approval, skip, and result.
- Jobs mark each item they report as seen, so it does not show up again.

**From Claude Code hooks** (in `.claude/settings.json`):

| Hook | When | What it saves |
|---|---|---|
| Change capture | After Claude writes or edits a file under `outputs/`, `knowledge/`, `profile/`, `jobs/`, `skills/`, or `memory/`, or saves through the store or Quiver | One short `change` observation: what changed, where, which session. Never blocks you. |
| Session summary | When a session stops or ends | A `session-summary` observation: what was worked on, what was decided, what is left. Written in the background by a quick headless session on the cheaper model, once per session. |
| Recall | Each time you send a message | Searches memory for what the conversation is about and adds up to five matches (title, date, one line) as context, kept short. See [How recall picks what to show](#how-recall-picks-what-to-show). |
| Session start brief | When a session starts | The state-of-work brief, including the last session summary. |

## How recall picks what to show

Your latest message often doesn't name its subject. "Prepare the proposal for the meeting" says nothing about which proposal. So recall reads a little of the conversation, not just the one message:

1. **What it searches for.** The words in your latest message, plus your two messages before it in the same session. Short filler words are left out. If one of your products (from `PRODUCTS` in `os.conf`) is named in those messages, that product is added too. If two products are named in the same message, neither is.
2. **What counts most.** Words from your latest message count most, then the message before, then the one before that.
3. **How matches are ordered.** Each match gets a score from how well its text matches, how many of the important words it contains, and how recent it is. A match about the product you are discussing gets a boost. The top five are shown.

Recall still stays short (five matches, under 1,500 characters), skips slash commands, and stays silent when claude-mem is installed. If it can't read the conversation for any reason, it searches your latest message alone. Anything you have forgotten (see below) never shows up.

## Correcting and forgetting saved events

Saved events are not set in stone. When one is wrong or out of date, change it. Ask Claude in plain words ("that note about the pricing call is wrong, the price was 40, not 30"), or run the commands yourself. Each observation has a number (its id), shown by `search` and `recent`.

**Change one:**

```
system/memory update 12 --body "Price agreed at 40 per seat" --reason "corrected after the follow-up call"
```

You can change the title, the body, the tags, or the trust level, in any mix. A reason is required. The observation keeps its number, and searches find the new wording. The old version isn't thrown away: it moves to the observation's history.

**See how one changed:**

```
system/memory history 12
```

```
#12 now: "Pricing call" (since 2026-11-29, trust verified)
  body: Price agreed at 40 per seat
- was body "Price agreed at 30 per seat" until 2026-11-29, reason: corrected after the follow-up call
```

Each "was" line shows what the observation said before, the date that stopped being true, and why it changed. Newest first.

**Forget one:**

```
system/memory forget 12 --reason "about the wrong customer"
```

Forgotten observations stop showing up in search, in `recent`, and in recall. A tombstone with the date and your reason stays behind, and `history` still shows it. Use this for things that are wrong or no longer useful.

**Delete one for good:**

```
system/memory forget --hard 12
```

Use this only for something that should never have been saved, such as a password or an API key. It deletes the observation, every older version of it, and its search entry, and wipes the freed space in the database file. Only a note that observation 12 was deleted, the date, and the reason (if you gave one) remain. This cannot be undone.

By default, `search` and `recent` show only current versions: no forgotten observations and no older session summaries. Add `--all` to see those too.

## One current value per preference

Preferences in `memory/` follow one rule: each preference has one current value.

- Before saving a preference, Claude looks for a note on the same subject and updates it instead of adding a second one.
- The newer statement replaces the older one. The note keeps a line at the end saying what changed: `- Changed 2026-11-29: was "lead with a summary"`.
- When a fact is unclear, for example two people with the same name, Claude saves it marked `trust: tentative` and asks you once to confirm.

To check the notes mechanically, run:

```
system/memory prefs-check
```

It lists notes missing from `memory/MEMORY.md` (NOT IN INDEX), index lines pointing at notes that are gone (INDEX POINTS AT MISSING), notes waiting on your confirmation (TENTATIVE), and pairs of notes that look like the same preference written twice (LIKELY DUPLICATE). It changes nothing. The weekly knowledge health check uses it and proposes the fixes for you to approve.

## The schema

`system/memory.d/schema.sql` creates these tables. The same tables work on SQLite and Postgres.

- `observations`: id, created_at, session_id, source (job, hook, person, import), product, job, kind (run, report, decision, change, session-summary, note), title, body, tags, trust (verified, reported, guess), links, supersedes_id. Full-text search over title, body, and tags (FTS5 on SQLite, `tsvector` on Postgres).
- `seen`: job, product, item_key (a normalized URL or ID), first_seen, last_seen, observation_id. One row per job, product, and item.
- `runs`: id, job, product, started_at, ended_at, exit_code, model, job_hash, decision_count, log_path.
- `decisions`: id, date, number, product, skill, question, recommend, status (open, done, skipped, failed), approved_at, result, line_hash.
- `observation_history`: older versions of an observation, one row per change: observation_id, title, body, tags, trust, replaced_at, reason. Never searched.
- `forgotten`: tombstones: observation_id, forgotten_at, reason, hard (1 when the observation was deleted for good).

An existing database gets the two newer tables automatically the next time any memory command runs. Nothing already saved is changed.

Some copies of sqlite3 come without full-text search (FTS5). Memory still works on them: search switches to simple word matching, which finds observations that contain your words in the title, tags, or body, and puts title matches and newer observations first. Results are less well ordered than full-text search, so `system/doctor` shows a warning with how to install a sqlite3 that has it. Once you do, the next memory command builds the full-text index from everything already saved, including what was saved while it was missing. Nothing is lost either way.

URLs are normalized before they are stored in `seen`: the scheme and host are lowercased, `utm_*` parameters and a trailing slash are dropped. The same thread shared two ways counts once.

## Commands

Ask Claude in plain words ("what did we decide about the pricing page?") and it runs these for you. Or run them yourself:

| Command | What it does |
|---|---|
| `system/memory search <words> [--limit N] [--all]` | Full-text search, best matches first |
| `system/memory recent [--kind K] [--limit N] [--all]` | Newest observations, optionally one kind (for example `session-summary`) |
| `system/memory add --kind note --title "..." --body "..."` | Save a note by hand |
| `system/memory update <id> [--title T] [--body B] [--trust T] [--tags a,b] --reason "..."` | Correct an observation; the old version goes to its history |
| `system/memory history <id>` | How an observation changed, newest first |
| `system/memory forget <id> --reason "..."` | Hide an observation from search, recent, and recall |
| `system/memory forget --hard <id>` | Delete an observation for good (for secrets) |
| `system/memory prefs-check` | Check `memory/*.md` for missing index lines, tentative notes, and duplicates |
| `system/memory seen <job> <product> <url>` | Exit 0 if that job already reported it |
| `system/memory mark-seen <job> <product> <url>` | Mark an item as reported |
| `system/memory export` | Every table as JSONL, for a backup or a move |

## Switch to Postgres

SQLite is the default and needs nothing. Use Postgres if you want memory in a hosted database you can reach from more than one computer, for example a free Supabase or Neon project.

1. Install the Postgres client: `brew install libpq && brew link --force libpq` (this gives you `psql`).
2. Create a database in Supabase or Neon and copy its connection string (it starts with `postgresql://`).
3. Save it as a secret. In the Terminal app, from your `gtm-os` folder:
   ```
   system/secret set memory-postgres-url
   ```
4. In `os.conf`: `MEMORY_BACKEND="postgres"`.
5. Run `system/doctor`. It checks the connection. The tables are created on first use.

Postgres starts empty. Run `system/memory export > memory-backup.jsonl` before you switch to keep a copy of your SQLite history.

`MEMORY_BACKEND="none"` turns the database off. Jobs still run; they just cannot dedupe against past runs.

## Upgrade: claude-mem

[claude-mem](https://github.com/thedotmack/claude-mem) by Alex Newman (Apache 2.0) is the recommended upgrade. It captures in finer detail than the built-in hooks, compresses what it captures, and adds semantic search, so recall finds related work even when the words differ. It also works across your other projects, not only this folder.

Install it with either command from its README:

```
npx claude-mem install
```

or, inside Claude Code:

```
/plugin marketplace add thedotmack/claude-mem
/plugin install claude-mem
```

Check its README for current steps and options. Its memory lives in `~/.claude-mem` on your computer.

**How GTM OS defers to it:** when `~/.claude-mem` exists, the recall hook stays silent, so you do not get the same context twice. claude-mem does its own injection. To keep both, set the environment variable `CLAUDE_MEM_DEFER=0`. Everything else keeps running: run records, decisions, seen items, change capture, and session summaries still go to the GTM OS database, because jobs and `/morning` rely on them. Use claude-mem's own search for what it captured.

## Hosted memory services

Hosted memory services such as [Mem0](https://mem0.ai/) and [Zep](https://www.getzep.com/) offer MCP servers. Connect one in Claude Code with `claude mcp add`, following its docs, and Claude can save to it and search it in your sessions. GTM OS does not ship an adapter for them: jobs and the queue keep using `system/memory`.

## Privacy

- Memory is local by default. `state/` is gitignored, so the database never lands in git.
- The capture hooks redact anything that looks like a key or token (API key shapes, `Bearer` headers) before saving, and never store output from `system/secret`.
- Preferences in `memory/` are committed with the repo if you commit them. Keep them about how you work, not about other people.
- With Postgres or a hosted memory service, what you save goes to that provider. Pick one you trust.

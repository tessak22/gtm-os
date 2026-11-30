# Structure log: why the base is shaped this way

Newest first. Add an entry before changing the folder layout, the front matter, the index format, or the rules in `SKILL.md`, so the next person (or agent) knows what was tried and why.

Format:

```
## YYYY-MM-DD: <change>
- Why: <the problem it solves>
- Instead of: <what was considered and rejected>
- Revisit when: <the signal that would make this wrong>
```

## 2026-11-29: One line per note in the index, in asker's words
- Why: text search finds only the words a note uses. A question in other words ("allergy" for "reaction to") misses the note. An index line written the way people ask finds it by meaning, and the agent reads the whole index in one step.
- Instead of: search alone (misses other words, and answers from matched lines without opening the note); a vector database (one more service to run for a few hundred notes).
- Revisit when: the index passes about 300 lines, or its token cost per session outweighs what it saves.

## 2026-11-29: Inbox first, filed weekly with approval
- Why: pasted material mixes facts and noise. A weekly pass with the person's yes keeps notes trustworthy.
- Instead of: filing on arrival (fast, but notes fill with unchecked claims).
- Revisit when: the inbox regularly holds more than a week of items, or the person files everything right away anyway.

## 2026-11-29: Front matter with source, date, trust, review_by
- Why: the agent needs provenance and freshness to decide how far to rely on a fact.
- Instead of: a free-form "source" line (unreliable to check by script).
- Revisit when: a field is never used by a check or a decision.

## 2026-11-29: Quiver is the main base when it is on
- Why: Quiver already holds context, competitors, research, and artifacts with search, history, and review. Mirroring it locally would create two homes for the same fact.
- Instead of: syncing Quiver into `knowledge/`.
- Revisit when: agents need Quiver facts offline.

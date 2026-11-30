---
source: setup
date: 2026-11-29
trust: verified
review_by: 2027-05-29
---

# Knowledge index

What lives where. This file points to facts; it does not copy them. Agents read it to know where to look and what to ask before touching an outside system.

## In this folder

- `inbox/`: raw input lands here first (notes, transcripts, links, threads). The weekly `kb-health` check proposes where each item belongs.
- `decisions/`: one file per decision worth remembering: what was decided, when, why, and who decided.
- `friction.md`: what went wrong or cost time, so jobs and docs can get better.
- `competitors/`: snapshots and changes saved by the `competitor-watch` job (files mode only).
- Any other `.md` file here is a note. Every note starts with front matter:

```
---
source: <where this came from: a link, a meeting, a person's role>
date: YYYY-MM-DD
trust: verified | reported | guess
review_by: YYYY-MM-DD
---
```

## Elsewhere in this repo

- Product context (when Quiver is off): `../profile/<product>/`
- Preferences for how the agent works: `../memory/MEMORY.md`
- Reports, drafts, and tasks (when Quiver is off): `../outputs/`

## Outside systems

One line per system: what it holds, where it is, and any rule for reading it. Examples:

- CRM: <tool and workspace>. Ask before reading; never export contacts.
- Analytics: <tool and project>. Read-only.
- Hosted Quiver (QuiverGTM.dev): product context, competitors, research, tasks, and reports for products set to hosted in `os.conf`.

Replace the examples with your own as you connect tools.

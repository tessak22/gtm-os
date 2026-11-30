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

## Notes

One line per note in this folder, so an agent can find a note by what it is about, even when the note uses different words than the question. To find something, read this list first and open the note before answering from it. Search (`grep`, `system/memory search`) is the fallback.

Line format: `- <path>: <what the note is about, in the words someone would ask with>`. Name the topic, not the answer: "the plumber's advice on the boiler", not "replace the valve, $240". Exact values stay in the note, so the line never goes stale when a number changes. `system/kb new` adds the line for you; update it by hand when you rename, delete, or change what a note covers. `system/kb check` and the weekly `kb-health` check list notes with no line and lines with no note. How the base works: `skills/knowledge/SKILL.md`.

- `dx-notes.md`: product friction the team hit while using its own product, each with the stage, the exact command and output, and whether it is still open.
- `editorial-principles.md`: the standard for anything published outside your own site: accuracy, sourcing, disclosure, tone, and the review steps before it ships.
- `quiver-feedback.md`: problems with hosted Quiver and features the person wishes it had, each filed as a GitHub issue on the Quiver repo.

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

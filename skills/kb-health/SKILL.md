---
name: kb-health
description: "Weekly knowledge health check: files knowledge/inbox items, flags notes past their review_by date, finds contradictions between notes and the product context (profile or Quiver), logs repeated job failures to knowledge/friction.md, checks AGENTS.md size, and finds memory notes that conflict or are missing from the index. Proposes fixes as decisions; never applies them on its own. Runs weekly as the kb-health job; also use for 'check my knowledge base', 'file the inbox', 'clean up memory', or 'find stale notes'."
---

# Knowledge health check

Keeps the knowledge base, memory, and operating rules clean and current. **Propose, don't apply.** A scheduled run saves one report and edits only `knowledge/friction.md` (a log). Every other change waits for the person's yes in `/morning`. In an interactive session, apply only the numbered fixes the person approves.

Load `job-conventions` first. Its store, voice, and Decisions rules apply. The `knowledge` skill holds the rules this check enforces: its `map.md` says where each fact belongs, and `intake.md` says how index lines are written.

## Which checks run for which product

The knowledge base, memory, and `AGENTS.md` are shared. When the runner runs this once per product, run the shared checks (1, 2, 4, 5, 6) only for the first product in `PRODUCTS`. Run check 3 (contradictions with context) for every product.

## Step 1: Gather

Read all of these before judging anything:

| Home | How to read it |
|---|---|
| Operating rules | `AGENTS.md`, `CLAUDE.md` |
| Memory | `memory/MEMORY.md`, every `memory/*.md` file, and `system/memory prefs-check` |
| Knowledge base | `knowledge/index.md`, `knowledge/friction.md`, every note under `knowledge/` (front matter: `source`, `date`, `trust`, `review_by`), and `knowledge/decisions/` |
| Inbox | Every file in `knowledge/inbox/`; with Quiver, also unreviewed research entries (`list_research_entries`) |
| Product context | `system/store context <product>` (step 0 of `job-conventions`) |
| Run history | Failure items in recent day files (`state/decisions/*.md`, skill `system` or `checks`) and `system/memory recent --kind run --limit 100` |

## Step 2: Check

1. **Inbox.** For each inbox item, propose where its durable facts belong: a new or existing note in `knowledge/` (give the file name and the front matter), a pointer line in `knowledge/index.md`, a proposed profile or Quiver context change, a `memory/` note (only for how the person wants the agent to work), or nowhere (it is just research; archive it). Quote the facts you would move.
2. **Past review date.** Notes whose `review_by` date has passed, and notes missing any of the four front matter fields. For each: what to check, and the source to check it against.
3. **Contradictions.** A note, memory, or index line that states something different from the product context, or from another note. Quote both lines briefly and say which source is newer or more trusted (`verified` over `reported` over `guess`). The product context wins unless the note is newer and `verified`; then propose a context change instead.
4. **Repeated failures.** A job that failed, or failed the same output check, in two or more runs in the last 14 days. Append one entry per pattern to `knowledge/friction.md` (format in that file), unless an entry for the same pattern is already there; then add the new dates to it. Propose the fix as a decision.
5. **`AGENTS.md` size.** `wc -c AGENTS.md` must stay under 8,000 bytes. If it is over, propose what to move into `docs/`.
6. **Notes index.** From the `system/kb check` facts: notes with no line in the Notes section of `knowledge/index.md` (NO LINE), lines whose note is gone (LINE POINTS AT MISSING), and lines with no description (EMPTY LINE). For each missing line, read the note and propose the line: what the note is about, in the words someone would ask with, naming the topic and leaving out exact values (numbers, prices, dates, names of products the note decides on). Also read the existing lines against their notes and propose a rewrite for any line that no longer matches what the note covers, or that holds an exact value. Batch all index fixes into one decision.
7. **Memory.** Start from `system/memory prefs-check`: index lines pointing at missing files (INDEX POINTS AT MISSING), notes missing from the index (NOT IN INDEX), notes waiting on a confirmation (TENTATIVE: propose the one question to ask), and likely duplicates (LIKELY DUPLICATE: read both; if they cover the same preference, propose one merged note that keeps the newer statement and a `- Changed YYYY-MM-DD: was ...` line). Then, by reading: two notes that say different things about the same preference, and notes that hold business facts instead of preferences (propose moving them to `knowledge/`).

Facts only. No framing. Never phrase a finding as something the person missed.

## Step 3: Report

Save one report through the store (`job-conventions`, "Save a report"), title `Knowledge health check YYYY-MM-DD`. Body:

- **First line:** the number of proposed fixes and the most important one.
- **Numbered fix list:** one item per fix: the file, the exact current text, the proposed change, and the reason. For a Quiver context change, give the field and the exact proposed text.
- **Inbox:** each item and where it should go.
- **Friction:** entries added or updated in `knowledge/friction.md`.
- **Clean checks:** one line naming the checks that found nothing.

When nothing needs fixing, still save the report and say so in its first line. No Decisions block in that case.

### Decisions

End the report and the session output with a Decisions block in the `job-conventions` format, skill field `kb-health`, at most 5 lines, most important first. Batch similar fixes into one line ("File these 4 inbox items as listed in fixes 1 to 4?"). `evidence` is the note or file the fix is about when there is one, else the report; `artifact` is the report.

```
## Decisions
- D1 | <product> | kb-health | File these 4 inbox items as listed in fixes 1 to 4 of the report? | recommend: yes | evidence: <report> | artifact: <report>
- D2 | <product> | kb-health | Update the pricing note to match the profile, as in fix 5? | recommend: yes | evidence: <note path> | artifact: <report>
```

## Applying approved fixes (interactive, or from `/morning`)

When the person approves fixes by number:

- **Inbox item:** write the note (with all four front matter fields) and its line in the Notes section of `knowledge/index.md`, or just a pointer line, then delete the inbox file. With Quiver, mark the research entry reviewed.
- **Note past review:** check it against the named source, then update the note and its `review_by` date, or delete it.
- **Contradiction:** edit the note; for a context change, files mode edits `profile/<product>/<file>.md` with the exact approved text, Quiver mode uses `propose_context_update`. Never `apply_context_update`.
- **Notes index:** add, rewrite, or remove the lines in the Notes section of `knowledge/index.md` exactly as approved.
- **Memory:** edit, merge, or delete the memory file and update `memory/MEMORY.md` in the same change.
- **`AGENTS.md`, a job, or a skill:** make the edit, then run `system/review`. Keep it only when the review is clean; otherwise undo it and report the finding.

Then add a line to the report saying what was applied.

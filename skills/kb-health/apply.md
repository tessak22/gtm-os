# Applying approved fixes (interactive, or from `/morning`)

When the person approves fixes by number:

- **Inbox item:** write the note (with all four front matter fields) and its line in the Notes section of `knowledge/index.md`, or just a pointer line, then delete the inbox file. With Quiver, mark the research entry reviewed.
- **Note past review:** check it against the named source, then update the note and its `review_by` date, or delete it.
- **Contradiction:** edit the note; for a context change, files mode edits `profile/<product>/<file>.md` with the exact approved text, Quiver mode uses `propose_context_update`. Never `apply_context_update`.
- **Notes index:** add, rewrite, or remove the lines in the Notes section of `knowledge/index.md` exactly as approved.
- **Memory:** edit, merge, or delete the memory file and update `memory/MEMORY.md` in the same change.
- **`AGENTS.md`, a job, or a skill:** make the edit, then run `system/review`. Keep it only when the review is clean; otherwise undo it and report the finding.

Then add a line to the report saying what was applied.

# Upkeep: checks and routines

## Any time

`system/kb check` checks front matter, past review dates, index lines (notes with no line, lines with no note, empty lines), and links between notes. Run it after any change to `knowledge/`. Fix what it reports in the same session.

## Weekly (the kb-health job)

The `kb-health` job runs `system/kb check` in its setup step and hands the results to the `kb-health` skill, which also:

- proposes where each inbox item belongs;
- reads index lines against their notes and proposes rewrites for lines that drifted or hold exact values;
- finds contradictions between notes and the product context;
- logs repeated job failures to `friction.md`;
- checks `AGENTS.md` size and the memory index.

It proposes; the person approves in `/morning`.

## When a note comes due

Check it against its `source`. Then do one of:

- **Still true:** set a new `review_by`, and update `date` and `trust` if you re-checked the primary source.
- **Changed:** update the facts, the date, and the index line if the topic shifted.
- **No longer useful:** delete it and remove its index line.

## Signs the base needs a different shape

Log these in [structure-log.md](structure-log.md) before changing anything:

- the index passes about 300 lines, or reading it costs noticeably more than the notes it points to (time for a search step or subfolders with their own index);
- the same search keeps failing (index lines need better words);
- notes keep getting filed in the wrong home (the map needs a clearer rule).

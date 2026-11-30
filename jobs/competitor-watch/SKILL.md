---
name: competitor-watch
description: "Daily snapshot of each competitor page listed in profile/<product>/competitors.md: fetch the page, extract JSON that matches the page type's schema (homepage, pricing, changelog, docs, blog, careers, github, profile), and write it to this run's snapshot folder. The job compares snapshots and writes the changes file that rival-intel reads. Skipped with hosted Quiver. Use for 'competitor watch', 'snapshot competitor pages', 'what changed on competitor sites'."
---

# Competitor watch

The job does the bookkeeping. Before the session, `PRE` reads `profile/<product>/competitors.md` and hands you the page list and this run's snapshot folder in the run facts. After the session, `POST` compares each new snapshot with the last one, writes the changes, and moves the snapshots into `knowledge/competitors/<product>/`. Your part is the middle: one JSON file per page.

Do not compare, summarize, or move anything. Do not write outside the snapshot folder. Why: the scripts compare and move files the same way every run; anything you write elsewhere would be read as a real change or left behind.

## Inputs (from the run facts)

- **Snapshot folder:** `state/competitor-watch/<run-ts>/<product>/`
- **Pages:** one per line, `slug<TAB>name<TAB>type<TAB>url`
- **Extraction backend:** `web` (you fetch every page) or `tabstack` (the job already extracted most pages; you handle only the ones listed under "Failed pages")
- If the facts say the competitor list is not ready, fetch nothing and print the Decisions block the facts give you.

## For each page

1. Read the schema for the page type: `jobs/competitor-watch/schemas/<type>.json`. Its `description` fields say what each field means and what to look for.
2. Fetch the URL with web fetch.
3. Build one JSON object that matches the schema:
   - Use only what the page shows. Never fill a field from memory or from another page. Why: every field is compared with tomorrow's snapshot, so a guess becomes a false change.
   - A field the page does not show is `null` (or `[]` for a list). Do not invent placeholder values such as `0`, `-1`, or `"N/A"`. Why: a placeholder looks like a real value and shows up as a change when the page later shows the real one.
   - Keep prices, versions, and dates exactly as displayed. Why: reformatting creates diffs that are not real changes.
   - Lists follow the page's order. Why: the same list in a new order would read as a change.
4. Write it to `<snapshot folder>/<slug>/<type>.json`. The file holds only the JSON object, no wrapper and no commentary. Why: the compare script parses the file as JSON.

Work through every page, even when one fails. Why: one bad page should not cost the snapshot of every other page.

## When a page fails

A page fails when the fetch errors, the page is blocked or asks for a login, or the content is too thin to fill the schema's required fields (common when a page needs JavaScript to show its content).

- Do not write a file for that page. Why: a missing file keeps the last snapshot as the baseline; a guessed file would show up as a false change.
- Try once more with a close variant only when it is obvious (for example the same URL with or without a trailing slash). No other retries. Why: a page that fails twice will not fix itself in this run, and retries slow every other page.
- Record it in the Log as `<slug> <type>: <reason>`.

## Output

```
## Log
- pages written: <n> of <total>
- failed: <slug> <type>: <reason>   (one line each, or "none")

## Decisions
```

Decisions, one line each, only for things the person must fix:

- The URL looks wrong or moved (a 404, or a redirect to an unrelated page): `- D<n> | <product> | competitor-watch | Update the <type> URL for <name> in profile/<product>/competitors.md (it <reason>)? | recommend: yes | evidence: <url> | artifact: none`
- Most pages failed with the `tabstack` backend for a reason that is not the page itself (auth, quota): one decision naming the fix.

No failures means an empty Decisions block. One page failing once (a timeout, a blip) is a Log line, not a decision. Why: decisions are for things the person must fix; blips fix themselves.

## Which note to open for which task

| Task | Open |
|---|---|
| Checking your output before you finish | [expectations.md](expectations.md) |

The field definitions for each page type are in `jobs/competitor-watch/schemas/<type>.json`.

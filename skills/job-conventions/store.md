# The store: where everything is read and saved

Jobs never call Quiver or write output files any other way. Follow the row for the product's mode.

| Need | Files mode (`QUIVER` off) | Hosted Quiver mode |
|---|---|---|
| Context, audience, voice, words to avoid | `system/store context <product>` (reads `profile/<product>/*.md`) | `system/store context <product>` (reads `get_context`) |
| Competitors | `profile/<product>/competitors.md`, changes in `knowledge/competitors/<product>/changes/` | `list_competitors`, `get_competitor`, `get_competitive_intel` |
| Save a report | `outputs/reports/YYYY/MM/<job>-<product>-<YYYY-MM-DD>.md` | `save_artifact` |
| Same-day rerun | Overwrite that same file | `update_artifact` on that day's artifact, never a second one |
| Prior reports (dedupe) | `system/store prior-report <product> <job>`, then read it | `list_artifacts`, `get_artifact` |
| Research and signals | One file per entry in `knowledge/inbox/` | `save_research_entry` |
| Tasks | `system/store add-task <product> <title> <due> [url]`; list with `system/store tasks <product>` | `create_task`; list with `get_this_week` |
| Content calendar | `outputs/drafts/` with `publish_date` in front matter | `get_content_calendar`, `save_content` |
| A positioning change worth making | A decision proposing the exact edit to `profile/<product>/<file>.md` | `propose_context_update` (complete value and reason). Never `apply_context_update` |
| Performance numbers | In the report under `outputs/reports/` | `log_performance`, `log_content_metrics` |

Rules:
- Report title: `<Job title> YYYY-MM-DD` (local run date). Plain markdown. Under about 12,000 characters: fewer rows, not more prose.
- Files mode reports start with front matter: `job`, `product`, `date`, `title`.
- Quiver mode: tag every artifact with `gtm-job`, the job name, and the product. Never `run_competitor_scan`, `add_competitor`, `update_competitor`, `remove_competitor`, or `set_competitive_intel` from a job; raise a decision instead.
- At most 3 research entries per run, each with a real source link.
- If a save fails twice, print the full report in the session and the line `Store save failed: <error>`.

## Dedupe with memory

Before reporting an item (a thread, a page change, an event, a prospect), check it:

- `system/memory seen <job> <product> <key>` exits 0 when it was already reported. Skip it.
- After saving the report, mark each reported item: `system/memory mark-seen <job> <product> <key>`.
- The key is the item's URL (the memory tool normalizes it) or a stable ID.

Also read the prior report for the same job and product, only to dedupe.

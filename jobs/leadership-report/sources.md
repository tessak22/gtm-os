# Leadership report sources

Part of the `leadership-report` job. Open when gathering the month's numbers. The budget and the unavailable rule in `SKILL.md` apply to every source here.

1. **Weekly reports.** Read every `weekly-report` report for the product dated in the period, through the store's prior-report path (files: `outputs/reports/YYYY/MM/weekly-report-<product>-<date>.md`; Quiver: `list_artifacts`, `get_artifact`). These are the main source for the numbers. Build period values from the weekly rows, never by re-deriving a metric. Why: re-deriving gives numbers that disagree with what the weekly reports already showed.
   - Counts (new signups, new accounts, new developers): sum of the weekly values in the period.
   - Per-user and active-user numbers: average of the weekly values in the period (say "weekly average").
   - Rates: sum of the weekly numerators over the sum of the weekly denominators (for example 34 of 312 new accounts).
   - Count only weeks that start inside the period. Say how many weeks were available. Why: a week counted in two months double-counts it, and a short month needs saying.
2. **Analytics connectors (optional, reads only).** Only the tools listed in the job facts. Use them to fill gaps the weekly reports left, never to replace a number the weekly reports already hold. Why: one number, one source; the monthly view must match the weeklies. A number the connectors cannot give gets "not tracked" and the data that is missing. Never estimate. Why: an estimate in a leadership report gets repeated as fact.
3. **Feedback themes.** Research entries and inbox items in the period whose titles start `Feedback:` (files: `knowledge/inbox/`; Quiver: `list_research_entries`). Group by theme, count per theme. No customer names. Why: the report travels to people who should not see who said what.
4. **Shipped changes.** Reports and notes in the period that record shipped product changes (changelog posts, release notes the store holds). Titles and one line each, linked.
5. **Content and GTM results.** Content published in the period (files: `outputs/drafts/` with `published: true` and a `publish_date` in the period; Quiver: `list_content`), the headline lines of the period's weekly reports, and any performance log the store holds.
6. **Targets.** Only targets written down: `profile/<product>/product.md` sections named goals, targets, or OKRs (files mode), or campaigns and artifacts whose titles contain `OKR`, `goal`, `target`, or `roadmap` (Quiver). Any metric without a written target gets "target: unknown". Never invent a target or a pace. Why: an invented target makes the team look on or off track against a goal nobody set.

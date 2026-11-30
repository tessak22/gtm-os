---
name: leadership-report
description: "Monthly plain-facts review for a manager or exec: the month's key numbers against the month before, anomalies, feedback themes, what shipped, content and GTM results, and progress against written targets. Built from the month's weekly-report reports plus any read-only analytics connectors. Saves one draft report through the store and raises one decision to polish and send it. Runs from jobs/leadership-report/job.sh on the first Monday of each month; also use for 'leadership report', 'monthly review', 'exec update'."
---

# Leadership report (monthly)

Load `job-conventions` first and run its Step 0 for the product. This skill wins on job-specific steps. Never silent: the draft ships even when sources fail (say which).

## Inputs

- `product`: from the job facts (`GTM_PRODUCT`).
- `period`: the previous calendar month, from the job facts, compared with the month before it.

The job runs every Monday and does nothing outside the first-Monday week of the month. If that week was missed (computer asleep, failed run), run it late by hand: `LEADERSHIP_RUN_ANYWAY=1 FORCE=1 system/run-job leadership-report <product>`. When run by hand in a session, the period is the previous calendar month.

## Sources

Max 60 tool calls. If the budget runs short, drop connectors first, then content, and mark them unavailable. Missing = **unavailable**, never zero; name the failed source.

1. **Weekly reports.** Read every `weekly-report` report for the product dated in the period, through the store's prior-report path (files: `outputs/reports/YYYY/MM/weekly-report-<product>-<date>.md`; Quiver: `list_artifacts`, `get_artifact`). These are the main source for the numbers. Build period values from the weekly rows, never by re-deriving a metric:
   - Counts (new signups, new accounts, new developers): sum of the weekly values in the period.
   - Per-user and active-user numbers: average of the weekly values in the period (say "weekly average").
   - Rates: sum of the weekly numerators over the sum of the weekly denominators (for example 34 of 312 new accounts).
   - Count only weeks that start inside the period. Say how many weeks were available.
2. **Analytics connectors (optional, reads only).** Only the tools listed in the job facts. Use them to fill gaps the weekly reports left, never to replace a number the weekly reports already hold. A number the connectors cannot give gets "not tracked" and the data that is missing. Never estimate.
3. **Feedback themes.** Research entries and inbox items in the period whose titles start `Feedback:` (files: `knowledge/inbox/`; Quiver: `list_research_entries`). Group by theme, count per theme. No customer names.
4. **Shipped changes.** Reports and notes in the period that record shipped product changes (changelog posts, release notes the store holds). Titles and one line each, linked.
5. **Content and GTM results.** Content published in the period (files: `outputs/drafts/` with `published: true` and a `publish_date` in the period; Quiver: `list_content`), the headline lines of the period's weekly reports, and any performance log the store holds.
6. **Targets.** Only targets written down: `profile/<product>/product.md` sections named goals, targets, or OKRs (files mode), or campaigns and artifacts whose titles contain `OKR`, `goal`, `target`, or `roadmap` (Quiver). Any metric without a written target gets "target: unknown". Never invent a target or a pace.

## Anomalies

For each key number and rate, compare the period with the one before. A drop of 15% or more on a base of 10 or more is an anomaly: it goes in the Anomalies section with its source link.

## Style (leadership audience)

- Lead each line with the bet behind the work and what it will show, then the number. Example: "Quickstart rewrite, betting it shortens time to first result: median 3 days in the period, from 5.5 the month before (source)."
- Plain facts with sources. No "I". No combative verbs. No unproven outcome claims. No apology, justification, or framing.
- Never request sign-off, approval, or feedback in the body. No "Asks" section.
- Every rate shows numerator, denominator, period. No em dashes. Words to avoid from the store never appear. No customer or user names.

## Report

Title `Leadership Report <Month YYYY>` (the period). Under about 12,000 characters.

```
# Leadership Report <Month YYYY> (<product>)

## Summary            (three lines: the biggest moves, each a number with its change and source)
## Key numbers        (table: number, this period, last period, change, target)
## Anomalies          (15%+ drops, or "None")
## Feedback themes
## Shipped
## Content and GTM results
## Targets            (each written target, current value; unknowns marked unknown)
## Sources and gaps   (weekly reports used, connectors used, what was unavailable)
```

## Save

Save through the store per `job-conventions` (job `leadership-report`). It is a draft for the person to polish. A rerun for the same period replaces the saved report, never a second one. If the save fails twice, print the report and `Store save failed: <error>`.

## Decisions

End the report and the session output with one line, plus at most one anomaly line:

```
## Decisions
- D1 | <product> | leadership-report | Polish and send the <Month YYYY> leadership report? | recommend: yes | evidence: <newest weekly report path or URL> | artifact: <saved report path or URL>
```

A second line only when an anomaly crossed the threshold and the weekly reports have not already raised it:

```
- D2 | <product> | leadership-report | Add a task to investigate the <n>% drop in <number> in <Month YYYY>? | recommend: yes | evidence: <source link> | artifact: <saved report path or URL>
```

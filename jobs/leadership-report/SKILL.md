---
name: leadership-report
description: "Plain-facts review for a manager or exec, in two modes. Monthly: the month's key numbers against the month before, anomalies, feedback themes, what shipped, content and GTM results, revenue influence, and progress against written targets. Quarterly (business impact report): the quarter against the quarter before, tied to the Five Key Numbers, the seven journey stages, the time to value trend, and the targets for the company stage. Built from weekly-report reports plus any read-only analytics and CRM connectors. Saves one draft report through the store and raises one decision to polish and send it. Runs from jobs/leadership-report/job.sh (monthly in the first-Monday week, quarterly in the second-Monday week of each quarter); also use for 'leadership report', 'monthly review', 'exec update', 'quarterly business impact report'."
---

# Leadership report (monthly and quarterly)

Load `job-conventions` first and run its Step 0 for the product. This skill wins on job-specific steps. Never silent: the draft ships even when sources fail (say which). Why: the person needs a draft every month; a gap they can see beats no report.

## Inputs

- `product`: from the job facts (`GTM_PRODUCT`).
- `mode`: `monthly` or `quarterly`, from the job facts.
- `period`: from the job facts. Monthly: the previous calendar month against the month before it. Quarterly: the previous quarter against the quarter before it.

Missed a run (computer asleep, failed run)? `LEADERSHIP_RUN_ANYWAY=1 FORCE=1 system/run-job leadership-report <product>`, with `LEADERSHIP_MODE=quarterly` for the business impact report. In a session by hand, the period is the previous full month or quarter.

## Sources

Max 60 tool calls. If the budget runs short, drop connectors first, then content, and mark them unavailable. Why: the weekly reports hold the core numbers; connectors and content only fill in around them. Missing = **unavailable**, never zero; name the failed source. Why: a zero in front of an exec reads as a real collapse.

Gather seven sources in order: weekly reports (the main source), analytics connectors, feedback themes, shipped changes, content and GTM results, written targets, and revenue influence. How to read each, and how to build period values from weekly rows, is in [sources.md](sources.md). Quarterly mode adds the steps in [quarterly.md](quarterly.md).

Never estimate a number, and never invent a target or a pace; a metric with no source is "not tracked" and one with no written target is "target: unknown". Why: an estimate or invented target in a leadership report gets repeated as fact.

## Anomalies

For each key number and rate, compare the period with the one before. A drop of 15% or more on a base of 10 or more is an anomaly: it goes in the Anomalies section with its source link.

## Style (leadership audience)

- Lead each line with the bet behind the work and what it will show, then the number. Why: leadership reads for what the work is meant to prove, not a list of activity. Example: "Quickstart rewrite, betting it shortens time to first result: median 3 days in the period, from 5.5 the month before (source)."
- Plain facts with sources. No "I". No combative verbs. No unproven outcome claims. No apology, justification, or framing. Why: the report is about the business, and claims an exec repeats must hold up.
- Never request sign-off, approval, or feedback in the body. No "Asks" section. Why: the report informs; asks in the body put the reader on the spot and stall the update.
- Every rate shows numerator, denominator, period. No em dashes. Words to avoid from the store never appear. No customer or user names. Why: the same voice and privacy rules as every report, checked after the run.

## Report

Title from the job facts: `Leadership Report <Month YYYY>` or `Business Impact Report <Qn YYYY>`. Under about 12,000 characters. Why: an exec reads it in one sitting.

Use the sections and order in [report-format.md](report-format.md).

## Save

Save through the store per `job-conventions` (job `leadership-report`). It is a draft for the person to polish. A rerun for the same period replaces the saved report, never a second one. Why: two drafts for one month invite sending the wrong one. If the save fails twice, print the report and `Store save failed: <error>`.

## Decisions

End the report and the session output with one line, plus at most one anomaly line. Why: this job's only real action is sending the draft; more lines bury it.

```
## Decisions
- D1 | <product> | leadership-report | Polish and send the <Month YYYY> leadership report? | recommend: yes | evidence: <newest weekly report path or URL> | artifact: <saved report path or URL>
```

Quarterly asks "Polish and send the <Qn YYYY> business impact report?".

A second line only when an anomaly crossed the threshold and the weekly reports have not already raised it. Why: the person already said yes or no to it once that week.

```
- D2 | <product> | leadership-report | Add a task to investigate the <n>% drop in <number> in <Month YYYY>? | recommend: yes | evidence: <source link> | artifact: <saved report path or URL>
```

## Which note to open for which task

| Task | Open |
|---|---|
| Reading each source and building period values from weekly rows | [sources.md](sources.md) |
| Quarterly mode: quarter over quarter, journey stages, time to value trend, targets by stage | [quarterly.md](quarterly.md) |
| Writing the draft (sections and order) | [report-format.md](report-format.md) |
| Checking your draft before you finish | [expectations.md](expectations.md) |

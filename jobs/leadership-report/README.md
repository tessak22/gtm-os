# leadership-report

A plain-facts review for your manager or an exec, in two modes:

- **Monthly:** the month's key numbers against the month before, anomalies, feedback themes, what shipped, content and GTM results, revenue influence, and progress against the targets you wrote down.
- **Quarterly (business impact report):** the quarter against the quarter before, tied to the Five Key Numbers, the seven journey stages, the time to value trend by month, the bets behind the quarter's work, and the targets for your company stage.

Each run saves a draft for you to polish and raises one decision in the morning queue.

## Schedule

`weekly 1 09:50`: every Monday, but it only runs in two weeks. The first-Monday week of each month writes the monthly report. The second-Monday week of January, April, July, and October writes the quarterly report, a week after that month's monthly one. Other Mondays print one line and start no session.

Missed a run (computer asleep)? Run it late:

```
LEADERSHIP_RUN_ANYWAY=1 FORCE=1 system/run-job leadership-report <product>
LEADERSHIP_RUN_ANYWAY=1 LEADERSHIP_MODE=quarterly FORCE=1 system/run-job leadership-report <product>
```

Run the two on different days. Both save under the job's name and the day's date, so a second run on the same day replaces the first.

## What it needs

- The month's `weekly-report` reports. That is the main source, so turn on `weekly-report` first.
- Optional: read-only analytics connectors. List their tool names in `os.conf`:

```
TOOLS_leadership_report="mcp__your-analytics__query"
```

- Optional: targets for your company stage in `profile/<product>/strategy.md` (the `strategy` skill writes it), or under a Goals or Targets heading in `profile/<product>/product.md`, or Quiver campaigns. Without them, every target reads "target: unknown".
- Optional: a read-only CRM tool in `TOOLS_leadership_report` for the revenue influence section (the `revenue-influence` skill explains the method). Without one, that section says "unavailable".

## Output

One report per month, `Leadership Report <Month YYYY>`, and one per quarter, `Business Impact Report <Qn YYYY>`, saved through the store (`outputs/reports/` or Quiver), and one decision:

```
- D1 | my-product | leadership-report | Polish and send the November 2026 leadership report? | recommend: yes | evidence: outputs/reports/2026/11/weekly-report-my-product-2026-11-30.md | artifact: outputs/reports/2026/12/leadership-report-my-product-2026-12-07.md
```

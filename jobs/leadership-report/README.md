# leadership-report

A monthly, plain-facts review for your manager or an exec: the month's key numbers against the month before, anomalies, feedback themes, what shipped, content and GTM results, and progress against the targets you wrote down. It saves a draft for you to polish and raises one decision in the morning queue.

## Schedule

`weekly 1 09:50`: every Monday, but it only runs in the first-Monday week of the month. Other Mondays print one line (`leadership-report <product>: not the first Monday`) and start no session.

Missed the first Monday (computer asleep)? Run it late:

```
LEADERSHIP_RUN_ANYWAY=1 FORCE=1 system/run-job leadership-report <product>
```

## What it needs

- The month's `weekly-report` reports. That is the main source, so turn on `weekly-report` first.
- Optional: read-only analytics connectors. List their tool names in `os.conf`:

```
TOOLS_leadership_report="mcp__your-analytics__query"
```

- Optional: targets written in `profile/<product>/product.md` under a Goals or Targets heading (or Quiver campaigns). Without them, every target reads "target: unknown".

## Output

One report per month, `Leadership Report <Month YYYY>`, saved through the store (`outputs/reports/` or Quiver), and one decision:

```
- D1 | my-product | leadership-report | Polish and send the November 2026 leadership report? | recommend: yes | evidence: outputs/reports/2026/11/weekly-report-my-product-2026-11-30.md | artifact: outputs/reports/2026/12/leadership-report-my-product-2026-12-07.md
```

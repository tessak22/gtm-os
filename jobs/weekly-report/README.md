# weekly-report

Your Monday scorecard: the Five Key Numbers, one milestone per developer journey stage (Discovery, First Impression, Onboarding Setup, First Value, Adoption, Expansion, Advocacy) with the conversion between stages, and time to value, week over week with a 4-week trend, plus what shipped, what the other jobs found, and what is planned this week. Facts only; anything that needs you becomes a decision.

## Schedule

`weekly 1 09:45` (Mondays).

## What it needs

Nothing to start. Two ways to feed it numbers:

1. **By hand (default).** The first run copies `jobs/weekly-report/weekly-numbers.template.md` to `outputs/weekly-numbers.md`. Each Monday, add a `## Week of <Monday>` section at the top and fill in what you have: the Five Key Numbers, the count that reached each journey stage, and time to value. The `tracking-plan` skill helps you pick one event per stage. If this week's section is missing or empty, the report still ships and the morning queue asks you to fill it in and rerun. With more than one product, keep one file per product as `outputs/weekly-numbers-<product>.md`.
2. **Analytics connectors (optional).** Connect your analytics tool's MCP server in Claude Code, then list the read-only tool names in `os.conf`:

```
TOOLS_weekly_report="mcp__your-analytics__query mcp__your-analytics__list_insights"
```

See `docs/connectors.md` for tested options.

## Output

One report per week, `Weekly Marketing Report: <Mon date>`, saved through the store. When the numbers are missing:

```
- D1 | my-product | weekly-report | Fill in outputs/weekly-numbers.md for the week of 2026-11-23, then rerun weekly-report? | recommend: yes | evidence: outputs/weekly-numbers.md | artifact: outputs/reports/2026/11/weekly-report-my-product-2026-11-30.md
```

With targets in `profile/<product>/strategy.md` (the `strategy` skill writes it), the report shows each number beside its target. With a read-only CRM tool in `TOOLS_weekly_report`, it adds a revenue influence section (method in the `revenue-influence` skill); without one, that section says "unavailable".

`leadership-report` builds its monthly numbers from these reports.

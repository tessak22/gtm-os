---
name: journey-metrics
description: "Measure the developer journey from analytics: how many developers reach each of the seven stages (Discovery, First Impression, Onboarding Setup, First Value, Adoption, Expansion, Advocacy), the conversion from each stage to the next by signup cohort, time in each stage, time to value, and where the journey loses the most people. Facts only, no causes. Needs a read-only analytics connector; without one it says so and stops. Use for 'journey metrics', 'funnel by stage', 'where do developers drop off', 'time to first value', 'activation rate'. The weekly-report job uses its method for the cohort conversions."
---

# Journey metrics

Measures the seven journey stages from product and site events. It reports numbers and where the journey leaks. It does not explain why: that is research and the `journey-audit` job.

## Inputs

- `product`: one of the products in `os.conf` (ask if there is more than one and none was named).
- Period: the last 4 complete calendar-week cohorts that have had the full window, against the 4 cohort weeks before them ([method.md](method.md)).
- Unit: the account when teams use the product, the developer otherwise. Ask once if the context does not say.

## Steps

0. **Context:** `system/store context <product>`. Stop and pass the message on if it exits 3 or 4.
1. **Map stages to events.** One milestone event per stage, from the product's tracking plan (files: `outputs/tracking-plan-<product>.md`; Quiver: the newest "Tracking Plan" artifact), else the `## Developer journey` section of the audience in the context, else the defaults in `skills/job-conventions/journey.md`. Confirm the map with the person in one line.
2. **Check each event exists** with a count for the period.
3. **Compute** conversion, time in stage, and time to value with [method.md](method.md).
4. **Find the leak** and list the gaps, then save and decide.

## Rules, and why

1. **No analytics connector, no numbers.** Say "This needs a read-only analytics connector (see docs/connectors.md)" and stop. Never estimate a conversion. Why: a guessed funnel looks exactly like a measured one once it is written down.
2. **Use the seven stages in order, with their names.** Why: every report in GTM OS shares one journey.
3. **A stage with no event is "no event", never filled in from its neighbors.** An event with a zero count is reported as zero, with a note. Why: an interpolated stage invents a conversion.
4. **Only units that have had the full window count:** whole cohorts, and within them each unit's window from its arrival at the stage ([method.md](method.md)). Younger cohorts are left out and listed. Why: counting people who have not had time to convert as non-converters makes every recent week look worse.
5. **Rows with fewer than 30 in the denominator show their numbers with "n under 30, not compared".** Why: small samples swing on noise.
6. **Never mix units across stages.** The one labeled exception is Discovery, counted per visit. Why: accounts and developers convert at different rates.
7. **Report facts, not causes.** Name the leaking stage and its splits; link any open hypothesis or audit finding about it. Why: a cause the data does not show sends the team to fix the wrong thing.
8. **Queries read only, aggregates only: counts and medians, never raw rows or personal data.** Why: reports get shared, and the connector must never be changed by this skill.
9. **Save through the store; decisions use the exact format from `skills/job-conventions/SKILL.md`.** Why: the morning queue parses the line.

## Output

A report titled `Journey Metrics YYYY-MM-DD`: a title block (period, unit, window, sample threshold), a stage table (stage, event, reached, reached next within window, conversion, prior period, change in points, median and 75th percentile days to next stage), time to value, the leaking stage with its splits, and gaps. Save it with `system/store save-report <product> journey-metrics <file>` (files) or `save_artifact` (Quiver, tags `journey-metrics` and the product).

At most one decision, when a leak or a gap is clear: "Add a task to look into the drop at <stage> (<numbers>)?" or "Run the tracking-plan skill for the stages with no event?", with the analytics view or tracking plan as evidence.

## Which note to open for which task

| Task | Open |
|---|---|
| Cohorts, the window, formulas, splits, and a worked example | [method.md](method.md) |

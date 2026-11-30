# Method: cohorts, formulas, and splits

Part of the `journey-metrics` skill. The weekly-report job uses the same rules for its cohort conversions.

## Cohorts and the window

- A cohort is the set of units (developers or accounts) whose First Impression milestone (signup) fell in one calendar week.
- The window W is how many days a unit has to reach the next milestone. Default 28.
- A cohort counts only when its week end plus W days is on or before the run date. Younger cohorts are listed under gaps.
- Within a cohort that counts, a stage's conversion counts a unit only when its arrival at that stage plus W days is on or before the run date. Units that reached the stage later have not had their full window and are left out of that row.
- The period is the last 4 complete calendar-week cohorts that count; the prior period is the 4 cohort weeks before those.
- Discovery counts first visits, not units, so its conversion is signups per first visit, labeled "per visit". The denominator is first visits in the same calendar weeks as the cohorts that count. It is the one row whose unit differs.

## Formulas

- **Stage conversion** = units that reached the next milestone within W days of reaching this one / units that reached this milestone, over the cohorts that count.
- **Change** = this period's conversion minus the prior period's, in percentage points, with the same event definitions.
- **Time in stage** = median and 75th percentile of (next milestone date minus this milestone date), over units in the counting cohorts that reached the next milestone within W days.
- **Time to value** = median and 75th percentile of (First Value date minus First Impression date), over units in the counting cohorts that reached First Value within W days of signup. The cap keeps periods comparable: older cohorts would otherwise add slow converters younger ones have not had time to show.
- **Small sample** = denominator under 30.

Worked example: 389 accounts reached Onboarding Setup in the cohorts that count; 171 reached First Value within 28 days. Conversion = 171 / 389 = 44.0%. The prior period was 52.1%. Change = -8.1 points.

## Adoption threshold

Adoption needs a stated threshold, for example the core action on 3 distinct days within the window. Use the tracking plan's; if it has none, ask once and record it in the title block.

## Finding the leak

The leaking stage is the one with the largest drop in conversion points against the prior period, among rows with 30 or more in the denominator. Split it by acquisition source (`utm_source` or the tool's channel property) and by audience, where those properties exist. For each group show: entered, reached next, conversion, and its share of the cohort now and in the prior period. If a lower-converting group grew its share, state both numbers. Do not assign a cause.

## Gaps to list

Stages with no event, events with zero count, cohorts too young to count, and identity problems that double count (visits counted before and after signup as two people).

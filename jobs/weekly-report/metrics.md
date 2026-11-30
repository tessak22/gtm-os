# Metric definitions and how to get them

Part of the `weekly-report` job. Open when reading the scorecard or querying a connector.

## The Five Key Numbers

| Number | What it counts | Notes |
|---|---|---|
| New developers from new accounts | Developers who used the product for the first time this week, at accounts that had no developer before | Acquisition. Keep it apart from new developers inside existing accounts |
| Average product usage per developer | The product's meaningful action (calls, runs, sessions) divided by active developers this week | Adoption depth. State the action used |
| Developers running in production | Developers or accounts past the product's production line (a production key, traffic over a floor) | Success. State the definition used |
| Developers from mid-market to enterprise accounts | Active developers at companies above the size line the person sets | Revenue potential. State the size line |
| Total developers in the community | Members across the community channels the person counts | Audience size. Context, not a goal |

## The journey

One milestone per stage, in this order: Discovery, First Impression, Onboarding Setup, First Value, Adoption, Expansion, Advocacy. The milestone events come from the product's tracking plan (the tracking-plan skill), else the defaults in `skills/job-conventions/journey.md`. The scorecard's Milestone event column says which event each row counts.

**Conversion between stages.** Show six conversions, each stage to the next.

- From a connector (cohort): of the developers who reached a stage in a cohort week, the share who reached the next stage within 28 days. Only cohorts that have had the full 28 days count. Use the method in `skills/journey-metrics/method.md`.
- From the manual scorecard (weekly flow): next stage count divided by this stage count, same week. Label it "weekly flow".
- Under 30 in the denominator: show the numbers with "n under 30" and leave it out of the anomaly check.
- Discovery counts visits, not people; label its conversion "per visit".

## Time to value

Median and 75th percentile from the First Impression milestone (signup) to the First Value milestone, in hours, over developers who reached both. From the scorecard, take the two rows as written. Show the newest journey-audit walked time beside it, labeled "walked", never averaged in.

## Connector queries

One bounded aggregate query per number: counts or medians for the window, never raw rows. Exclude internal and test accounts when the connector allows it, and say how. When a connector cannot answer a number, it is unavailable from that source; fall back to the scorecard.

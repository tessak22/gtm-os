---
name: strategy
description: "Strategy and targets for one product by company stage (pre-launch, early, growth, scale): pick the stage with the person, choose the few measures that matter at that stage from the Five Key Numbers and the seven journey stages, record a baseline from the latest reports, and write the person's own 30, 90, and 365-day targets and the bets behind them to profile/<product>/strategy.md (or a Quiver artifact). weekly-report and leadership-report read it to compare numbers with targets. Use for 'set our targets', 'what should we focus on at our stage', 'write our DevRel strategy', 'update our goals', or 'we just launched, what changes'."
---

# Strategy and targets by company stage

A strategy file says what stage the company is in, which numbers matter at that stage, what the person wants them to be in 30, 90, and 365 days, and which bets should move them. The weekly and leadership reports compare their numbers with it.

## Inputs

- `product`: one of the products in `os.conf` (ask if there is more than one).
- The company stage, if the person already knows it. Otherwise pick it together with the questions in [stages.md](stages.md).

## Steps

0. **Context:** `system/store context <product>`. Stop and pass the message on if it exits 3 or 4.
1. **Stage.** Agree on one stage: pre-launch, early, growth, or scale.
2. **Measures.** Pick three to six measures for that stage from [stages.md](stages.md).
3. **Baselines.** Read the newest `weekly-report` and `journey-audit` reports through the store (`system/store prior-report <product> <job>`) and take each measure's current value with its source.
4. **Targets and bets.** Ask the person for each target and the bet behind it. Write them in the format in [strategy-format.md](strategy-format.md).
5. **Save.** Files mode: replace the whole of `profile/<product>/strategy.md` with the format, without the `<!-- fill me in -->` line (the reports treat a file that still has it as unwritten). Quiver mode: `save_artifact` titled `Strategy and Targets` (update it on a rerun), tagged `strategy` and the product.

## Rules, and why

1. **Targets are the person's numbers.** Suggest which measures to set, never the target values. When they ask for a number, show the baseline and the trend and let them choose. Why: a target the agent made up gets reported against as if someone committed to it.
2. **One stage at a time.** If the company sits between two, pick the earlier one. Why: the earlier stage's problems are usually still open, and the reports judge progress against one set of measures.
3. **Three to six measures.** Why: more than six spreads attention; the reports already show every number, the strategy names the few that decide.
4. **Every measure maps to a Five Key Number or a journey stage, with the same names the reports use.** Why: the reports match targets to their rows by name; a measure with its own name never gets compared.
5. **Every target names its period (30, 90, or 365 days from the date written).** Why: the monthly report compares 30-day targets, the quarterly report 90-day ones; a target with no period cannot be judged.
6. **A baseline is a number with a source, or "unavailable".** Never zero for missing. Why: a zero baseline makes any target look like growth.
7. **Each bet says what the team will do and which measure it should move.** Why: the leadership report leads with bets; a bet with no measure cannot show a result.
8. **Keep the stage honest.** When the numbers no longer fit the stage (for example most new developers now come from mid-market accounts), say so and offer to move to the next stage. Why: targets for the wrong stage reward the wrong work.
9. **No em dashes, no slogans, no claims the sources do not state.** Why: the file is read into reports that go to leadership.

## Which note to open for which task

| Task | Open |
|---|---|
| Choosing the stage and the measures for it | [stages.md](stages.md) |
| The file layout the reports read (targets table, bets) | [strategy-format.md](strategy-format.md) |

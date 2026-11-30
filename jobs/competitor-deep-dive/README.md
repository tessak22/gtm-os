# competitor-deep-dive

Once a month, a hands-on teardown of one competitor, the next in rotation. It uses the `competitor-teardown` skill: public pages only, nine scored categories, and each of the seven journey stages (Discovery, First Impression, Onboarding Setup, First Value, Adoption, Expansion, Advocacy) timed. It then puts their time for each stage beside yours from your newest `journey-audit` report, so you can see which stage the gap is in.

- **Schedule:** `weekly 1 09:05`: every Monday, but it only runs in the first-Monday week of the month. Other Mondays print one line and start no session. Off by default; add `competitor-deep-dive` to `ENABLED_JOBS` in `os.conf`.
- **Run by hand:** `DEEP_DIVE_RUN_ANYWAY=1 FORCE=1 system/run-job competitor-deep-dive [product]`. Pick the competitor yourself with `DEEP_DIVE_COMPETITOR="Example Co"`.
- **Rotation:** the first competitor in your list that was never torn down, else the one torn down longest ago. Teardowns you run by hand with the skill count too.
- **Reads:** your competitor list (`profile/<product>/competitors.md`, or Quiver), earlier teardowns, your newest journey audit, and the competitors' public pages.
- **Writes:** one teardown through the store, titled `Competitor Teardown: <Competitor> <date>`.

## What it never does

It never signs up with your identity, pays, accepts terms, uses a competitor key, or runs a competitor's code. Where public pages end, the stage reads "not walked" and the report says what the sign-up asks for. It never changes your competitor list or positioning; those become decisions.

## Needs

- Competitors in `profile/<product>/competitors.md` (or in Quiver).
- `journey-audit` turned on, for the comparison. Without it, your column shows the default benchmarks.
- Optional, in `os.conf`:

```
DEEP_DIVE_DOMAINS="docs.example-rival.dev"   # extra competitor hosts web fetch may read; links in competitors.md are added
MAX_BUDGET_competitor_deep_dive="4.00"        # a teardown reads many pages
```

## Sample decision

```
- D1 | my-product | competitor-deep-dive | Add a task to review the Northwind Edge teardown and its stage-by-stage gaps? | recommend: yes | evidence: https://northwind.example/pricing | artifact: outputs/reports/2026/12/competitor-deep-dive-my-product-2026-12-07.md
```

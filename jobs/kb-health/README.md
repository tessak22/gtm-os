# kb-health

Every Monday, checks your knowledge base, memory, and operating rules: files inbox items, flags notes past their review date, finds contradictions with your product context, logs repeated job failures to `knowledge/friction.md`, checks `AGENTS.md` size, and finds memory notes that conflict or are missing from the index. It proposes; you approve each fix in `/morning`.

## Schedule

`weekly 1 09:20` (Mondays).

## What it needs

Nothing. It reads `knowledge/`, `memory/`, `AGENTS.md`, your product context through the store, and the decision day files in `state/decisions/`.

The instructions live in the shared skill `skills/kb-health/SKILL.md`, so you can also run the check by hand in a session. This folder holds the schedule, the mechanical checks in `job.sh` (`PRE`), and the expectations the output checks use.

With more than one product, the shared checks run once (for the first product in `PRODUCTS`) and the context check runs for each product.

## Output

One `Knowledge health check` report saved through the store, and up to 5 decisions:

```
- D1 | my-product | kb-health | File these 4 inbox items as listed in fixes 1 to 4 of the report? | recommend: yes | evidence: outputs/reports/2026/11/kb-health-my-product-2026-11-30.md | artifact: outputs/reports/2026/11/kb-health-my-product-2026-11-30.md
```

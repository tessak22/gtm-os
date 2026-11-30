---
name: kb-health-job
description: "Scheduled wrapper for the weekly knowledge health check. The instructions live in the shared skill at skills/kb-health/SKILL.md; this file only points there and lists what the scheduled run adds. Use the kb-health skill directly for interactive runs."
---

# kb-health (scheduled run)

The checks, report, and Decisions format live in the shared skill: load `job-conventions`, then follow `skills/kb-health/SKILL.md` exactly. Why: one set of instructions for scheduled and interactive runs keeps the two from drifting apart.

What the scheduled run adds:

- The mechanical checks already ran in the job's `PRE` (AGENTS.md size, inbox items, notes past `review_by` or missing front matter, memory index, repeated failure items from the last 14 days of decision day files). Use those facts; do not re-run them. Why: the script already gathered them the same way every week; re-running wastes the session and can disagree with the facts.
- The facts say whether this product runs the shared checks (the first product in `PRODUCTS`) or only the context check. Why: the shared homes would otherwise be checked and reported once per product.
- Allowed writes: saving the report through the store, and appending to `knowledge/friction.md`. Everything else is a proposal in the Decisions block. Why: the friction log only grows, so appending is safe; any other edit changes what every job reads and needs the person's yes.
- Any proposed change to a job, a skill, or `AGENTS.md` lands only after `system/review` and the output checks pass and the person says yes in `/morning` (two keys). Why: these files steer every run, so they need both an independent check and the person's agreement.

## Which note to open for which task

| Task | Open |
|---|---|
| Checking your report before you finish | [expectations.md](expectations.md) |

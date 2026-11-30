---
name: kb-health-job
description: "Scheduled wrapper for the weekly knowledge health check. The instructions live in the shared skill at skills/kb-health/SKILL.md; this file only points there and lists what the scheduled run adds. Use the kb-health skill directly for interactive runs."
---

# kb-health (scheduled run)

The checks, report, and Decisions format live in the shared skill: load `job-conventions`, then follow `skills/kb-health/SKILL.md` exactly.

What the scheduled run adds:

- The mechanical checks already ran in the job's `PRE` (AGENTS.md size, inbox items, notes past `review_by` or missing front matter, memory index, repeated failure items from the last 14 days of decision day files). Use those facts; do not re-run them.
- The facts say whether this product runs the shared checks (the first product in `PRODUCTS`) or only the context check.
- Allowed writes: saving the report through the store, and appending to `knowledge/friction.md`. Everything else is a proposal in the Decisions block.
- Any proposed change to a job, a skill, or `AGENTS.md` lands only after `system/review` and the output checks pass and the person says yes in `/morning` (two keys).

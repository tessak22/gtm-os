---
name: os-health
description: "Weekly self-maintenance check of the OS machinery (kb-health covers knowledge): doctor results, scheduled jobs that failed or produced nothing, output-check failures trending up after a job changed, decision-queue noise per job, and secrets enabled jobs need. Proposes fixes as decisions; any change to a job or skill lands only after the person says yes and system/gate (review plus evals) passes (two keys). Saves an OS Health report through the store. Runs Mondays from jobs/os-health/job.sh; also use for 'run os-health', 'is the OS healthy', 'why does this job keep failing'."
---

# OS health

Weekly check that the OS still works. `kb-health` owns knowledge homes (notes, memory, inbox, `AGENTS.md`); this skill owns the machinery: jobs, the runner, checks, the decision queue, connectors, and secrets. Load `job-conventions` for the store and the Decisions format.

Each run gathers facts (doctor, runs, failures, check trends, decision-queue noise, secrets, cost), judges them, saves one `OS Health YYYY-MM-DD` report, and proposes fixes as decisions.

## Rules, and why

1. **Propose, don't apply.** Never edit `jobs/`, `skills/`, `system/`, `AGENTS.md`, or `os.conf`. Why: a broken job or runner can take down every scheduled run; changes wait for the person and the gate.
2. **Never merge, push, post, or send.** Why: drafts, not actions (`AGENTS.md`); this job only reports.
3. **Scheduled runs use the facts from the job's `PRE`; interactive runs run `system/doctor` and read the same sources.** Why: the `PRE` script gathers the same facts the same way every week, so the session judges instead of re-collecting.
4. **Never show a secret value; report only whether `system/secret` can read each handle.** Why: a secret printed in a report or log is a leaked secret.
5. **A silent job is fine unless it has been silent for 4 or more weeks.** Why: the silent rule is working as designed; only a long silence suggests the threshold or the job is wrong.
6. **Every proposed edit quotes the current text and the proposed text.** Why: the person approves the exact change, and the gate checks the exact change.
7. **The report is internal only: no customer or user names, and short (aim for under 4,000 characters).** Why: it is read in the morning alongside other reports, and it may quote logs that name people.
8. **Facts only. No framing.** Why: the report is a work list; framing makes it harder to see what to fix.
9. **On the Decisions lines, product is `system` and skill is `os-health`; omit the block when nothing merits a decision.** Why: the OS is not a product, and an empty block only adds noise to the queue.

## Two keys for changes to the OS

A proposed change to a job, a skill, `system/`, or `AGENTS.md` is a decision, never an edit. It lands only when both keys turn. Why: the person decides whether the change is wanted, and the gate catches a change that would break the job; either one alone misses half the risk.

1. The person says yes in `/morning`.
2. Then, and only then, the morning skill makes the edit and runs `system/gate <job-or-skill>` (an independent review plus the job's evals). It keeps the change only if the gate passes. If it fails, it reverts the edit and marks the item failed with the finding.

Say this in the question so the person knows what a yes does. Why: a yes should never surprise the person with what it sets off.

## Which note to open for which task

| Task | Open |
|---|---|
| Step 1: the fact sections and where each comes from | [facts.md](facts.md) |
| Step 2: judging each kind of finding and what to propose | [judge.md](judge.md) |
| Step 3: the report body and the Decisions block, with examples | [report.md](report.md) |
| Checking your report before you finish | [expectations.md](expectations.md) |

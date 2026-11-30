# os-health

Every Monday, checks the OS itself: what `system/doctor` flags, which jobs failed and why, which jobs started failing their output checks after they changed, which jobs raise decisions you keep skipping, and which secrets an enabled job needs but cannot read. It proposes fixes; you approve each in `/morning`.

## Schedule

`weekly 1 09:30` (Mondays). It checks the whole OS, so it runs once, with the first product in `PRODUCTS`. Other products print one line and start no session.

## What it needs

Nothing. It reads `system/doctor`, run records from memory, the decision day files in `state/decisions/`, and the `NEEDS_SECRETS` lines of enabled jobs. It keeps a fingerprint of each job folder in `state/os-health/job-hashes.tsv` (written after each successful run) to spot jobs that changed since last week.

## Two keys

os-health never edits a job, a skill, or anything in `system/`. A proposed change is a decision. On your yes, `/morning` makes the edit, then runs `system/review` and the output checks, and keeps the change only if both pass.

## Output

One `OS Health` report saved through the store, and decisions such as:

```
- D1 | system | os-health | Turn off the sponsorships job (5 of 6 decisions skipped in 4 weeks)? | recommend: yes | evidence: state/decisions/2026-11-27.md | artifact: outputs/reports/2026/11/os-health-my-product-2026-11-30.md
```

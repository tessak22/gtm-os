---
name: os-health
description: "Weekly self-maintenance check of the OS machinery (kb-health covers knowledge): doctor results, scheduled jobs that failed or produced nothing, output-check failures trending up after a job changed, decision-queue noise per job, and secrets enabled jobs need. Proposes fixes as decisions; any change to a job or skill lands only after the person says yes and system/gate (review plus evals) passes (two keys). Saves an OS Health report through the store. Runs Mondays from jobs/os-health/job.sh; also use for 'run os-health', 'is the OS healthy', 'why does this job keep failing'."
---

# OS health

Weekly check that the OS still works. `kb-health` owns knowledge homes (notes, memory, inbox, `AGENTS.md`); this skill owns the machinery: jobs, the runner, checks, the decision queue, connectors, and secrets. Load `job-conventions` for the store and the Decisions format.

**Propose, don't apply.** Never edit `jobs/`, `skills/`, `system/`, `AGENTS.md`, or `os.conf`. Never merge, push, post, or send.

## Step 1: Facts

Scheduled runs get the facts from the job's `PRE`. Interactive runs: run `system/doctor` and read the same sources yourself. The sections:

1. **Doctor.** Every `fix` and `warn` line from `system/doctor`: missing tools, an invalid `os.conf`, profile files not filled in, a Quiver token missing or rejected, schedules out of step with `ENABLED_JOBS`, skill links stale, a heavy schedule.
2. **Runs.** Recent run records from memory (`system/memory recent --kind run`): job, product, exit, decision count, log path.
3. **Failure items.** Failure decisions (skill `system`) and output-check failures (skill `checks`) in the last 14 days of decision day files, counted by job and reason.
4. **Check-failure trend.** Per job, output-check failures in the last 7 days against the 7 before. `UP` means more failures this week; `CHANGED` means the job folder changed since the last os-health run.
5. **Decision queue.** Per job over 28 days: items raised, done, skipped, failed, open. `NOISE` means 3 or more raised and more than half skipped.
6. **Secrets.** Each handle an enabled job names in `NEEDS_SECRETS`, and whether `system/secret` can read it (`MISSING` lines). Values are never shown.
7. **Cost and duration.** `system/runs summary --days 7`: per job, runs, failures, failure rate, cost, average duration, and checks failed; the same numbers for the 7 days before; total spend; the slowest and most expensive runs; and, when `MONTHLY_BUDGET` is set in `os.conf`, the 30-day spend against it (`OVER BUDGET`).

## Step 2: Judge

- **Doctor.** One line per `fix`, with the plain-English next step doctor gave. Group `warn` lines.
- **Failed jobs.** For each job that failed or exited non-zero, read its latest log (the run record's log path, or `state/logs/<job>.log`) and name the likely cause in one line: auth or token, a tool not allowed, an empty source, quiet hours, timeout, a profile file not filled in.
- **Silent jobs.** A job whose recent runs saved nothing because of its silent rule is fine unless it has been silent for 4 or more weeks; then propose a lower threshold or turning it off.
- **Got worse after a change.** A job marked both `UP` and `CHANGED` most likely got worse because of the change. Read the failure items and the job's `expectations.md`, and propose one specific edit to the job's `SKILL.md`, `job.sh`, or `expectations.md` that would stop the failure. Quote the current text and the proposed text.
- **Repeated check failures** (3 or more in the week for one job and rule): propose the fix: skill wording, or a correction to a `Never:` line that catches good output by mistake.
- **Noise.** For each `NOISE` job, read a few of its skipped items and propose one change: turn the job off, raise its threshold, or change what it recommends.
- **Secrets.** Each `MISSING` handle becomes a decision to set it before the job's next run.
- **Cost or failures jumped.** Flag a job whose cost rose 50% or more week over week (and by at least $1), or whose failure rate rose 20 points or more. Run `system/runs show <job>` for its last run's tool calls and trace, name the likely cause in one line (more turns, a tool called far more often, a model change, a job change), and propose one fix: a narrower prompt, a cheaper model (`MODEL_<job>`), or a lower spend limit (`MAX_BUDGET_<job>`).
- **Evals got worse.** A job marked `WORSE` in section 8 fails more eval cases than before its last change. Name the cases that now fail (`system/gate <job>` prints the log path) and propose undoing or fixing the change.
- **Unused skills.** Each `UNUSED` skill in section 9: propose archiving it (moving it out of `skills/`), unless the person named it as one they keep for rare tasks. Removing what nobody uses keeps every session's skill list short.
- **Script candidates.** A job marked `REPEATS` in section 10 makes the same mechanical calls every run. Read its last trace (`system/runs show <job>`), and if the calls gather the same kind of facts each time, propose moving them into the job's `PRE` step as a script: cheaper, faster, and the same every run. Quote which calls would move.
- **Over the monthly budget.** When section 7 says `OVER BUDGET`, raise one decision naming the three most expensive jobs this month and one change for each (turn it off, run it less often, or a cheaper model).

## Two keys for changes to the OS

A proposed change to a job, a skill, `system/`, or `AGENTS.md` is a decision, never an edit. It lands only when both keys turn:

1. The person says yes in `/morning`.
2. Then, and only then, the morning skill makes the edit and runs `system/gate <job-or-skill>` (an independent review plus the job's evals). It keeps the change only if the gate passes. If it fails, it reverts the edit and marks the item failed with the finding.

Say this in the question so the person knows what a yes does.

## Step 3: Report

Save one report through the store per `job-conventions` (job `os-health`), title `OS Health YYYY-MM-DD`. A same-day rerun replaces it. Internal only: no customer or user names. Short (aim for under 4,000 characters):

- **First line:** the count of issues and the single most important one, or `All checks clean.`
- **Doctor:** fix lines with their next steps.
- **Jobs:** one line per flagged job with the cause.
- **Got worse after a change:** each `UP` and `CHANGED` job, the failures, and the proposed edit (current text, proposed text).
- **Decision queue:** the rows for flagged jobs, and the proposal for each.
- **Secrets:** missing handles and the job that needs each.
- **Cost:** total spend this week against last week, each flagged jump with its cause, and the monthly budget line when one is set.
- **Clean checks:** one line naming the checks that found nothing.

Facts only. No framing.

## Decisions

End the report and the session output with the `job-conventions` block, most important first. Product is `system`, skill is `os-health`. `evidence` is the log file, day file, or doctor line the item is about; `artifact` is the report.

```
## Decisions
- D1 | system | os-health | Rerun rival-intel after fixing the expired token (FORCE=1 system/run-job rival-intel)? | recommend: yes | evidence: state/logs/rival-intel.log | artifact: <saved report path or URL>
- D2 | system | os-health | Apply the proposed edit to jobs/weekly-report/SKILL.md (fix 2 in the report), kept only if system/gate passes? | recommend: yes | evidence: <day file with the check failures> | artifact: <saved report path or URL>
- D3 | system | os-health | Turn off the sponsorships job (5 of 6 decisions skipped in 4 weeks)? | recommend: yes | evidence: <day file> | artifact: <saved report path or URL>
```

Omit the block when nothing merits a decision.

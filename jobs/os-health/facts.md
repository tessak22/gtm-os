# Step 1: Facts

Scheduled runs get the facts from the job's `PRE`. Interactive runs: run `system/doctor` and read the same sources yourself. The sections:

1. **Doctor.** Every `fix` and `warn` line from `system/doctor`: missing tools, an invalid `os.conf`, profile files not filled in, a Quiver API key missing or rejected, schedules out of step with `ENABLED_JOBS`, skill links stale, a heavy schedule.
2. **Runs.** Recent run records from memory (`system/memory recent --kind run`): job, product, exit, decision count, log path.
3. **Failure items.** Failure decisions (skill `system`) and output-check failures (skill `checks`) in the last 14 days of decision day files, counted by job and reason.
4. **Check-failure trend.** Per job, output-check failures in the last 7 days against the 7 before. `UP` means more failures this week; `CHANGED` means the job folder changed since the last os-health run.
5. **Decision queue.** Per job over 28 days: items raised, done, skipped, failed, open. `NOISE` means 3 or more raised and more than half skipped.
6. **Secrets.** Each handle an enabled job names in `NEEDS_SECRETS`, and whether `system/secret` can read it (`MISSING` lines). Values are never shown.
7. **Cost and duration.** `system/runs summary --days 7`: per job, runs, failures, failure rate, cost, average duration, and checks failed; the same numbers for the 7 days before; total spend; the slowest and most expensive runs; and, when `MONTHLY_BUDGET` is set in `os.conf`, the 30-day spend against it (`OVER BUDGET`).

8. **Evals.** From `state/evals.jsonl`: each job's latest gate result, and its result before the job's last change. `WORSE` means more eval cases fail since the change.
9. **Skill use.** From `state/skill-usage.tsv` (written by the skill-used hook): skills under `skills/` with no use in 60 days (`UNUSED`). Judged only once the log covers 30 days.
10. **Tool calls per run.** Average calls by tool over each job's last 4 recorded runs. `REPEATS` means the same mechanical calls (5 or more of one tool) every run: a candidate for moving into the job's `PRE` script.

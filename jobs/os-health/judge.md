# Step 2: Judge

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


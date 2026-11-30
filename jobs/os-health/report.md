# Step 3: Report and Decisions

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

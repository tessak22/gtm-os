# Failed jobs first

An open item whose skill field is `system` is a failed job. Handle these before showing anything else.

1. Read its log: the `evidence` path, or the newest file in `state/runs/<job>/` or `state/logs/<job>.log`. Take the job and product from the question.
2. Count today's reruns: lines in the day file for that job whose result contains `rerun started`.
   - Fewer than 2: fix the cause. Common fixes: a missing profile file (offer to fill it in with the person), a store or connector problem (`system/doctor` names the fix), a bug in a job or skill (make the fix, then pass the gate: see [gate.md](gate.md); if the gate fails, undo the fix and treat the item as one the person must see, under Other, with the gate line). Then run `system/decisions approve <n>`, `system/decisions mark <n> done "fixed: <one line>; rerun started"`, and start `FORCE=1 system/run-job <job> <product>` in the background. A run can take up to an hour; do not wait for it. When it finishes during the session, run `system/decisions assemble` again and show any new items.
   - Already 2: do not rerun. Run `system/decisions mark <n> failed "<log path>"` and say so in one line under Other.
3. The person sees a failed job in only two cases: the fix needs something only they can do (sign in to a tool, type a secret in the Terminal app, renew a subscription), or it failed again after two reruns. For the first case leave it `open` and put it under Other with the exact step, for example: "Run `system/secret set quiver-acme` in the Terminal app, then I rerun rival-intel."

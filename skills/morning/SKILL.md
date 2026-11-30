---
name: morning
description: "The morning decision queue: assemble the yes/no decisions that scheduled jobs left overnight, fix and rerun failed jobs first, show the rest numbered and grouped by who acts (You post, I do, Other) with open tasks after them, take plain-language answers ('yes to 1 and 3, skip 2'), record approvals before acting, carry out each yes as a task, a printed draft, or a proposed profile edit, and mark each item done, skipped, or failed. Never posts, publishes, sends, spends, or merges. Use for '/morning', 'what needs me', 'morning decisions', or 'run the queue'."
---

# Morning

The person's daily check-in. Runs in any Claude Code session in this repo, by hand or from a scheduled thread. `AGENTS.md` applies in full: drafts, not actions. Load `job-conventions` before acting on a job's decision.

## The run, in order

1. **Assemble:** `system/quiver-feedback pending --queue`, then `system/decisions assemble`, then read today's day file.
2. **Failed jobs first:** fix and rerun them (at most 2 reruns a day) before showing anything else.
3. **Show the queue:** open items grouped You post, I do, Other, then "Your open tasks". Then wait.
4. **Read the answers** in plain language.
5. **Record, then act:** `system/decisions approve <n> <n> ...` for every yes, then `system/decisions approved <n>` before each action.
6. **Mark each item** done, skipped, or failed.
7. **Close** with one line per answered item and the count still open.

## Rules, and why

1. **Never edit the day file by hand;** `system/decisions` changes it. Why: code parses that file, and a hand edit can break the format or fake an approval.
2. **Do not act on any item before the person answers.** An item they do not mention stays `open`. Why: the queue exists so the person decides; silence is not a yes.
3. **If an answer is unclear, ask once, briefly. Do not guess.** Why: acting on the wrong number does work nobody asked for.
4. **Record every yes with `system/decisions approve` before acting, and run `system/decisions approved <n>` before each action.** If it exits non-zero, do not act, mark it `failed "not approved"`, and tell the person. Why: the record is the proof the person said yes, and the check catches items that changed after the answer.
5. **Each yes becomes a task, a printed draft, or a proposed edit.** Never post, publish, send, schedule, spend, or merge. The one exception: a yes to a `quiver-feedback` item files that GitHub issue. Why: GTM OS drafts and proposes; public actions stay with the person, who can see things the agent cannot.
6. **Never contact anyone.** Why: outreach speaks for the person and cannot be taken back.
7. **Never read a secret.** Why: anything the session reads can end up in a log, a report, or a prompt.
8. **Never `apply_context_update`;** propose context changes. Why: product context feeds every job, so the person approves each change in Quiver.
9. **At most 2 reruns of a failed job per day,** and show the person a failed job only when the fix needs them or it failed after two reruns. Why: a job that keeps failing needs a real fix, not more runs, and routine fixes should not cost the person attention.
10. **Every change to a job or skill passes `system/gate <job-or-skill>`.** If any gate fails, undo the whole change, and never edit an eval case to make a gate pass. Why: the gate is the second key; a change that fails review or its evals can break a job that runs unattended.
11. **Corrections become tests:** when the person says no with a reason or corrects a draft, offer once to save it as `jobs/<job>/evals/case-<next number>.md`, and do nothing without a yes. Why: a saved case keeps the same mistake from coming back, but the person decides what becomes a test.

## Which note to open for which task

| Task | Open |
|---|---|
| Assembling the queue, the day file line format, showing the groups and open tasks, reading answers | [queue.md](queue.md) |
| Handling a failed job (skill field `system`) | [failed-jobs.md](failed-jobs.md) |
| Recording approvals, what each yes means per source skill, marking items, closing | [actions.md](actions.md) |
| Making any change to a job or skill (backup, gate, undo) | [gate.md](gate.md) |
| Saving a correction as a regression case | [corrections.md](corrections.md) |

---
name: morning
description: "The morning decision queue: assemble the yes/no decisions that scheduled jobs left overnight, fix and rerun failed jobs first, show the rest numbered and grouped by who acts (You post, I do, Other) with open tasks after them, take plain-language answers ('yes to 1 and 3, skip 2'), record approvals before acting, carry out each yes as a task, a printed draft, or a proposed profile edit, and mark each item done, skipped, or failed. Never posts, publishes, sends, spends, or merges. Use for '/morning', 'what needs me', 'morning decisions', or 'run the queue'."
---

# Morning

The person's daily check-in. Runs in any Claude Code session in this repo, by hand or from a scheduled thread. `AGENTS.md` applies in full: drafts, not actions. Load `job-conventions` before acting on a job's decision.

## 1. Assemble

First run `system/quiver-feedback pending --queue`. It adds a "File this Quiver issue: <title>?" decision for each new section in `knowledge/quiver-feedback.md` when `QUIVER_FEEDBACK` is `ask`, and does nothing otherwise.

Then run `system/decisions assemble`. If it prints `Nothing needs you`, say that in one line, show "Your open tasks" (step 3) if there are any, and stop.

Otherwise read today's day file, `state/decisions/<YYYY-MM-DD>.md` (local date). Each `## <product>` heading groups that product's items. Each item line is:

```
- <n> | <status> | <skill> | <question> | recommend: yes|no | evidence: <url> | artifact: <url-or-path>[ | result: <note>]
```

Status is `open`, `done`, `skipped`, or `failed`. Only `open` items need an answer. Never edit the day file by hand: `system/decisions` changes it.

## 2. Failed jobs first

An open item whose skill field is `system` is a failed job. Handle these before showing anything else.

1. Read its log: the `evidence` path, or the newest file in `state/runs/<job>/` or `state/logs/<job>.log`. Take the job and product from the question.
2. Count today's reruns: lines in the day file for that job whose result contains `rerun started`.
   - Fewer than 2: fix the cause. Common fixes: a missing profile file (offer to fill it in with the person), a store or connector problem (`system/doctor` names the fix), a bug in a job or skill (make the fix, then pass the gate: see "Changes to jobs and skills" below; if the gate fails, undo the fix and treat the item as one the person must see, under Other, with the gate line). Then run `system/decisions approve <n>`, `system/decisions mark <n> done "fixed: <one line>; rerun started"`, and start `FORCE=1 system/run-job <job> <product>` in the background. A run can take up to an hour; do not wait for it. When it finishes during the session, run `system/decisions assemble` again and show any new items.
   - Already 2: do not rerun. Run `system/decisions mark <n> failed "<log path>"` and say so in one line under Other.
3. The person sees a failed job in only two cases: the fix needs something only they can do (sign in to a tool, type a secret in the Terminal app, renew a subscription), or it failed again after two reruns. For the first case leave it `open` and put it under Other with the exact step, for example: "Run `system/secret set quiver-acme` in the Terminal app, then I rerun rival-intel."

## 3. Show the queue

Show the open items as a short list grouped by who acts, not the raw lines. Keep each item's number so "yes to 3" works. One line per item: the number, the question in plain words, `(recommend no)` only when the recommendation is no, and at most one link. Leave out empty groups. When `os.conf` lists more than one product, put a `### <product>` heading above each product's groups.

- **You post:** drafts the person posts or sends themselves (`community-signals`, `social-pipeline`, `content-recycle`, `leadership-report`).
- **I do:** tasks and changes the agent carries out on a yes (`rival-intel`, `prospect-scan`, `event-brief`, `sponsorships`, `weekly-report`, `kb-health`, `os-health`, `competitor-watch`, `checks`, `quiver-feedback`, and any job added later that files tasks).
- **Other:** everything else, including failed jobs that need the person.

**Your open tasks.** After the decisions, run `system/store tasks <product>` for each product and show open tasks: overdue first, then due this week. One line each: title and due date. At most 10, then `and <N> more`. No numbers: these are not decisions. Leave the section out when there are none.

Then wait. Do not act on any item before the person answers.

## 4. Read the answers

The person answers in plain language:

- "yes", "approve", "do it" = carry out the item.
- "skip", "no", "not now" = mark it skipped.
- "all as recommended" = yes where `recommend: yes`, skip where `recommend: no`.
- "yes to everything except 4" = yes to every open item but 4; 4 stays open.
- An item they do not mention stays `open`.

If an answer is unclear (an unknown number, or "yes" while several items are open), ask once, briefly. Do not guess.

## 5. Record, then act

**Before acting on any item**, record every yes in one call:

```
system/decisions approve <n> <n> ...
```

It refuses a number that is not open (exit 2). Tell the person and drop that number.

Then mark every skip: `system/decisions mark <n> skipped`.

Work through the yes items in number order. **Before each action, run `system/decisions approved <n>`.** If it exits non-zero, the item changed or was not approved: do not act, mark it `failed "not approved"`, and tell the person.

Each yes becomes one of three things, never a public action:

| Source skill | A yes means | How |
|---|---|---|
| `community-signals`, `social-pipeline`, `content-recycle` | The draft is ready to post | Read the draft from the report (`artifact`). Print it as plain text, not a quote block, with the thread or channel URL above it. The person posts it themselves. |
| `leadership-report` | The summary is ready to send | Print the summary as plain text for the person to send. |
| `rival-intel`, `prospect-scan`, `event-brief`, `sponsorships`, `weekly-report`, `os-health` | Track the work | `system/store add-task <product> "<concrete title>" <due YYYY-MM-DD> <evidence url>`. Dated this week unless the item names a deadline. |
| Any item that proposes a positioning or profile change | Change the product context | Files mode: show the exact before and after text for `profile/<product>/<file>.md`, then make that edit. Quiver mode: `propose_context_update` with the complete value and reason, then tell the person it waits for them in Quiver. Never `apply_context_update`. |
| `kb-health` | Apply the numbered fix | Follow "Applying approved fixes" in the `kb-health` skill. |
| A change to a job, skill, `system/`, or `AGENTS.md` (from `kb-health` or `os-health`) | Make the change, with two keys | Make the edit, then follow "Changes to jobs and skills" below (for `system/` or `AGENTS.md`, run `system/review --paths <the changed files>` instead of the gate). Mark `done` with the gate line only when it passes. Otherwise undo the edit and mark `failed` with the gate line. |
| `quiver-feedback` | File the Quiver issue | `system/quiver-feedback file --only "<title>"` (the title from the question, without "File this Quiver issue: " and the "?"). Mark done with the issue URL it prints. Exit 3 means `gh` is missing or logged out: leave the item open under Other with the fix it printed. Exit 1: mark failed with the printed reason. On a skip, also run `system/quiver-feedback skip "<title>"`. |
| `checks` (an output check failed) | Fix the flagged output | Show the failures from `evidence`. Fix the flagged lines in the report. If the same rule keeps failing, add a task to fix the job. |
| `system` (a failed job shown to the person) | Rerun it | After the person did their step: `FORCE=1 system/run-job <job> <product>` in the background, then `system/decisions assemble` when it finishes. |
| Anything else | What the question says | Use what the source skill's `SKILL.md` names, within the rules below. If nothing fits, mark it `failed "no handler"` and say so. |

Rules for every action:

- Never post, publish, send, schedule, spend, or merge. Tasks, printed drafts, and proposed edits only. The one exception: a yes to a `quiver-feedback` item files that GitHub issue.
- Never contact anyone.
- Never read a secret.

### Changes to jobs and skills

Every change this session makes to a job (`jobs/<job>/`) or a skill (`skills/<skill>/`) goes through the gate before it is kept. That includes auto-fixes of failed jobs, approved `kb-health` and `os-health` fixes, and anything the person asks for in passing.

1. Before the edit, run `git status --short -- <files>`. Copy any file that already has uncommitted changes to `state/gate/backup/` so an undo restores the person's own edits too.
2. Make the edit.
3. Run `system/gate <job-or-skill>` once for each job or skill folder you touched. It runs `system/review` and, when the job has `evals/`, `system/eval`, and prints one line.
4. Every gate passed: keep the change and quote the gate line in the item's result.
5. Any gate failed: undo the whole change. Restore each changed file (`git restore -- <file>` for a file that was clean before, the backup copy otherwise) and delete files you created. Then say so in one line with the gate line and its log path. Never keep a change that failed the gate, and never edit an eval case to make a gate pass.

## 6. Mark each item

After each action, record the result:

- `system/decisions mark <n> done "<task link, file path, or 'draft printed'>"`
- `system/decisions mark <n> failed "<one-line reason>"`

### Corrections become tests

When the person says no to a decision and gives a reason ("skip 3, that event is a vendor pitch"), or corrects a draft ("never open with a question", "that fact is wrong"), offer once, in one line, to save it as a regression case: "Save this as a test for <job> so it does not come back?" Do not offer again for the same item, and do nothing without a yes.

On a yes:

1. Write `jobs/<job>/evals/case-<next number>.md` in the same format as the job's other cases: a `# <job> eval case <n>: <short description>` heading, the run facts, the context sections the run used, and the inputs that produced the item (taken from the item's report and its evidence page). Keep public URLs. Replace people's names, emails, and handles with placeholders such as "a forum user", and use `example.com` for any address.
2. Add the expectation to `jobs/<job>/evals/expected.md`: a comment line `# case-<n>: <the person's reason, in their words>`, then `case-<n>: <pairs>`, listing the decisions the run should have raised (for a no with a reason, the run's other decisions without that item; `none` if nothing should have been raised). For a draft correction, also propose a `Never:` line for `jobs/<job>/expectations.md` when the correction is a phrase the checks can catch; that line is a separate change and goes through the gate.
3. Run `system/review --paths jobs/<job>/evals` and fix any finding. Then run `system/eval <job>` once and tell the person whether the job already handles the case. The approved case is kept even when it fails today: it is the test. When it fails, offer to fix the job (a change that goes through the gate, so the fix must make the case pass), or to add a task to fix it.

## 7. Close

End with one line per answered item, `<n> done|skipped|failed: <result>`, then how many items are still open. Keep it short.

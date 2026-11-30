# Assemble, show, and read the queue

## 1. Assemble

First run `system/quiver-feedback pending --queue`. It adds a "File this Quiver issue: <title>?" decision for each new section in `knowledge/quiver-feedback.md` when `QUIVER_FEEDBACK` is `ask`, and does nothing otherwise. Each one's `evidence` is a file with the exact issue text; show it before asking (the `quiver-feedback` row in [actions.md](actions.md)).

Then run `system/decisions assemble`. If it prints `Nothing needs you`, say that in one line, show "Your open tasks" (below) if there are any, and stop.

Otherwise read today's day file, `state/decisions/<YYYY-MM-DD>.md` (local date). Each `## <product>` heading groups that product's items. Each item line is:

```
- <n> | <status> | <skill> | <question> | recommend: yes|no | evidence: <url> | artifact: <url-or-path>[ | result: <note>]
```

Status is `open`, `done`, `skipped`, or `failed`. Only `open` items need an answer. Never edit the day file by hand: `system/decisions` changes it.

Handle failed jobs (skill field `system`) before showing anything else: see [failed-jobs.md](failed-jobs.md).

## 3. Show the queue

Show the open items as a short list grouped by who acts, not the raw lines. Keep each item's number so "yes to 3" works. One line per item: the number, the question in plain words, `(recommend no)` only when the recommendation is no, and at most one link. Leave out empty groups. When `os.conf` lists more than one product, put a `### <product>` heading above each product's groups.

- **You post:** drafts the person posts or sends themselves (`community-signals`, `social-pipeline`, `content-recycle`, `leadership-report`, `feedback-loop`, `early-adopters`).
- **I do:** tasks and changes the agent carries out on a yes (`rival-intel`, `prospect-scan`, `event-brief`, `sponsorships`, `weekly-report`, `journey-audit`, `competitor-deep-dive`, `change-pipeline`, `kb-health`, `os-health`, `competitor-watch`, `checks`, `quiver-feedback`, and any job added later that files tasks).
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

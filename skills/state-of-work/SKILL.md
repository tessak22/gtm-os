---
name: state-of-work
description: "The session-start brief: what needs the person now (open decisions, overdue tasks, failed runs) and what has happened since last time (last run per job, the last session summary). Leads with what is actionable, short and scannable. Runs automatically at session start; also use for 'where am I', 'what's going on', 'catch me up', 'what needs doing', or '/status'."
---

# State of work

A short brief that leads with what needs the person, not a data dump.

## Step 1: Gather

Run `system/state-of-work` and read its output. It lists open decisions (count and the top 5), failed runs since yesterday, the last run of each enabled job, open tasks from the store, and the last session summary.

When any product uses hosted Quiver, also call `get_this_week` on that product's workspace for overdue tasks, items waiting on review, and content landing this week. If Quiver cannot be reached, say so in one line and use the script output alone. Why: a partial brief is still useful, and the person should know which part is missing.

## Step 2: Write the brief

Three short sections, in this order. Leave out a section that has nothing in it. Why: empty headings make the person scan for nothing.

- **Needs you:** open decisions (say "run `/morning`" when there are any), failed runs that need the person, overdue tasks, and anything sitting too long (a decision open for several days, a task well past due).
- **Since last time:** what the last session worked on and left open, and which jobs ran and saved a report.
- **Coming up:** tasks due this week and content landing this week.

Rules:

- A few lines per section. Each line names the item and, where there is one, the link or path. Why: the brief is for scanning, and a link lets the person act without searching.
- Facts only. If nothing needs the person, say so plainly in one line. Do not invent urgency. Why: a brief that cries wolf gets ignored on the day something does need them.
- When `os.conf` lists more than one product, tag each line with its product. Why: without the tag, a line can be read as being about the wrong product.
- Then stop and let the person decide what to work on. Why: the person sets the day's priorities; the brief informs, it does not start work.

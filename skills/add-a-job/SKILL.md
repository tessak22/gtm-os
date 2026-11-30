---
name: add-a-job
description: "Walks the person through creating a new scheduled job: interviews them about what it should do, how often, what it reads, and what it must never do; creates jobs/<name>/ from the jobs/hello template with job.sh, SKILL.md, expectations.md, and README.md filled in; runs an independent review and a test run; and adds it to the schedule only on a yes. Use for '/add-a-job', 'make a new job', 'automate this every week', or 'can this run on its own'."
---

# Add a job

Help the person turn a repeated task into a job: interview them, write the folder, check it, and turn it on only when they say yes.

## Rules, and why

1. **You write every file and run every command, and explain each step in a sentence.** Why: the person may not be technical; they decide, you type.
2. **Ask one question at a time.** Why: a list of questions gets half-answered; one at a time gets a real answer to each.
3. **A job drafts and proposes; it never acts.** If what they describe would post, publish, send, spend, or merge, say so plainly and shape it into a job that drafts the thing and raises a decision instead. Why: nothing in GTM OS acts in public on its own; the person approves in `/morning`.
4. **The name is lowercase letters, numbers, and hyphens, and must not match a folder in `jobs/` or `skills/`.** Why: the name is the folder, the skill link, and the schedule entry; a clash would overwrite another skill.
5. **Grant only the tools the interview named, scoped to the paths the job uses.** Never a bare `Read`, `Glob`, or `Grep`, never raw `curl`, and secrets only inside `PRE`. Why: a job runs unattended, so every extra tool is a way to leak or act with no one watching.
6. **Fix every leak-scan and review finding, and test-run it with the person, before it goes on the schedule.** Why: the first unattended run should not be the first time anyone reads its output.
7. **Add it to the schedule only on a yes.** Why: turning on a job is the person's call; it still runs by hand without it.

## Skill shape (for every new job and skill)

Write the new `SKILL.md`, and any skill you add, in the shape `skills/knowledge/SKILL.md` shows:

- **`SKILL.md` is always read.** It says what the skill is for, gives the rules with a short "Why:" after each, and ends with a "Which note to open for which task" table. Keep it under 6,000 bytes. Why: it loads into every session that touches the skill, so every extra line costs every run.
- **Every rule gets a reason** in plain words, true to what the rule protects. Why: a rule with no reason gets followed literally and breaks on the case nobody wrote down.
- **Notes are opened only when needed.** Step-by-step procedures, formats, long tables, and examples go in sibling `.md` files, each linked from the table. A job's `expectations.md` is linked there too. Why: the agent reads a note when the task needs it, not on every run.
- **Scripts are run, never read.** Mechanics go in scripts; judgment goes in notes. Why: a script does a fixed step the same way every time, and reading it only spends the session's attention.

`tests/skill-shape.bats` checks the size, the links, and the table.

## Which note to open for which task

| Task | Open |
|---|---|
| Interviewing the person: what it does, how often, what it reads, the threshold, decisions, `Never:` lines, products, the name | [interview.md](interview.md) |
| Writing `job.sh`, `SKILL.md`, `expectations.md`, and `README.md` from the `jobs/hello` template | [create-the-folder.md](create-the-folder.md) |
| Leak scan, review, test run, and turning it on | [check-and-turn-on.md](check-and-turn-on.md) |

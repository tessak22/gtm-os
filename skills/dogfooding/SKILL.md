---
name: dogfooding
description: "Log product friction the team hits while using its own product on real work, one section per problem in knowledge/dx-notes.md: the journey stage, the exact command or action and its output (redacted), severity, workaround, and whether it took insider knowledge. Open notes feed feedback-loop (captured as the team's voice) and journey-audit (re-walks the stage). Also plans a dogfooding week: real work, who uses what, and the logging rules. Use for 'log this friction', 'that was confusing, write it up', 'dogfood the new release', 'friction log', or 'we are using our own CLI this week, capture what breaks'."
---

# Dogfooding and DX notes

When the team uses its own product, the friction it hits is the cheapest feedback there is. This skill writes each problem down at the moment it happens, in one shared file, so the feedback loop and the journey audit pick it up.

## Two modes

- **Log** (the default): the person just hit something. Write one section in `knowledge/dx-notes.md`.
- **Plan:** before a dogfooding week. Pick the real work, the people, the persona each one plays, and the period, per [plan.md](plan.md). Save the plan through the store (`system/store save-report <product> dogfooding <file>`, or a Quiver artifact `Dogfooding Plan <date>`).

## Log steps

1. **Capture first, interpret later.** Write down the person's words, then gather what the session already holds: the command, its full output, the error text, the URL, the versions the session can read.
2. **Redact** with the list in [log-format.md](log-format.md) before anything is written.
3. **Check for the same problem.** Read the open sections (`system/dx-notes open`) and, in files mode, `outputs/feedback/<product>/`. Same cause: add the new occurrence to that section's What happened line instead of a new section.
4. **Classify:** stage, type, severity, insider knowledge, per [log-format.md](log-format.md).
5. **Write the section** at the bottom of `knowledge/dx-notes.md`. Then run `system/kb check`.

## Rules, and why

1. **One problem per section.** Several problems: several sections. Why: feedback-loop turns each section into one record, and a mixed section cannot be routed.
2. **Exact command and exact output, trimmed to the failing lines.** Never a paraphrase of an error. Why: the maintainer searches for the exact text, and a paraphrase hides the real message.
3. **Redact before writing.** Keys, tokens, passwords, cookies, emails, customer names, internal hostnames. Why: this file is in the repo, and the feedback loop may quote it in a drafted public issue.
4. **Log at the moment, never from memory a day later.** Why: small frictions vanish by evening and they add up to the real cost.
5. **Mark insider knowledge.** Yes when the workaround needed something a new developer would not know. Why: those are the docs gaps a stranger cannot get past.
6. **Real work only.** A staged exercise is a test, not dogfooding; say so. Why: staged tasks skip the messy paths real developers take.
7. **Never rerun anything that sends, deletes, charges, or touches production to reproduce it.** Write "not reproduced: <reason>". Why: logging a problem must not cause a second one.
8. **Never file an issue or contact anyone.** feedback-loop drafts the issue and the morning queue asks first. Why: drafts, not actions.
9. **Status stays `open` until the fix ships;** then `fixed YYYY-MM-DD`. Why: open sections are what the other jobs read.
10. **No em dashes.** Why: the file is read into reports that the output checks scan.

## How the notes are used

- `feedback-loop` lists open sections it has not captured, saves each as a record with the team as its voice, and drafts an issue when it passes the routing test.
- `journey-audit` re-walks a stage with an open note in its weekly delta run and links matching findings to the note.

## Which note to open for which task

| Task | Open |
|---|---|
| The section format, redaction list, severity, and insider knowledge | [log-format.md](log-format.md) |
| Planning a dogfooding week and reading the log at the end | [plan.md](plan.md) |

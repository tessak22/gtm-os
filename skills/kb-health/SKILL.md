---
name: kb-health
description: "Weekly knowledge health check: files knowledge/inbox items, flags notes past their review_by date, finds contradictions between notes and the product context (profile or Quiver), logs repeated job failures to knowledge/friction.md, checks AGENTS.md size, and finds memory notes that conflict or are missing from the index. Proposes fixes as decisions; never applies them on its own. Runs weekly as the kb-health job; also use for 'check my knowledge base', 'file the inbox', 'clean up memory', or 'find stale notes'."
---

# Knowledge health check

Keeps the knowledge base, memory, and operating rules clean and current. It runs seven checks (inbox, past review date, contradictions, repeated failures, `AGENTS.md` size, notes index, memory), saves one report, and proposes each fix as a decision.

Load `job-conventions` first. Its store, voice, and Decisions rules apply. The `knowledge` skill holds the rules this check enforces: its `map.md` says where each fact belongs, and `intake.md` says how index lines are written.

## Rules, and why

1. **Propose, don't apply.** A scheduled run saves one report and edits only `knowledge/friction.md` (a log). Every other change waits for the person's yes in `/morning`. Why: the knowledge base and memory steer every job; a wrong automatic edit spreads into every run before anyone sees it.
2. **In an interactive session, apply only the numbered fixes the person approves.** Why: a fix the person did not pick is a change they did not agree to, even when it looks obvious.
3. **Run the shared checks (1, 2, 4, 5, 6) only for the first product in `PRODUCTS`; run check 3 (contradictions with context) for every product.** The knowledge base, memory, and `AGENTS.md` are shared. Why: running shared checks once per product would repeat the same fixes in several reports and decisions.
4. **Read every home before judging anything.** Why: a contradiction or a duplicate only shows when both sides are in view.
5. **The product context wins a contradiction unless the note is newer and `verified`; then propose a context change instead.** Trust order is `verified` over `reported` over `guess`. Why: every job reads the context, so a better fact only counts once it lands there.
6. **`AGENTS.md` stays under 8,000 bytes.** Why: it loads in every session, so every byte costs every run; details belong in `docs/`.
7. **Index lines name the topic in the words someone would ask with, and leave out exact values.** Why: the line has to find the note by meaning and stay true when a number in the note changes.
8. **Facts only. No framing. Never phrase a finding as something the person missed.** Why: the report is a work list, and blame makes it harder to act on.
9. **Save the report even when nothing needs fixing, and say so in its first line; no Decisions block in that case.** Why: a saved clean report shows the check ran; an empty Decisions block would add noise to the morning queue.
10. **At most 5 decision lines, most important first, with similar fixes batched into one line.** Why: the morning queue is read in a few minutes; ten small yes/no items get skimmed or skipped.
11. **A context change goes through `propose_context_update` in Quiver mode. Never `apply_context_update`.** Why: the person approves context changes in Quiver; applying skips that review.
12. **A change to `AGENTS.md`, a job, or a skill is kept only when `system/review` is clean; otherwise undo it and report the finding.** Why: these files steer every run, so they get an independent second look before they stay.

## Which note to open for which task

| Task | Open |
|---|---|
| Step 1: what to read, and how, before judging | [gather.md](gather.md) |
| Step 2: running the seven checks | [checks.md](checks.md) |
| Step 3: the report body and the Decisions block | [report.md](report.md) |
| Applying fixes the person approved (interactive, or from `/morning`) | [apply.md](apply.md) |

## Scripts (run them; no need to read them)

- `system/kb check`: notes index and front matter facts for check 6.
- `system/memory prefs-check`: memory index facts for check 7.

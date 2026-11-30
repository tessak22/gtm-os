# Record, act, mark, and close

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
| `feedback-loop`, filing a drafted issue | The person files it | Print the drafted issue (title, body, where) from the report as plain text. After they file it, ask for the issue link and record it on every record of that theme: files mode, set `status: routed` and `work: <link>` in the front matter of `outputs/feedback/<product>/*.md`; Quiver mode, `update_research_entry` with the `product_note` line only (`feedback; status: routed; work: <link>; theme: <slug>`), never `raw_notes`. No link yet: mark done "draft printed"; the records stay `offered`. |
| `feedback-loop`, a drafted reply or follow-up | The reply is ready to post or send | Print the draft as plain text with the thread URL above it. The person posts or sends it. Then set those records to `status: closed` the same way, keeping their `work:` and `shipped:` values. |
| `feedback-loop`, sharing trends | The trends are ready to share | Print the Trends section as plain text for the person to send. |
| `change-pipeline` | Track the docs or changelog work | `system/store add-task <product> "<concrete title>" <due YYYY-MM-DD> <evidence url>`, then print the matching draft from the report as plain text. Never open a pull request. |
| `leadership-report` | The summary is ready to send | Print the summary as plain text for the person to send. The quarterly business impact report is handled the same way. |
| `early-adopters`, a check-in, case study ask, or TAB invite | The draft is ready to send | Print the draft from the drafts file named in the question (`outputs/early-adopters/<product>/drafts-<date>.md`) as plain text. The person adds the name and sends it. Then update that member's row in `outputs/early-adopters/<product>/roster.md`: Last touch to today for a check-in, Case study to `asked` for an ask, TAB to `invited` for an invite. Show the before and after row first. |
| `early-adopters`, TAB meeting prep | The agenda is ready to send | Print the TAB agenda section from the report as plain text, and add a task: `system/store add-task <product> "Schedule the <quarter> TAB meeting" <due> <report path>`. |
| `early-adopters`, roster updates | Change the roster | Show each change from the report's Roster updates section as a before and after row, then make those edits to `outputs/early-adopters/<product>/roster.md`. Never copy a name into the report or the task. |
| `rival-intel`, `prospect-scan`, `event-brief`, `sponsorships`, `weekly-report`, `journey-audit`, `competitor-deep-dive`, `os-health` | Track the work | `system/store add-task <product> "<concrete title>" <due YYYY-MM-DD> <evidence url>`. Dated this week unless the item names a deadline. |
| Any item that proposes a positioning or profile change | Change the product context | Files mode: show the exact before and after text for `profile/<product>/<file>.md`, then make that edit. Quiver mode: `propose_context_update` with the complete value and reason, then tell the person it waits for them in Quiver. Never `apply_context_update`. |
| `kb-health` | Apply the numbered fix | Follow "Applying approved fixes" in the `kb-health` skill. |
| A change to a job, skill, `system/`, or `AGENTS.md` (from `kb-health` or `os-health`) | Make the change, with two keys | Make the edit, then follow [gate.md](gate.md) (for `system/` or `AGENTS.md`, run `system/review --paths <the changed files>` instead of the gate). Mark `done` with the gate line only when it passes. Otherwise undo the edit and mark `failed` with the gate line. |
| `quiver-feedback` | File the Quiver issue on a public GitHub repo | Before asking for a yes on this item, show the person the issue text: print the file named in `evidence` (`state/quiver-feedback/<slug>.md`) as plain text. It is exactly what gets posted publicly. If the file is missing, print `system/quiver-feedback file --dry-run --only "<title>"` instead. Never ask for a yes on the title alone. On a yes: `system/quiver-feedback file --only "<title>"` (the title from the question, without "File this Quiver issue: " and the "?"). Mark done with the issue URL it prints. Exit 3 means `gh` is missing or logged out: leave the item open under Other with the fix it printed. Exit 1: mark failed with the printed reason. On a skip, also run `system/quiver-feedback skip "<title>"`. |
| `checks` (an output check failed) | Fix the flagged output | Show the failures from `evidence`. Fix the flagged lines in the report. If the same rule keeps failing, add a task to fix the job. |
| `system` (a failed job shown to the person) | Rerun it | After the person did their step: `FORCE=1 system/run-job <job> <product>` in the background, then `system/decisions assemble` when it finishes. |
| Anything else | What the question says | Use what the source skill's `SKILL.md` names, within the rules in `SKILL.md`. If nothing fits, mark it `failed "no handler"` and say so. |

## 6. Mark each item

After each action, record the result:

- `system/decisions mark <n> done "<task link, file path, or 'draft printed'>"`
- `system/decisions mark <n> failed "<one-line reason>"`

When the person said no with a reason or corrected a draft, see [corrections.md](corrections.md).

## 7. Close

End with one line per answered item, `<n> done|skipped|failed: <result>`, then how many items are still open. Keep it short.

# Map: where a fact belongs

Ask in order and stop at the first yes.

| Question | Home |
|---|---|
| Is it about the product, audience, voice, competitors, or sources? | Product context: `profile/<product>/` (files mode, as a proposed edit) or Quiver context (`propose_context_update`, never apply). |
| Is it how the person wants the agent to work? | `memory/` (one fact per file, plus a line in `memory/MEMORY.md`). |
| Is it a decision someone made and wants remembered? | `knowledge/decisions/<date>-<slug>.md`: what was decided, when, why, who. |
| Did something go wrong or cost time? | `knowledge/friction.md`, as a dated entry. |
| Does it live in an outside system (CRM, analytics, docs site)? | One pointer line in `knowledge/index.md` under "Outside systems". Never copy the data in. |
| Is it a durable business fact the jobs or the person will need again? | A note in `knowledge/` (see [intake.md](intake.md)). With Quiver on, prefer a Quiver research entry or artifact. |
| None of the above | Nowhere. Research that served one task stays in that task's report. |

Work state (tasks, reports, drafts) is not knowledge. It lives in the store: `outputs/` in files mode, Quiver when it is on.

## Folder layout

```
knowledge/
  index.md         where things live, plus one line per note (always read first)
  inbox/           raw input waiting to be filed
  decisions/       one file per decision
  friction.md      what went wrong, newest first
  <topic>.md       notes, flat; use a subfolder only when a topic passes about ten notes
```

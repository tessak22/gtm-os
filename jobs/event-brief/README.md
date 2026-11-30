# event-brief

A weekly list of events in the next 30 days and CFPs closing within 90 where your audience gathers, scored for attend, speak, or sponsor, with deadlines flagged.

- **Schedule:** `weekly 1 09:40` (Mondays)
- **Run by hand:** `system/run-job event-brief [product]`
- **Reads:** product context and open tasks from the store; the prior brief.
- **Searches:** built-in web search and fetch, max 6 calls per run (PaperCall's open CFPs plus an events listing that fits your field).
- **Writes:** one report through the store.
- **Silent:** one line and no report when nothing is new and no deadline moved.
- **Decisions:** one per P1 event or CFP that needs a call within 7 days ("Submit a CFP to X by date?", "Register for Y?").

## Needs

Your audience filled in (`profile/<product>/audience.md`, or your hosted Quiver context at QuiverGTM.dev). Name events you always care about in the context to keep them in scope. Record "attending" or "declined" as tasks so the brief treats them as settled.

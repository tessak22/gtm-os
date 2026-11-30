---
name: knowledge
description: "How the knowledge base works: where a fact belongs, how raw input gets filed, how to find a note, and how the base stays current. Use before saving, filing, or looking up anything in knowledge/, for 'save this', 'file this', 'remember this fact', 'what do we know about X', 'where does this go', or 'add a note'. The weekly kb-health job runs the upkeep part."
---

# Knowledge base

`knowledge/` holds the business facts the agent works from that are not product context: decisions, research worth keeping, how outside tools are set up, what went wrong. With hosted Quiver on (QuiverGTM.dev), Quiver is the main knowledge base and this folder holds only what Quiver does not.

## Rules, and why

1. **Raw input goes to the inbox first** (`knowledge/inbox/`, or a Quiver research entry). Why: pasted material mixes facts, opinions, and noise. Filing it later, on purpose, keeps notes clean and makes the person's review the gate.
2. **One fact, one home.** Point to a fact from anywhere else; never copy it. Why: copies drift, and two versions of a fact are worse than none.
3. **Every note has front matter** (`source`, `date`, `trust`, `review_by`). Why: an agent needs to know where a fact came from, how much to trust it, and when it may have gone stale before acting on it.
4. **Every note has one line in the index**, in the words someone would ask with, with no exact values. Why: search finds only the words a note uses. The index line finds it by meaning, and stays true when a number in the note changes.
5. **Open the note before answering from it.** Why: an index line or a search hit is a pointer, not the fact. Answers built from fragments miss the line next to the match.
6. **Product context beats a note, unless the note is newer and verified;** then propose a context change. Why: the product context is what every job reads, so a better fact has to land there to count.
7. **Preferences about how the agent works go to `memory/`, not here.** Why: memory loads every session; business facts would crowd it.
8. **Mechanics go through `system/kb`.** Why: creating front matter, index lines, and checks by hand is where mistakes happen; the script does them the same way every time.

## Which note to open for which task

| Task | Open |
|---|---|
| Deciding where a fact belongs (note, profile, Quiver, memory, nowhere) | [map.md](map.md) |
| Filing raw input or the inbox, or writing a new note | [intake.md](intake.md) |
| Looking something up | [search.md](search.md) |
| Checking the base, stale notes, contradictions (and the weekly `kb-health` job) | [upkeep.md](upkeep.md) |
| Changing how the base is organized | [structure-log.md](structure-log.md) |

## Scripts (run them; no need to read them)

- `system/kb check`: front matter, review dates, index lines, and links. Exit 1 when something needs fixing.
- `system/kb new <path> --about "..." --source "..." [--trust ...] [--review-days N]`: creates the note with front matter and adds its index line.
- `system/kb list`: the index lines. `system/kb due --days 14`: notes due for review soon.

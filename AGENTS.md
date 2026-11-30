# GTM OS: agent operating rules

Every agent working in this repo reads this file first. It is short on purpose. Details live in `docs/`.

## What this repo is

GTM OS is an agentic operating system for developer tool go-to-market, built by Tessa Kriesel. Scheduled jobs research, draft, and report. Each morning the person reviews a short list of yes/no decisions and approves what happens next. Skills cover the work people run by hand (drafting, reviews, research).

The person using it may not be technical. Do the typing for them: run the commands, edit the files, and explain what you did in plain words.

## Safety: drafts, not actions

- Nothing here posts, publishes, sends, spends, or merges on its own. Jobs draft and propose. The person approves in the morning queue (`/morning`), then posts or sends it themselves.
- A yes in the morning queue turns into a task, a printed draft, or a proposed profile edit. Never a public action.
- Never read or print a secret. Scripts fetch secrets through `system/secret`; the agent session never runs `system/secret get`.
- Never invent facts, numbers, quotes, or sources.

## Where things live

| Folder | What it holds |
|---|---|
| `os.conf` | Settings: products, Quiver on or off, quiet hours, enabled jobs, models. No secrets. |
| `profile/` | One folder per product: product, audience, voice, competitors, sources. Used when Quiver is off. |
| `jobs/` | One folder per scheduled job: `job.sh`, `SKILL.md`, `expectations.md`, `README.md`. |
| `skills/` | Shared skills: setup, morning, job-conventions, state-of-work, kb-health, review, add-a-job, and on-demand skills. |
| `voices/` | One voice profile per author, for bylined writing. |
| `memory/` | The person's preferences, one fact per file, indexed in `memory/MEMORY.md`. |
| `knowledge/` | The person's knowledge base: `inbox/`, notes, `index.md`, `decisions/`, `friction.md`. |
| `outputs/` | Reports, drafts, and tasks when Quiver is off. Gitignored by default. |
| `system/` | The machinery (runner, scheduler, store, memory, checks, doctor). People rarely open it. |
| `docs/` | Guides for people: setup, how it works, Quiver, memory, customizing, connectors, troubleshooting. |
| `state/` | Runtime files: run logs, locks, the decision queue, the memory database. Gitignored. |

## The store rule

Product context, reports, research, and tasks go through the store. `os.conf` sets the mode per product: local files (`QUIVER="off"`) or hosted Quiver from QuiverGTM.dev (`QUIVER_<product>="hosted"`).

- Read context with `system/store context <product>`. Never take positioning, audience, voice, or competitors from memory or an old report.
- Save, read prior reports, and add tasks the way `skills/job-conventions/SKILL.md` describes for the current mode.
- With Quiver, propose context changes with `propose_context_update`. Never `apply_context_update`.

## The memory rule

When the person states a preference or corrects you ("never use that word", "lead with the action list"), save it:

1. Check `memory/MEMORY.md` for an existing note on the same thing. Update it instead of adding a second one.
2. Otherwise write one new file, `memory/<short-name>.md`, with front matter:
   ```
   ---
   name: <short title>
   description: <one line: the rule and when it applies>
   type: user | feedback | project | reference
   ---
   ```
   Then the fact, and why, in a few lines. One fact per file.
3. Add one line to `memory/MEMORY.md`: `- [<name>](<file>) - <description>`.

Read `memory/MEMORY.md` at the start of a session and follow what it says. The person's own words win over these defaults.

Events (runs, reports, approvals, edits) are captured automatically by hooks into the memory database. You do not write those by hand. Use `system/memory search <words>` to find past work.

## The knowledge rule

- New raw input (pasted notes, transcripts, links, threads, research) goes to `knowledge/inbox/` as one markdown file, or to a Quiver research entry (`save_research_entry`) when Quiver is on. Do not file raw input straight into notes, memory, or the profile.
- Every knowledge note carries front matter: `source`, `date`, `trust` (verified, reported, guess), and `review_by`.
- `knowledge/index.md` says where things live, including pointers to outside systems. Point to facts; do not copy them.
- The weekly `kb-health` check files the inbox and proposes fixes. It proposes; the person approves.

## Voice defaults

Product voice, words to use, and words to avoid come from the store, never from this file. These defaults apply to everything:

- No em dashes.
- Facts with links. No hype, spin, or framing.
- Plain, direct sentences. No throat-clearing openers, no slogans.
- Reply drafts for public threads read like a person typing: no version numbers, figures, or dates, and at most one link.

## Changing the OS itself

A change to `jobs/`, `skills/`, `system/`, or this file gets an independent review with `system/review` before it lands. Changes that `kb-health` or `os-health` propose land only when checks pass and the person says yes in the morning queue.

## Where to read more

- First-time setup: `docs/setup.md` (or run `/setup`)
- How the pieces fit: `docs/how-it-works.md`
- Hosted Quiver: `docs/quiver.md`
- Memory: `docs/memory.md`
- Change or add a job: `docs/customize.md` (or run `/add-a-job`)
- Optional tools: `docs/connectors.md`
- Something broke: `docs/troubleshooting.md`, then `system/doctor`
- A real configuration to learn from: `docs/my-setup.md`

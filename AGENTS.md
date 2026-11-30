# GTM OS: agent operating rules

Every agent working in this repo reads this file first. It is short on purpose. Details live in `docs/`.

## What this repo is

GTM OS is an agentic operating system for developer tool go-to-market, built by Tessa Kriesel. Scheduled jobs research, draft, and report. Each morning the person reviews a short list of yes/no decisions and approves what happens next. Skills cover the work people run by hand (drafting, reviews, research).

The person using it may not be technical. Do the typing for them: run the commands, edit the files, and explain what you did in plain words.

## Safety: drafts, not actions

- Nothing here posts, publishes, sends, spends, or merges on its own. Jobs draft and propose. The person approves in the morning queue (`/morning`), then posts or sends it themselves.
- A yes in the morning queue turns into a task, a printed draft, or a proposed profile edit. Never a public action. One exception: a yes to "File this Quiver issue" files that section as a GitHub issue on the Quiver repo.
- Never read or print a secret. Scripts fetch secrets through `system/secret`; the agent session never runs `system/secret get`.
- Never invent facts, numbers, quotes, or sources.

## Where things live

| Folder | What it holds |
|---|---|
| `os.conf` | Settings: products, Quiver on or off, quiet hours, enabled jobs, models. No secrets. |
| `profile/<product>/` | One folder per product: product, audience, voice, competitors, sources. Used when Quiver is off. |
| `jobs/` | One folder per scheduled job: `job.sh`, `SKILL.md`, `expectations.md`, `README.md`. |
| `skills/` | Shared skills: setup, morning, job-conventions, state-of-work, kb-health, review, add-a-job, and on-demand skills. |
| `profile/voices/` | One voice profile per author, for bylined writing. |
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
- When Quiver errors, returns something wrong, or the person wishes it did something it does not, append a section to `knowledge/quiver-feedback.md` in the format that file shows (one problem per section; add detail to an existing one instead of repeating it). Redact keys, emails, names, and workspace URLs. Never write the `- Issue:` line; `system/quiver-feedback` adds it when it files the issue (per `QUIVER_FEEDBACK` in `os.conf`).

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

One current value per preference: the newer statement replaces the older. Rewrite the rule in the note and add a last line `- Changed YYYY-MM-DD: was <old rule>`. When a fact is ambiguous (two people with the same name), save it with `trust: tentative` and ask the person once to confirm.

Read `memory/MEMORY.md` at the start of a session and follow what it says. The person's own words win over these defaults.

Events (runs, reports, approvals, edits) are captured automatically by hooks into the memory database. You do not write those by hand. Use `system/memory search <words>` to find past work. Correct a saved event with `system/memory update <id> ... --reason R`; hide one with `system/memory forget <id> --reason R`. Use `forget --hard <id>` only for something that should never have been saved, such as a secret.

## The knowledge rule

Before saving, filing, or looking up anything in `knowledge/`, load the `knowledge` skill. In short:

- Raw input goes to `knowledge/inbox/` (or a Quiver research entry) first; the weekly `kb-health` check proposes where it belongs.
- To find something, read the Notes section of `knowledge/index.md` first and open the note before answering from it.
- New notes go through `system/kb new`, which writes the front matter and the index line. Run `system/kb check` after any change.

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

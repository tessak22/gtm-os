# How it works

GTM OS is a folder of plain-language files plus a few scripts. Claude Code reads the files, the scripts run the jobs on a schedule, and you approve what happens next each morning. This page explains the pieces in plain words.

## The daily loop

1. **Jobs run on a schedule** while your computer is awake, starting after your quiet hour. Each job researches or drafts one thing: a competitor brief, community threads worth answering, a weekly scorecard.
2. **Each job saves a report** and ends with a short list of yes/no decisions, one per action that needs you. A quiet day ends with one line and no report.
3. **Each morning you run `/morning`.** Failed jobs are fixed first. Then you see the decisions, numbered and grouped by who acts, and answer in plain words: "yes to 1 and 3, skip 2".
4. **A yes becomes a task, a printed draft, or a proposed profile edit.** You post, send, and publish yourself. Nothing in GTM OS takes a public action on its own.

## The folders

| Folder | What it holds |
|---|---|
| `os.conf` | Your settings: products, Quiver on or off, quiet hours, enabled jobs, models. No secrets. |
| `profile/<product>/` | What the jobs know about your product when Quiver is off: product, audience, voice, competitors, sources. |
| `jobs/<job>/` | Everything about one scheduled job. |
| `skills/` | Skills used by many jobs and by you: setup, morning, reviewers, writing and research skills. |
| `profile/voices/` | One voice profile per author, for bylined writing. |
| `memory/` | Your preferences, one fact per file. |
| `knowledge/` | Your knowledge base: an inbox, notes, decision records, and a friction log. |
| `outputs/` | Reports, drafts, and tasks when Quiver is off. |
| `system/` | The machinery. You rarely open it. |
| `state/` | Run logs, the decision queue, and the memory database. Never committed. |

## A job

Each job is one folder in `jobs/` with four files:

- `job.sh`: when it runs (`SCHEDULE`), what it is told to do, and which tools it may use. Optional steps run before the session (to gather facts) and after (to save or compare).
- `SKILL.md`: the job's instructions, in plain language.
- `expectations.md`: Do, Expect, and Never lines. The output checks and the reviewer read them.
- `README.md`: what it does, what it needs, and a sample of its output.

Some jobs also have `evals/`, worked examples that `system/eval <job>` checks.

Every job reads the shared rules in `skills/job-conventions/SKILL.md`: read context through the store, dedupe against what it already reported, follow your voice, end with the Decisions block, and never act on its own.

## What happens when a job runs

`system/run-job <job> [product]` does the same steps whether the schedule starts it or you do:

1. **Once a day.** A daily or weekly job that already ran today skips. `FORCE=1` in front reruns it.
2. **Quiet hours.** Before `QUIET_UNTIL`, a daily or weekly job waits; an every-N-minutes job skips.
3. **Context check.** It reads your product context through the store. A half-filled profile or an unreachable Quiver stops the job with one plain decision naming the fix, instead of a stack of errors.
4. **The session.** Claude runs headless with only the tools the job lists, plus the store tools for your mode, on the model set in `os.conf`.
5. **Decisions.** The Decisions block from the output goes to the queue inbox.
6. **Checks.** Deterministic checks read the output: the Decisions format, your words to avoid, the job's Never lines, a source link on every decision, no emails or keys, no em dashes. A failure becomes one decision.
7. **A run record.** Start, end, exit code, model, and a fingerprint of the job folder go to memory, so "this job got worse after I changed it" has an answer. The record also holds what the run cost, how long it took, and what it did (see below).

Any failure (a timeout, a crash, a missing key) becomes a decision too, so you never have to read logs to learn something broke.

## See what your jobs did

Every run writes down what it cost, how long it took, how many back-and-forth turns Claude took, how much text it read and wrote (tokens), which tools it used and how often, and whether its output checks passed. One command shows it all:

| Command | What it shows |
|---|---|
| `system/runs` | The last 20 runs: when, which job, ok or failed, how long, what it cost, how many decisions. |
| `system/runs summary` | The last 7 days per job: runs, failures, cost, average time, failed checks. It compares them with the week before and lists the slowest and most expensive runs. Add `--days 30` for a month. |
| `system/runs show <job>` | The job's last run in detail, with the path to its log, its trace, and a count of each tool it used. |

Add `--json` to any of them for output another program can read.

- **Spend limits.** Each run stops if it reaches `MAX_BUDGET` in `os.conf` (2 dollars unless you change it), and you get one decision saying so. Set `MONTHLY_BUDGET` to be warned when the last 30 days cost more than that: the session-start brief says so, and `os-health` raises a decision.
- **Where you see it without asking.** The session-start brief has one line with this week's spend and failed runs. The weekly `os-health` job reads the summary and flags any job whose cost or failure rate jumped since last week.
- **Traces.** A trace is the full step-by-step record of one run, saved next to its log in `state/runs/<job>/<product>/`. Traces can include what the job read, so they stay on your computer and are deleted after `TRACE_KEEP_DAYS` (30 unless you change it). The short run records are kept.

## The store: files or hosted Quiver

Jobs never write their outputs straight to files or to Quiver. They go through the store, and `os.conf` sets the mode per product.

| Need | Quiver off | Hosted Quiver |
|---|---|---|
| Product context, audience, voice | `profile/<product>/*.md` | Your workspace context |
| Competitors | `profile/<product>/competitors.md` | Quiver competitors and scans |
| Save a report | `outputs/reports/YYYY/MM/` | An artifact |
| Same-day rerun | Replaces that file | Updates that artifact |
| Research and signals | `knowledge/inbox/` | Research entries |
| Tasks | `outputs/tasks.md` | Quiver tasks |
| Content calendar | `outputs/drafts/` with dates in front matter | Quiver content calendar |
| A positioning change | A decision proposing an edit to `profile/` | A context proposal you approve in Quiver |
| Performance numbers | `outputs/reports/` | Quiver performance log |

Both modes run every job. [quiver.md](quiver.md) explains what hosted Quiver adds.

## The morning queue

`/morning` reads the day's queue, built by `system/decisions assemble` from everything the jobs left overnight. Open items from yesterday carry forward.

- **Failed jobs first.** Claude reads the log, fixes the cause, and reruns the job in the background, at most twice a day. You see a failed job only when the fix needs you (a login, a key typed in the Terminal app) or it failed twice.
- **Grouped by who acts:** You post (drafts for you), I do (tasks Claude files on a yes), Other.
- **Your open tasks** follow, overdue first.
- **Approvals are recorded before anything happens.** Claude writes the numbers you approved with `system/decisions approve`, and checks `system/decisions approved <n>` before each action. If an item changed after you approved it, Claude does not act on it.

Items you do not mention stay open for tomorrow.

## The knowledge base

Anything new (notes, transcripts, links, pasted research) goes to `knowledge/inbox/` first, or to a Quiver research entry. The weekly `kb-health` job files inbox items into notes, flags notes past their review date, finds contradictions with your product context, and logs repeated job failures to `knowledge/friction.md`. Every fix is a decision for you.

`knowledge/index.md` says where things live, including pointers to outside systems ("the CRM is in X; ask before reading"), so facts are pointed to rather than copied.

## Memory

GTM OS remembers four kinds of things: your preferences (`memory/`), events (every run, report, approval, and edit, captured automatically), items already reported (so a thread shows up once), and business knowledge (`knowledge/` or Quiver). [memory.md](memory.md) covers how capture works and how to upgrade it.

## Session start

When you open Claude Code in this folder, a short brief prints: open decisions, overdue tasks, failed runs, the last run of each job, and a summary of your last session. Ask "where am I?" any time for the same brief.

## Changes to the OS itself

A change to a job, a skill, `system/`, or `AGENTS.md` gets an independent review: `system/review` starts a fresh Claude session that did not write the change and checks it against the job's `expectations.md`. For a job or a skill, `system/gate <name>` runs that review plus the job's `evals/`, and `/morning` keeps a change only when the gate passes. When you turn down a decision with a reason, `/morning` offers to save it as a new eval case so the mistake does not come back. When `kb-health` or `os-health` proposes a change, it takes two keys: the checks pass and you say yes in `/morning`.

## Safety

- Jobs draft and propose. You approve. Nothing posts, publishes, sends, spends, or merges on its own.
- Secrets stay in your secret manager. Scripts read them and pass them to the command that needs them; the Claude session never sees a key.
- Your reports, queue, and memory stay on your computer unless you use hosted Quiver or choose to commit `outputs/`.

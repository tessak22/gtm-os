# Customize

Everything in GTM OS is a plain file you can change. The easiest way is to ask Claude in a session ("make rival-intel run at 8:30", "turn off sponsorships"). It makes the edit, runs the review, and tells you what changed. This page shows what it does, so you can do it yourself or check the result.

## Turn jobs on or off

Jobs on the schedule are listed in `os.conf`:

```
ENABLED_JOBS="competitor-watch rival-intel community-signals weekly-report kb-health"
```

Add or remove job names, then reinstall the schedule:

```
system/schedule install
```

That also updates the links Claude Code uses to find job skills. A job that is off still runs by hand: `system/run-job <job>`.

## Change when a job runs

Each job's time is the `SCHEDULE` line in `jobs/<job>/job.sh`:

| Form | Means |
|---|---|
| `SCHEDULE="daily 09:00"` | Every day at 9:00 |
| `SCHEDULE="weekly 1 09:40"` | Every Monday at 9:40 (0 is Sunday, 6 is Saturday) |
| `SCHEDULE="every 60"` | Every 60 minutes |

Times are your local time. Edit the line, then run `system/schedule install`. Keep `competitor-watch` before `rival-intel`, since the brief reads its changes.

Quiet hours apply to every job: nothing starts before `QUIET_UNTIL` in `os.conf` (9 by default; 0 turns it off). A daily or weekly job that fires early waits; an every-N-minutes job skips that round.

## Change the model

Scheduled jobs use `MODEL_DEFAULT` in `os.conf`. Give one job a different model with `MODEL_<job>`, hyphens as underscores:

```
MODEL_DEFAULT="sonnet"
MODEL_weekly_report="opus"
```

Daily jobs on the cheaper model keep your Claude usage down. `system/doctor` warns when the schedule looks heavy for your plan.

## Change what a job does

Open `jobs/<job>/SKILL.md`. It is the job's instructions in plain language: what to read, what counts as worth reporting, how to write the report, what to never do. Edit it like any document, or tell Claude what you want changed.

Two related files:

- `jobs/<job>/expectations.md`: Do, Expect, and Never lines. The output checks read the Never lines (a phrase in backticks is banned outright) and the reviewer reads all of it. Add a Never line when a job keeps doing something you do not want.
- `jobs/<job>/job.sh`: schedule, tools, and the steps before and after the session. Most people never need to touch it beyond `SCHEDULE`.

After a change, run the review and the job:

```
system/review --paths jobs/<job>
FORCE=1 system/run-job <job>
```

`system/review` starts a fresh Claude session that checks the change against the job's expectations. Read its findings, fix them, and run it again until it reports no findings. If the job has `evals/`, `system/eval <job>` checks its worked examples too. `system/gate <job>` runs both and passes only when both pass.

For changes that should apply everywhere (your voice, a word you never use), save a preference instead: tell Claude, and it writes a `memory/` note every job follows.

## Add a job

Type:

```
/add-a-job
```

Claude asks what the job should do, how often, what it reads, and what it must never do. It creates `jobs/<name>/` from the `jobs/hello` template with all four files filled in, runs `system/review` until clean, and adds the job to `ENABLED_JOBS` only when you say yes. Then run `system/schedule install`.

Job names use lowercase letters, numbers, and hyphens. Every job follows the shared rules in `skills/job-conventions/SKILL.md`, including ending with the Decisions block:

```
- D<n> | <product> | <skill> | <question>? | recommend: yes|no | evidence: <url> | artifact: <url-or-path>
```

## Add a product

GTM OS handles as many products as you want. Type `/setup` and say "add a product". It:

1. Adds the name to `PRODUCTS` in `os.conf` (`PRODUCTS="acme-cloud acme-edge"`).
2. Either connects that product's own Quiver workspace (`QUIVER_acme_edge="hosted"` and `QUIVER_URL_acme_edge`) or interviews you and writes `profile/acme-edge/`.

Every job then runs once per product and saves one report per product. `/morning` groups decisions under a heading per product. To run one product by hand: `system/run-job rival-intel acme-edge`.

## Add a connector

See [connectors.md](connectors.md). In short: add the tool's MCP server to Claude Code, then allow the job to use it in `os.conf` with `CONNECTORS`, `CRM_TOOLS`, or `TOOLS_<job>`.

## Keep your reports in git

Reports, drafts, and tasks in `outputs/` are not committed by default. To keep them in git, delete this line from `.gitignore`:

```
outputs/
```

Then commit `outputs/` like any other folder. If your copy of GTM OS lives in a public repository, keep `outputs/` out of git: reports name competitors, prospects, and threads you may not want public.

## Add an author voice

Bylined writing (`blog-author`) uses one voice profile per author in `profile/voices/`. Copy `profile/voices/example-author.md` to `profile/voices/<name>.md` and fill it in, or ask Claude to interview you and write it. `profile/voices/README.md` explains each section.

## Change your editorial rules

The editorial review skills read `knowledge/editorial-principles.md`. Edit it to match the standards you hold your published writing to.

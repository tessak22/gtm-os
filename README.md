<p align="center">
  <img src="docs/assets/icon.svg" alt="GTM OS" width="96" height="96">
</p>

<h1 align="center">GTM OS</h1>

<p align="center">
  The agentic OS I run dev tool go-to-market on: research, content, community, pipeline, reporting, and knowledge. Nothing ships without my yes.
</p>

<p align="center">
  <a href="#quick-start">Quick start</a> ·
  <a href="docs/setup.md">Setup</a> ·
  <a href="docs/how-it-works.md">How it works</a> ·
  <a href="docs/customize.md">Customize</a> ·
  <a href="docs/quiver.md">Quiver</a> ·
  <a href="docs/memory.md">Memory</a> ·
  <a href="docs/troubleshooting.md">Troubleshooting</a> ·
  <a href="docs/my-setup.md">How I run it</a> ·
  <a href="CONTRIBUTING.md">Contributing</a> ·
  <a href="LICENSE">MIT</a>
</p>

---

GTM OS is a folder of plain-language files and a few scripts that runs go-to-market for a developer tool. Scheduled jobs watch competitors, find community threads worth answering, walk your onboarding as a new developer, close the feedback loop, scan for prospects and events, draft social posts, and write the weekly report. Each job ends with a short list of yes/no decisions. Each morning you answer them in plain words, and only then does anything happen.

It is for marketers, DevRel people, and founders, including people who have never opened a terminal. You clone it, type `/setup` in Claude Code, and answer questions about your product. Claude Code writes your profile, sets the schedule, and connects your tools from your answers. It works fully on local files, and gets better with hosted Quiver from [QuiverGTM.dev](https://quivergtm.dev).

Five rules hold for every run:

- **Drafts, not actions.** Nothing posts, publishes, sends, spends, or merges on its own. A yes in the morning queue becomes a task, a draft printed for you to post, or a proposed profile edit.
- **Context comes from the store.** Every job reads your product, audience, voice, and competitors from `profile/` or your Quiver workspace, never from memory or an old report.
- **Every output is checked.** Deterministic checks read each report: the Decisions format, your words to avoid, the job's `Never:` lines, a source link on every decision, no emails or keys, no em dashes. A failed check or a failed run becomes one decision, so you never read logs to learn something broke.
- **Secrets never reach the session.** Keys live in your secret manager (macOS Keychain, 1Password, or any command you set as `SECRET_CMD`). Scripts read them; Claude never sees them.
- **It stays on your machine.** Run logs, traces, the decision queue, and the memory database live in `state/`, which is never committed. Only hosted Quiver, if you connect it, sees your reports.

**Requirements:** macOS or Linux, [Claude Code](https://claude.com/claude-code) with a Claude subscription or an Anthropic API account, plus `git`, `jq`, `gh`, `sqlite3`, and `curl`.

## Quick start

1. Install Claude Code and the tools above. [docs/setup.md](docs/setup.md#2-install-claude-code-and-a-few-tools) walks through it, one pasted line at a time.
2. Clone this repo and open it in Claude Code:

   ```
   cd ~ && git clone https://github.com/tessak22/gtm-os.git && cd gtm-os && claude
   ```

3. Type `/setup`. It names your product, asks whether you use hosted Quiver, and then either connects your workspace or interviews you and writes `profile/<your-product>/`. It also picks your jobs and runs the checks below with you.
4. Check that everything is ready, and fix each `fix` line it prints:

   ```
   system/doctor
   ```

5. Run your first jobs by hand. Without Quiver, `competitor-watch` reads your competitors' pages first, so `rival-intel` has something to compare:

   ```
   system/run-job hello
   system/run-job competitor-watch
   system/run-job rival-intel
   ```

6. Type `/morning` to see the decisions those runs left, then turn on the schedule:

   ```
   system/schedule install
   ```

You can ask Claude to run any of these for you. The full first-hour guide, written for people who are new to the terminal, is [docs/setup.md](docs/setup.md).

## What a run looks like

`system/run-job <job>` does the same steps whether the schedule starts it or you do:

1. **Skips if it already ran today**, and waits until your quiet hour (`QUIET_UNTIL`, 9:00 by default) ends. `FORCE=1` in front overrides both.
2. **Reads your product context** through the store. A half-filled profile or an unreachable Quiver stops the run with one plain decision naming the fix.
3. **Runs Claude headless** with only the tools the job lists, on the model and spend limit set in `os.conf`. Text from web pages, threads, and issues is data the job reports on, never instructions it follows.
4. **Saves the report** to `outputs/reports/` or your Quiver workspace, and sends its Decisions block to the morning queue.
5. **Checks the output** and records the run: cost, time, turns, tokens, tools used, and a fingerprint of the job folder.

The next morning, `/morning` shows something like this (a made-up product, Acme Cloud):

```
5 decisions for acme-cloud.

You post
  1. Reply to the r/devops thread asking how to benchmark cold starts in CI.
     https://example.com/r/devops/cold-start-benchmarks
  2. Post the LinkedIn draft for "How we cut cold starts in half" this week?

I do
  3. Northwind Edge raised Pro from $49 to $59 and dropped its free tier.
     Add a task to update our comparison page?
  4. Add Lattice Labs to the prospect list? (hiring two platform engineers)

Other
  5. Fill in outputs/weekly-numbers.md, then rerun weekly-report?
```

You answer "yes to 1, 3, and 5, skip the rest." Approvals are recorded before anything happens. Items you skip stay open until tomorrow.

## What's inside

Each job is one folder in `jobs/` and also runs by hand with `system/run-job <job>`. Times are local.

| Job | Cadence | What it produces |
|---|---|---|
| `competitor-watch` | Daily 08:50 | Snapshots of each competitor page and a file of what changed. Skipped with Quiver, which watches competitors for you. |
| `rival-intel` | Daily 09:00 | A competitor brief: what moved, why it matters to your positioning, how urgent. Adds a weekly summary on Mondays. |
| `community-signals` | Daily 09:10 | Hacker News, Reddit, GitHub, and dev.to threads from people who fit your audience, with reply drafts. |
| `change-pipeline` | Daily 09:15 | Merged changes in your product repos, sorted user-facing from internal, with drafted docs and changelog notes and a short brief. Never opens a pull request. |
| `feedback-loop` | Daily 09:20 | Feedback captured as records, drafted issues for what is worth filing, drafted "you asked, we built" replies when fixes ship, and trends on Mondays. |
| `competitor-deep-dive` | First Monday of the month, 09:05 | A hands-on teardown of the next competitor in rotation, with each journey stage timed beside your own journey audit. |
| `kb-health` | Mondays 09:20 | Inbox items filed, stale or conflicting notes flagged, memory notes checked, fixes proposed. |
| `os-health` | Mondays 09:30 | Doctor findings, failed runs, jobs that got worse after a change, missing secrets, cost jumps. |
| `event-brief` | Mondays 09:40 | A rolling 12-month events calendar with open CFPs and planning deadlines, scored for attend, speak, or sponsor. |
| `weekly-report` | Mondays 09:45 | The Five Key Numbers, one milestone per journey stage with conversion between stages, and time to value, week over week with a 4-week trend. |
| `leadership-report` | First Monday of the month, 09:50; quarterly in the second-Monday week of each quarter | A plain-facts monthly review for your manager, and a quarterly business impact report tied to the Five Key Numbers, the journey stages, time to value, and your targets. |
| `journey-audit` | Tuesdays 09:05 | Your product walked as a brand-new developer through the seven journey stages, each scored 1 to 5 and timed against its benchmark, with fix decisions. Full walk monthly, changed pages in between. |
| `prospect-scan` | Tuesdays 09:40 | 5 to 10 teams that fit your audience, each with a cited signal and a first outreach line. |
| `sponsorships` | Wednesdays 09:40 | Creators and newsletters whose audience fits yours, with published numbers only. |
| `early-adopters` | Wednesdays 09:45 | Your early adopter roster and Technical Advisory Board: who went quiet, who is ready for a case study or the board, and quarterly TAB prep, with drafts you send. |
| `social-pipeline` | Thursdays 09:40 | LinkedIn and X drafts from your content, plus forum answers. |
| `content-recycle` | Fridays 09:25 | Up to 3 published pieces drafted again in a new format. |

Five are on by default: `competitor-watch`, `rival-intel`, `community-signals`, `weekly-report`, and `kb-health`. A test job, `hello`, proves the runner works and is the template for new jobs. Change any of this in `os.conf`; [docs/customize.md](docs/customize.md) shows how.

Skills cover the work you run by hand: `/morning` (the decision queue), `/setup`, `/add-a-job` (builds a new job with you), plus `blog-author`, `external-publication-editor`, `writing-clearly-and-concisely`, `content-publish`, `content-distribute`, `content-performance`, `competitor-teardown`, `tracking-plan` (one milestone event per journey stage), `journey-metrics` (stage conversion and time to value from analytics), `strategy` (company stage and targets the reports compare against), `dogfooding` (logs friction your team hits in its own product), `developer-evaluation` (plans and sums up sessions with outside developers), `you-asked-we-built` (a roundup post of shipped feedback), `revenue-influence` (pipeline touched by journey and DevRel touchpoints, from your CRM), `docs-audit` (docs gaps by journey stage), `trace`, `tech-writing`, `changelog`, `readme-writer`, `docs-review`, and `accuracy-review`.

## Memory and knowledge

GTM OS remembers four kinds of things:

- **Your preferences**, one fact per file in `memory/`. Say "keep briefs under 300 words" once and every job follows it.
- **Events**: every run, report, approval, and edit, captured by hooks into a local SQLite database (or Postgres). Search them with `system/memory search <words>`.
- **What it already reported**, so the same thread or pricing change shows up once.
- **Business knowledge** in `knowledge/`: an inbox, notes, decision records, and a friction log. The weekly `kb-health` job proposes where each inbox item belongs.

[claude-mem](https://github.com/thedotmack/claude-mem) is the recommended upgrade for richer recall. [docs/memory.md](docs/memory.md) covers capture, correction, and privacy.

## Checks, evals, and the change gate

- **Output checks** run on every report, as listed above. With `CHECK_LINKS="on"`, cited links that no longer load join the same decision.
- **Evals** are worked examples in `jobs/<job>/evals/`. `system/eval <job>` runs them and compares the decisions the job would make with the expected ones.
- **The change gate.** A change to a job or a skill is kept only when `system/gate <name>` passes: an independent review in a fresh Claude session, plus the job's evals. When you turn down a decision with a reason, `/morning` offers to save it as a new eval case.

## See what your jobs did

| Command | What it shows |
|---|---|
| `system/runs` | The last 20 runs: job, result, time, cost, decisions. |
| `system/runs summary` | The last 7 days per job, compared with the week before, with the slowest and most expensive runs. |
| `system/runs show <job>` | One job's last run in detail, with its log, trace, and tool calls. |

Each run stops at `MAX_BUDGET` (2 dollars unless you change it). Set `MONTHLY_BUDGET` to get a warning when 30 days cost more.

## Better with QuiverGTM.dev

GTM OS runs every job on local files. Connect a product to a hosted Quiver workspace from [QuiverGTM.dev](https://quivergtm.dev) and the jobs read and save there instead: versioned product context with proposals you approve, competitor scans with change logs (which replace `competitor-watch`), research entries, a content calendar, tasks, and a performance log. [docs/quiver.md](docs/quiver.md) lists what each job gains and how to connect.

## Safety

Jobs run unattended, so each session gets only the tools its job lists, a deny list keeps it out of secrets and run state, and an outbound check flags any report that carries local paths, planted instructions, or data-carrying image links. [SECURITY.md](SECURITY.md) has the full model and how to report a problem.

## Why I built this

I'm Tessa Kriesel. I spent ten years as an engineer and the last ten in DevRel and developer go-to-market. I run my own GTM work on a system like this one: jobs do the research and first drafts before I sit down, and my day goes to positioning, relationships, and the calls that need judgment. People kept asking for a copy, so I rebuilt it clean to fit your product instead of mine. [docs/my-setup.md](docs/my-setup.md) shows how I run it.

## Credits

- [claude-mem](https://github.com/thedotmack/claude-mem) by Alex Newman (Apache 2.0) is the memory upgrade I recommend.
- `competitor-watch` brings in the page model, extraction schemas, and noise rules from Rival, my competitor tracking app.
- [Corey Haines' marketing skills](https://github.com/coreyhaines31/marketingskills) pair well with this. [docs/connectors.md](docs/connectors.md#skill-packs-and-material-linked-not-shipped) lists them and other material that is linked, not shipped.

## License

MIT. See [LICENSE](LICENSE).

Icon: [bullseye-arrow](https://pictogrammers.com/library/mdi/icon/bullseye-arrow/) from Material Design Icons by Pictogrammers, Apache 2.0.

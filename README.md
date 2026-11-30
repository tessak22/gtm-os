# GTM OS

The agentic OS I run dev tool go-to-market on: research, content, community, pipeline, reporting, and knowledge, with you approving every move. Works on its own, better with [QuiverGTM.dev](https://www.quivergtm.dev/).

I'm Tessa Kriesel. I spent ten years as an engineer and the last ten in DevRel and developer go-to-market. Today I lead DevRel and GTM for two developer products, and I run most of that work through a system like this one. Scheduled jobs do the research and the first drafts before I sit down. Each morning I go through a short list of yes/no decisions, and the rest of my day goes to the work only a person can do: positioning, relationships, and the calls that need judgment.

People kept asking how it works and whether they could have a copy. This is that copy, rebuilt clean so it fits your product instead of mine. It is mostly plain-language files. You do not need to be an engineer to set it up or run it. Claude Code does the typing; you make the calls.

## What a morning looks like

Jobs run first thing in the morning. When I open Claude Code and type `/morning`, I get something like this (a made-up product, Acme Cloud):

```
8 decisions for acme-cloud. One job failed overnight and is fixed.

Fixed: community-signals hit a Reddit rate limit at 09:10. Rerun started.

You post
  1. Reply to the r/devops thread asking how to benchmark cold starts in CI.
     https://example.com/r/devops/cold-start-benchmarks
  2. Post the LinkedIn draft for "How we cut cold starts in half" this week?
  3. Post the X thread recycle of "Edge functions without the bill shock" (6 weeks old)?

I do
  4. Northwind Edge raised Pro from $49 to $59 and dropped its free tier.
     Add a task to update our comparison page?
  5. DevOpsDays Example City CFP closes Dec 12. Add a task to submit the
     cold-start talk?
  6. Add Lattice Labs to the prospect list? (hiring two platform engineers,
     Show HN about deploy times last week)
  7. File the 4 inbox items as listed in the kb-health report?

Other
  8. Fill in outputs/weekly-numbers.md for the week of Nov 23, then rerun
     weekly-report?

Your open tasks
  - Update the comparison page (due Dec 2)
  - Draft the December newsletter (due Dec 5)
```

I answer in plain words: "yes to 1 through 6 and 8, skip 7." Replies and posts get printed for me to post myself. Tasks get filed. Nothing posts, publishes, sends, spends, or merges on its own.

## What's in it

### Scheduled jobs

Each job lives in one folder in `jobs/` and also runs by hand with `system/run-job <job>`.

| Job | When | What it does |
|---|---|---|
| `competitor-watch` | Daily | Reads your competitors' pricing, changelog, docs, careers, and GitHub pages and records what changed. Skipped with Quiver. |
| `rival-intel` | Daily, weekly summary Mondays | Turns competitor changes into a short brief: what moved, why it matters to your positioning, how urgent. |
| `community-signals` | Daily | Finds conversations on Hacker News, Reddit, GitHub, and dev.to from people who fit your audience, with reply drafts. |
| `event-brief` | Mondays | Events in the next 30 days and CFPs closing within 90, scored for attend, speak, or sponsor. |
| `prospect-scan` | Tuesdays | 5 to 10 teams that fit your audience, each with a cited reason to reach out. |
| `sponsorships` | Wednesdays | Creators and newsletters whose audience fits yours, with published numbers only. |
| `social-pipeline` | Thursdays | LinkedIn and X drafts from this week's content, plus forum answers. |
| `content-recycle` | Fridays | Published pieces worth a second life, drafted in a new format. |
| `weekly-report` | Mondays | One scorecard, week over week, with what shipped and what the other jobs found. |
| `leadership-report` | First Monday of the month | A plain-facts monthly summary for your manager. |
| `kb-health` | Mondays | Files your knowledge inbox, flags stale or conflicting notes, proposes fixes. |
| `os-health` | Mondays | Checks the system itself: failed runs, broken connectors, missing keys, jobs that got worse. |

Five are on by default: `competitor-watch`, `rival-intel`, `community-signals`, `weekly-report`, and `kb-health`.

### Skills you run when you need them

| Skill | What it does |
|---|---|
| `/morning` | The decision queue. |
| `/setup` | First-time setup, or adding a product. |
| `/add-a-job` | Builds a new scheduled job with you. |
| `blog-author` | A blog draft in a named author's voice, with a quality gate. |
| `external-publication-editor` | Checks a draft against your editorial principles before it goes out. |
| `writing-clearly-and-concisely` | Tightens prose with Strunk's rules. |
| `content-publish` | Prepares an approved post for your site or CMS. |
| `content-distribute` | A distribution kit for a live post: syndicated versions, newsletter blurb, social drafts. |
| `content-performance` | Logs how each piece did over the last week. |
| `competitor-teardown` | A hands-on teardown of one competitor's public path to first value. |
| `trace` | A sourced public profile of a person or company. |
| `tech-writing` | Developer-first structure for docs, tutorials, and READMEs. |
| `changelog` | Changelog entries and release notes. |
| `readme-writer` | A README built for the first five minutes. |
| `docs-review` | A style and structure review for docs. |
| `accuracy-review` | Checks claims and code against the source you name. |

It also remembers: your preferences, every run and decision, and what each job already reported, so you don't see the same thread twice. See [docs/memory.md](docs/memory.md).

## Quick start

1. Install Claude Code, `git`, `jq`, and `gh` ([docs/setup.md](docs/setup.md#2-install-claude-code-and-a-few-tools) walks you through it).
2. Clone this repo and open it in Claude Code:
   ```
   git clone https://github.com/tessak22/gtm-os.git && cd gtm-os && claude
   ```
3. Type `/setup`. It asks about your product, or connects your Quiver workspace.
4. Run `system/doctor` and fix anything it flags.
5. Run your first job, `system/run-job rival-intel`, then type `/morning`.

The full first-hour guide, written for people who have never used a terminal, is [docs/setup.md](docs/setup.md). To see a real configuration, read [docs/my-setup.md](docs/my-setup.md), which is how I run mine.

## Hosted Quiver

GTM OS works fully on local files. I built [Quiver](https://www.quivergtm.dev/) for the parts that get better with a shared, hosted home: versioned product context with proposals you approve, competitor scans with change logs (which replace `competitor-watch`), research entries, a content calendar, tasks, and a performance log. Connect a workspace and the jobs read and save there instead of in local files. [docs/quiver.md](docs/quiver.md) lists what each job gains.

## Docs

- [Setup](docs/setup.md): the first hour, step by step
- [How it works](docs/how-it-works.md): jobs, the queue, the store, the knowledge base
- [Hosted Quiver](docs/quiver.md): what it adds and how to connect it
- [Memory](docs/memory.md): what is captured and how to upgrade it
- [Customize](docs/customize.md): change a job, add a job, change the schedule
- [Connectors](docs/connectors.md): optional tools per job, plus the feedback loop and change pipeline how-tos
- [Troubleshooting](docs/troubleshooting.md)
- [My setup](docs/my-setup.md): how I run my own copy

## Credits

- [claude-mem](https://github.com/thedotmack/claude-mem) by Alex Newman (Apache 2.0) is the memory upgrade I recommend. GTM OS's recall steps aside when it is installed.
- `competitor-watch` brings in the page model, extraction schemas, and noise rules from Rival, my competitor tracking app.
- [Corey Haines' marketing skills](https://github.com/coreyhaines31/marketingskills) pair well with this and install alongside it. [docs/connectors.md](docs/connectors.md#skill-packs-and-material-linked-not-shipped) lists them and the other linked material.
- Emma Stratton's *Make It Punchy* shaped how I write messaging. The skill I built from it is not included, since the method is hers; `skills/THIRD-PARTY.md` points to the book.

## License

MIT. See [LICENSE](LICENSE).

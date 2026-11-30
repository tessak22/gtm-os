# Connectors and add-ons

Every job works with Claude's built-in web search and fetch. Connectors are optional tools that give a job richer or faster sources. Connect one at a time: add it, run the job that uses it by hand, read the report, then decide on the next.

This page covers:

1. [How connecting works](#how-connecting-works)
2. [Connectors by job](#connectors-by-job)
3. [Each connector](#each-connector)
4. [Skill packs and material linked, not shipped](#skill-packs-and-material-linked-not-shipped)
5. [The feedback loop](#the-feedback-loop)
6. [The change pipeline](#the-change-pipeline)

## How connecting works

Most connectors are MCP servers: a standard way for Claude Code to use another tool. Connecting one has two parts.

**1. Add the server to Claude Code.** In the Terminal app, from your `gtm-os` folder:

```
claude mcp add --transport http <name> <server url>
```

Then open Claude Code, type `/mcp`, pick the server, and sign in if it asks. Check with `claude mcp list`. The server is saved in your own Claude Code settings, not in this folder. If a server needs an API key in a header instead of a sign-in, save the key with `system/secret set <name>` and pass it the same way the Quiver connection does in [quiver.md](quiver.md#connect-hosted-quiver).

**2. Tell the job it may use it.** Scheduled jobs run with only the tools their `job.sh` allows. Two settings in `os.conf` open more:

- **`CONNECTORS`**, for connectors the research jobs know by name. The job adds that connector's tools itself:
  ```
  CONNECTORS="mentiondrop producthunt"
  ```
  The server name you used in `claude mcp add` must match exactly (`mentiondrop`, `producthunt`), because tool names are built from it.
- **Tool lists**, for connectors any tool could fill (a CRM, your analytics). List the exact tool names the job may call, separated by spaces:
  ```
  CRM_TOOLS="mcp__mycrm__search-records mcp__mycrm__upsert-record"
  TOOLS_weekly_report="mcp__posthog__exec"
  TOOLS_leadership_report="mcp__posthog__exec"
  TOOLS_social_pipeline="mcp__mysocial__get_analytics"
  ```
  `CRM_TOOLS` is read by `prospect-scan`. `TOOLS_<job>` is read by that job (hyphens become underscores: `TOOLS_weekly_report`). Tool names follow the pattern `mcp__<server>__<tool>`; type `/mcp` in Claude Code and pick a server to see its tools. List only tools that read, unless the job's README says it writes.

In sessions you run yourself, Claude can use any connected server; these settings only matter for scheduled jobs.

## Connectors by job

| Job | Optional connectors | Setting |
|---|---|---|
| competitor-watch | An extraction API | `EXTRACT_BACKEND="api"` |
| rival-intel | MentionDrop, Product Hunt | `CONNECTORS` |
| community-signals | MentionDrop, Product Hunt | `CONNECTORS` |
| prospect-scan | MentionDrop, a CRM | `CONNECTORS`, `CRM_TOOLS` |
| weekly-report | Analytics (PostHog, GA4, or another); a CRM for revenue influence | `TOOLS_weekly_report` |
| leadership-report | Analytics; a CRM for revenue influence | `TOOLS_leadership_report` |
| social-pipeline | Social analytics | `TOOLS_social_pipeline` |
| event-brief, sponsorships, content-recycle, kb-health, os-health | None needed | |
| journey-audit | None needed; optional product repos for release checks | `JOURNEY_DOMAINS`, `PRODUCT_REPOS` |
| feedback-loop | Meeting notes (Granola or another), issue tracker status (Linear or another), GitHub (`gh`, read only) | `TOOLS_feedback_loop`, `FEEDBACK_REPOS` |
| change-pipeline | GitHub (`gh`, read only) | `PRODUCT_REPOS` |
| competitor-deep-dive | None needed; optional extra competitor hosts | `DEEP_DIVE_DOMAINS` |
| early-adopters | A CRM or meeting notes, read only, for more recent touches | `TOOLS_early_adopters` |

On-demand skills (`content-performance`, `trace`, and others) use whatever is connected in your session.

## Each connector

### MentionDrop

Social listening: mentions, pain signals, and competitor signals across more sites than the built-in searches reach.

- **Adds:** more threads for `community-signals`, competitor news for `rival-intel`, pain signals as a prospect source for `prospect-scan`.
- **Connect:** `claude mcp add --transport http mentiondrop https://www.mentiondrop.com/api/mcp`, sign in with `/mcp`, then add `mentiondrop` to `CONNECTORS`. Set up your keywords in MentionDrop first.

### Product Hunt

Launches, comment threads, and alternatives from Product Hunt.

- **Adds:** competitor launches and new entrants for `rival-intel`, launch comment threads where your audience asks about your problem for `community-signals`.
- **Connect:** `claude mcp add --transport http producthunt https://mcp.producthunt.com/mcp`, then add `producthunt` to `CONNECTORS`.

### A CRM

Any CRM with an MCP server (Attio, HubSpot, Airtable, and others).

- **Adds:** `prospect-scan` checks the CRM before suggesting a team and adds qualified prospects there. Without one, `outputs/prospects.md` is your prospect list. With its read tools in `TOOLS_weekly_report` or `TOOLS_leadership_report`, those reports add a revenue influence section (the `revenue-influence` skill has the method).
- **Connect:** add your CRM's MCP server, then list the tools in `CRM_TOOLS`: one that searches and one that creates. The job searches before it creates and never updates, merges, or deletes.
- **Example (Attio):** `claude mcp add --transport http attio https://mcp.attio.com/mcp`, then `CRM_TOOLS="mcp__attio__search-records mcp__attio__upsert-record"`.

### Analytics: PostHog, GA4, or another

- **Adds:** real numbers in `weekly-report` and `leadership-report` instead of the manual-entry file, and per-piece results in the `content-performance` skill.
- **Connect PostHog:** `claude mcp add --transport http posthog https://mcp.posthog.com/mcp`, sign in, then `TOOLS_weekly_report="mcp__posthog__exec"`. PostHog's `exec` tool can also change things; the job prompt keeps it to reads.
- **Connect GA4 or another tool:** add its MCP server following its docs, then list its read-only tool names in `TOOLS_weekly_report` and `TOOLS_leadership_report`.
- **Without analytics:** `weekly-report` asks you to fill in `outputs/weekly-numbers.md` each Monday. That works fine.

### Social analytics

- **Adds:** a "last week's results" table in `social-pipeline`.
- **Connect:** add the tool's MCP server and list its read-only tools in `TOOLS_social_pipeline`.

### Granola (meeting notes)

- **Adds:** feedback captured from customer calls in `feedback-loop`, and meeting context in your sessions ("what did they say about pricing on Tuesday's call?").
- **Connect:** `claude mcp add --transport http granola https://mcp.granola.ai/mcp`, sign in with `/mcp`, then list its read tools in `TOOLS_feedback_loop` (for example `mcp__granola__search_meetings mcp__granola__get_meetings`).

### Linear or GitHub (issue tracker)

- **Adds:** `feedback-loop` can see when routed feedback ships, and sessions get issue context. The job only reads: you file the drafted issues yourself.
- **Connect Linear:** `claude mcp add --transport http linear https://mcp.linear.app/mcp`, sign in with `/mcp`, then add its read tool to `TOOLS_feedback_loop` (for example `mcp__linear__get_issue`).
- **Connect GitHub:** `gh auth login` in the Terminal app. Jobs use `gh` only to read: searches, issue and pull request status, releases.

### An extraction API for competitor-watch

By default `competitor-watch` reads each competitor page with the built-in web fetch and fills in the schema for its page type. If you use a web extraction API that takes a URL and a JSON schema and returns matching JSON, the job can call it instead, which gives steadier results on pages that need JavaScript. The job sends `{"url": ..., "json_schema": ...}` as a POST with `Authorization: Bearer <key>`, using the schemas in `jobs/competitor-watch/schemas/`.

1. Get an API key from your extraction provider.
2. Save it. In the Terminal app, from your `gtm-os` folder:
   ```
   system/secret set extract-api-key
   ```
3. In `os.conf`:
   ```
   EXTRACT_BACKEND="api"
   EXTRACT_API_URL="<your provider's extract endpoint>"
   ```
4. Run `system/doctor`, then `FORCE=1 system/run-job competitor-watch`.

The job calls the API before the session starts, so the key never reaches Claude; the session only retries pages that failed. Optional, never required.

If server URLs above have moved, each vendor's docs have the current one.

## Skill packs and material linked, not shipped

GTM OS ships only what its author wrote. Other people's work is linked. `skills/THIRD-PARTY.md` lists each item and why.

**Corey Haines' marketing skills** ([coreyhaines31/marketingskills](https://github.com/coreyhaines31/marketingskills), MIT): CRO, copywriting, SEO, analytics, launch, and pricing skills that sit well next to GTM OS. Install with Claude Code's plugin system, so it does not touch this folder's `.claude/skills/` links:

```
/plugin marketplace add coreyhaines31/marketingskills
/plugin install marketing-skills
```

**The rest of `skills/THIRD-PARTY.md`:**

- **vbf-messaging** (Value, Benefit, Feature messaging): from Emma Stratton's book *Make It Punchy* and her studio [Punchy](https://www.punchy.co/). Write your own skill from your copy of the book.
- **The Elements of Style, full text:** William Strunk Jr.'s 1918 text is public domain at [Project Gutenberg](https://www.gutenberg.org/ebooks/37134). Save it as `skills/writing-clearly-and-concisely/elements-of-style.md` to keep it next to the skill.
- **blog-author full framework pools:** the shipped pools are shorter, written fresh. If you buy the "Your Content Agent" framework from its seller, replace the matching files in `skills/blog-author/` with your licensed copies, keeping the file names.
- **Deeper enrichment for `trace`:** `trace` uses the built-in web tools and the GitHub CLI. For a fuller waterfall with optional paid layers, use [Dev Trace](https://github.com/built-for-devs/dev-trace-skill) (open source, MIT; Node CLI and Claude Code skill, with a [Python version](https://github.com/built-for-devs/dev-trace)), which the `trace` skill is based on. Or connect an enrichment provider you already use (for example Hunter for email verification) as an MCP server and tell `trace` to use it.

## The feedback loop

`feedback-loop` is a daily job (off by default). It captures feedback, drafts an issue for each bug, docs gap, or problem two developers share, notices when the fix ships, and drafts the reply to whoever raised it. Mondays add trends. Its [README](../jobs/feedback-loop/README.md) walks through how one piece of feedback moves.

**Sources:** files you drop in `knowledge/inbox/` (paste an email or call notes there), new issues in the public repos in `FEEDBACK_REPOS`, meeting notes through `TOOLS_feedback_loop`, and Quiver research entries with hosted Quiver.

**Nothing is filed or posted for you.** A yes in `/morning` prints the drafted issue or reply for you to file or post, then records the issue link you give it. If you want `/morning` to post approved replies with `gh` itself, that is a change to `skills/morning/actions.md`; make it with `/add-a-job` or ask Claude, and run `system/review` on it first.

## The change pipeline

`change-pipeline` is a daily job (off by default) for people who own docs or launch messaging. It reads merged pull requests and releases in the repos in `PRODUCT_REPOS`, sorts user-facing changes from internal ones, and drafts the docs update, the changelog entry, and a short brief for each user-facing change. Its [README](../jobs/change-pipeline/README.md) has the settings.

**It never opens a pull request, pushes, or merges.** A yes in `/morning` adds a task and prints the draft for you to put in your docs.

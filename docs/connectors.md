# Connectors and add-ons

Every job works with Claude's built-in web search and fetch. Connectors are optional tools that give a job richer or faster sources. Connect one at a time: add it, run the job that uses it by hand, read the report, then decide on the next.

This page covers:

1. [How connecting works](#how-connecting-works)
2. [Connectors by job](#connectors-by-job)
3. [Each connector](#each-connector)
4. [Skill packs and material linked, not shipped](#skill-packs-and-material-linked-not-shipped)
5. [Optional pack: feedback loop](#optional-pack-feedback-loop)
6. [Optional pack: change pipeline](#optional-pack-change-pipeline)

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
| weekly-report | Analytics (PostHog, GA4, or another) | `TOOLS_weekly_report` |
| leadership-report | Analytics | `TOOLS_leadership_report` |
| social-pipeline | Social analytics | `TOOLS_social_pipeline` |
| event-brief, sponsorships, content-recycle, kb-health, os-health | None needed | |
| Feedback loop (optional pack) | Meeting notes (Granola), issue tracker (Linear or GitHub) | Sessions, see below |
| Change pipeline (optional pack) | GitHub (`gh`) | Sessions, see below |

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

- **Adds:** `prospect-scan` checks the CRM before suggesting a team and adds qualified prospects there. Without one, `outputs/prospects.md` is your prospect list.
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

- **Adds:** feedback captured from customer calls, for the feedback loop below, and meeting context in your sessions ("what did they say about pricing on Tuesday's call?").
- **Connect:** `claude mcp add --transport http granola https://mcp.granola.ai/mcp`, sign in with `/mcp`.

### Linear or GitHub (issue tracker)

- **Adds:** a place to route feedback in the feedback loop, and issue context in sessions.
- **Connect Linear:** `claude mcp add --transport http linear https://mcp.linear.app/mcp`, sign in with `/mcp`.
- **Connect GitHub:** `gh auth login` in the Terminal app. Jobs use `gh` for read-only searches; the feedback loop uses it to open issues and, after your yes, to reply.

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

## Optional pack: feedback loop

A how-to, not a scheduled job in this release. It turns feedback from calls and issues into tracked work, and closes the loop with the person who raised it once it ships. You run each step in a session, or turn a step into a job with `/add-a-job`.

**You need:** Granola (or another meeting-notes tool with an MCP server), an issue tracker (Linear or GitHub), and `gh auth login` for replies on GitHub.

### 1. Capture

Ask Claude: "capture new feedback from this week's meetings." It reads your meeting notes and any public feedback issues, and saves each new piece of feedback as one file in `knowledge/inbox/` (or a Quiver research entry) titled `Feedback: <one line>`, with:

- what was asked for or reported, in the person's words, paraphrased
- the source (meeting title and date, or the issue URL)
- who submitted it, as a short description, plus the issue URL if they filed one publicly
- a type: bug, missing feature, docs, or idea

Then it raises one decision per item: "Route this feedback to the issue tracker?"

To make this a job: `/add-a-job`, daily, reads meeting notes, writes only to the inbox.

### 2. Route (after your yes)

On a yes in `/morning`, Claude files the item: a Linear issue or a GitHub issue with the summary and source, and writes the issue link back into the feedback entry as a `Work:` line. Ideas you do not want to file stay in the inbox for `kb-health` to group.

### 3. Close the loop

Ask Claude, or schedule it daily: "check routed feedback for shipped work." For each entry with a `Work:` line, it checks whether that issue closed or the change shipped. When it has:

1. It adds `Shipped: <date> <link>` to the entry.
2. If the feedback came from a public GitHub issue, it drafts a short reply to the submitter: what shipped, and one link. The reply follows the reply-draft rules (reads like a person typing, no version numbers or figures, at most one link).
3. It raises a decision: "Post this reply on <issue URL> and close the issue?"

**The reply posts only after a yes in `/morning`.** On the yes, `/morning` records the approval, checks it, and posts the reply with `gh issue comment <url> --body-file <draft>`, then closes the issue with `gh issue close <url>`. This is the only public action anywhere in GTM OS, and it happens only on your yes to that specific item. Feedback from meetings or private channels gets a printed draft for you to send yourself.

Out of the box, `/morning` never posts. When you set up this step, ask Claude to add one row to the action table in `skills/morning/actions.md` for these reply decisions (post the approved draft with `gh issue comment`, then `gh issue close`), and run `system/review` on that change before you use it.

### 4. Trends

Weekly, ask: "group this month's feedback by theme." Claude counts feedback per theme, links each theme's issues and their status, and flags themes that are growing. Save it as a report for your product team.

## Optional pack: change pipeline

For DevRel people who own docs. When product changes merge, it drafts the docs and changelog updates so they ship with the feature. Never merges.

**You need:** `gh auth login`, read access to your product repos, write access to your docs repo.

1. **Detect.** Ask Claude: "what merged in <product repos> since <date>?" It lists merged pull requests and releases with `gh pr list --state merged` and `gh release list`. To run hourly or daily, make it a job with `/add-a-job` that remembers the last change it saw with `system/memory seen` and `mark-seen`.
2. **Classify.** For each change: user-facing (new feature, new option, changed behavior, deprecation) or internal (refactor, tests, CI). Internal changes stop here.
3. **Draft the docs PR.** For each user-facing change, Claude finds the affected docs pages, edits them on a new branch in your docs repo, and opens a pull request with `gh pr create`, linking the product change. The `tech-writing` and `accuracy-review` skills check the edit against the merged code.
4. **Draft the changelog PR.** A separate pull request with the changelog entry, written with the `changelog` skill.
5. **Review.** Run `system/review` (or your repo's review) on each PR before a person looks at it.
6. **Decide.** One decision per PR in `/morning`: "Review and merge the docs PR for <change>?" You review and merge it yourself. GTM OS never merges.

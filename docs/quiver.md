# Hosted Quiver

GTM OS runs every job with local files. Hosted Quiver, from [QuiverGTM.dev](https://www.quivergtm.dev/), is a hosted home for the same things: product context, competitors, research, the content calendar, tasks, and performance numbers. When a product is connected to a Quiver workspace, jobs read and save there instead of in `profile/` and `outputs/`.

This page lists what changes, feature by feature, and which job it affects. Then it shows how to connect.

## Feature by feature

### Versioned context and proposals

**Without Quiver:** your product context is five markdown files in `profile/<product>/`. When a job learns something about your positioning, it raises a decision proposing an edit, and on your yes Claude edits the file.

**With Quiver:** context lives in your workspace with a version history you can compare and restore. Jobs propose changes with a context proposal (field, new value, reason) that waits for you in Quiver's interface. Jobs never apply a change themselves.

**Improves:** `rival-intel` (weekly positioning proposals), `kb-health` (contradictions between notes and context), and every job's Step 0 context read.

### Competitor watch and scans

**Without Quiver:** `competitor-watch` reads each page in `profile/<product>/competitors.md` every morning, saves a snapshot, and writes a file of what changed. `rival-intel` writes the brief from those changes.

**With Quiver:** your competitors and their scans live in your workspace. Quiver runs the scans and keeps change logs, so `competitor-watch` is skipped for that product (it prints `skipped, Quiver watches competitors`) and `rival-intel` reads Quiver's scans and change logs instead. Adding or removing a competitor happens in Quiver.

**Improves:** `rival-intel`, and removes `competitor-watch` from your schedule and your Claude usage.

### Research entries

**Without Quiver:** signals worth keeping go to `knowledge/inbox/` as markdown files.

**With Quiver:** they are saved as research entries in your workspace, searchable alongside your context and reports.

**Improves:** `community-signals` (up to three entries per run), `kb-health` (filing the inbox), `feedback-loop` (each feedback record is a research entry titled `Feedback:`, with its status on the product note line), and any session where you paste in raw notes.

### Reports as artifacts

**Without Quiver:** each report is a file in `outputs/reports/YYYY/MM/`.

**With Quiver:** each report is an artifact with a link you can share. A same-day rerun updates the artifact instead of making a second one. Jobs read prior artifacts to avoid repeating themselves.

**Improves:** every job that saves a report, and `leadership-report`, which builds on the month's weekly reports.

### Content calendar

**Without Quiver:** drafts sit in `outputs/drafts/` with `publish_date` and `published` in their front matter.

**With Quiver:** the content calendar in your workspace holds each piece, its date, and its status.

**Improves:** `social-pipeline` (drafts from this week's content), `content-recycle` (published pieces due for a second life), and the on-demand skills `content-publish`, `content-distribute`, and `content-performance`.

### Tasks

**Without Quiver:** a yes in `/morning` adds a line to `outputs/tasks.md`.

**With Quiver:** it creates a task in your workspace with a due date and a link. The session-start brief and `/morning` show this week's tasks from Quiver.

**Improves:** `/morning` and the session-start brief, plus every job whose yes means "track this work" (`rival-intel`, `prospect-scan`, `event-brief`, `sponsorships`, `weekly-report`, `journey-audit`, `competitor-deep-dive`, `change-pipeline`, `os-health`).

### Performance loop

**Without Quiver:** numbers live in the weekly report files.

**With Quiver:** jobs log performance and per-piece content metrics to your workspace, so trends build up over weeks without re-reading old reports.

**Improves:** `weekly-report`, `social-pipeline`, `leadership-report`, and `content-performance`.

## What stays the same

- Every job, skill, check, and the morning queue work the same way in both modes.
- Approvals, memory, run records, and logs stay on your computer.
- GTM OS never writes your product context into Quiver. Quiver's own onboarding builds it.
- Jobs only propose context changes. You approve them in Quiver.

## Connect hosted Quiver

`/setup` does these steps for you. To connect a product later, type `/setup` and say "connect Quiver".

1. Sign up at [https://www.quivergtm.dev/](https://www.quivergtm.dev/). It is self-serve.
2. Finish Quiver's onboarding. It builds your context and competitor list. If you already filled in `profile/`, paste those files into the onboarding.
3. Copy your workspace URL (`https://<workspace>.quivergtm.dev`) and your Quiver API key. The key is in your Quiver workspace settings; if it has moved, check [Quiver's docs](https://www.quivergtm.dev/docs).
4. In `os.conf`, for each connected product (a hyphen in the product name becomes an underscore):
   ```
   QUIVER_acme_cloud="hosted"
   QUIVER_URL_acme_cloud="https://<workspace>.quivergtm.dev"
   ```
5. Save the key. In the Terminal app, from your `gtm-os` folder:
   ```
   system/secret set quiver-acme-cloud
   ```
6. Connect Quiver to Claude Code so job sessions can use its tools. In the Terminal app, from your `gtm-os` folder:
   ```
   claude mcp add --transport http quiver-acme-cloud "https://<workspace>.quivergtm.dev/api/mcp" --header "Authorization: Bearer $(system/secret get quiver-acme-cloud)"
   ```
   This writes the Quiver API key in plain text into your Claude Code settings file (`~/.claude.json` in your home folder). It stays on this computer and is not in the `gtm-os` folder. GTM OS keeps no keys in this repo. If you rotate the Quiver API key, save the new one with `system/secret set quiver-acme-cloud` and run this line again.
7. Check it: `system/store context acme-cloud` prints your Quiver context. Then run `system/doctor`.

Each product connects to its own workspace, so you can run one product on Quiver and another on files.

## When Quiver doesn't do what you expect

When Quiver gives a wrong answer, an error, or lacks something you want, the problem goes in `knowledge/quiver-feedback.md`, one section per problem, and becomes an issue on the public Quiver repo on GitHub (`built-for-devs/quiver`), labeled `bug` or `enhancement` plus an area such as `mcp` or `context`. Claude adds a section when it hits a Quiver problem or you say you wish Quiver did something. `system/store` adds one by itself when Quiver returns an unexpected error; sign-in and network errors are not reported, because they already come with a fix.

`QUIVER_FEEDBACK` in `os.conf` decides what happens next:

- `ask` (default): each new section shows up in `/morning` as "File this Quiver issue: <title>?", and Claude shows you the exact issue text first (kept in `state/quiver-feedback/`). Nothing is filed until you say yes.
- `auto`: new sections are filed as soon as they are saved.
- `off`: nothing is drafted or filed.

Filing needs the GitHub CLI, logged in (`gh auth login`). If it is missing, sections wait and you get the one command to run. If an issue on the same problem already exists, your details are added to it as a comment instead of opening a new one. To preview without filing: `system/quiver-feedback file --dry-run`.

**What gets sent:** the section's title, type, area, what happened, what you expected, the impact, the workaround, the date, and the line "Filed from GTM OS".

**What never gets sent:** keys and tokens, home folder paths, email addresses, your Quiver workspace address, your product and company names (from `PRODUCTS` and `profile/<product>/product.md`; they become `[product]`), names on your private denylist, and anything outside the section (memory, reports, product context). Every section is redacted first, then checked by the same leak scan that guards this repo, including your private denylist. If the scan still finds something, the section is marked `blocked` and stays on your computer until you edit it.

## Moving from files to Quiver

Existing reports in `outputs/` stay where they are. Claude can import recent ones as Quiver artifacts if you ask. From the day you connect, new reports, research, and tasks go to Quiver.

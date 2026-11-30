# Picking jobs and optional tools

Steps 3 and 4 of setup.

## Step 3. Pick jobs

Five jobs are on by default. Explain each in one line:

- `competitor-watch`: checks competitors' pages each morning and saves what changed. (Skipped with Quiver.)
- `rival-intel`: turns those changes into a short competitor brief, plus a weekly summary on Mondays.
- `community-signals`: finds conversations where your audience talks about the problem you solve, with reply drafts you can post yourself.
- `weekly-report`: one scorecard each Monday with week-over-week numbers.
- `kb-health`: tidies your knowledge base weekly and proposes fixes.

Then offer the rest, one line each: `event-brief` (a rolling 12-month events calendar with talk and sponsor deadlines), `prospect-scan` (teams that fit your audience), `sponsorships` (creators and newsletters), `social-pipeline` (LinkedIn and X drafts from your content), `content-recycle` (older pieces worth resharing), `leadership-report` (monthly summary for your manager, plus a quarterly business impact report), `os-health` (checks the system itself), `journey-audit` (walks your product as a new developer through the seven journey stages each week), `feedback-loop` (captures feedback, drafts the issues and the "you asked, we built" replies), `change-pipeline` (drafts docs and changelog notes from what merged in your repos), `competitor-deep-dive` (a hands-on teardown of one competitor each month, stage by stage against your own journey), `early-adopters` (watches your early adopter roster and advisory board, drafts check-ins and TAB agendas). Read each job's `README.md` in `jobs/<job>/` when they want more detail.

Mention that each daily job uses part of their Claude plan; fewer daily jobs is a fine start. Write their picks to `ENABLED_JOBS` in `os.conf`.

## Step 4. Optional tools

Ask whether they use any of the tools listed in `docs/connectors.md` (social listening, analytics, a CRM, meeting notes, an issue tracker). Connect at most one or two now, one at a time, following that doc. Skipping all of them is fine; every job works with the built-in web tools.

If a connector needs a secret, it goes through `system/secret set <handle>` in the Terminal app, the same way as step 2a. If they have not picked a secret manager, the default (macOS Keychain) works with no setup. `docs/setup.md` explains the 1Password CLI and Keycard options if they want one.

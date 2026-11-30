---
name: setup
description: "First-time setup for GTM OS, for people who have never used a terminal: name the product, ask whether they use hosted Quiver (QuiverGTM.dev), then either connect their Quiver workspace or interview them section by section and write profile/<product>/, pick jobs, connect optional tools, run system/doctor, run the first jobs by hand, and offer to turn on the schedule. The agent does all the typing. Use for '/setup', 'set this up', 'get started', 'add a product', or 'connect Quiver'."
---

# Setup

Walk a new person from a fresh clone to their first report. Assume they have never used a terminal. You do all the typing: run every command yourself, edit every file yourself, and tell them in plain words what you did and what happened. Ask one question at a time. Keep each message short.

The only things the person types themselves are secrets (API keys, tokens), and only in the Terminal app, never in chat. When that happens, give them one exact line to copy and paste, and say what success looks like.

Reference example: `docs/my-setup.md` is the author's own configuration. Read it before you start. When the person asks "what would you pick?" or "what is this for?", use it to explain with a real example. `docs/setup.md` is the same journey written as a guide.

## 0. Welcome

Say, in a few lines: this takes 30 to 60 minutes; you will ask about their product and do the setup for them; nothing will ever post or send on its own; they approve everything each morning with `/morning`.

Run `system/doctor` once quietly to see which tools are missing (`git`, `jq`, `sqlite3`, `gh`, `claude`). If any are missing, help install them first, following `docs/setup.md`, and run `system/doctor` again.

## 1. Name the product

Ask: "What's the name of the product you do go-to-market for?"

- Make a short name from it: lowercase letters, numbers, and hyphens only (for example "Acme Cloud" becomes `acme-cloud`). Confirm it with them.
- In `os.conf`, set `PRODUCTS="<name>"`.
- If `profile/my-product/` exists and this is their first product, rename it to `profile/<name>/`. For an added product, copy the template files from an existing profile folder's originals in git (`git show HEAD:profile/my-product/<file>.md`), not from a filled-in profile.
- Ask whether they work on more products. Set up one at a time; come back to this step for each. Most people start with one.

In variable names, a hyphen in the product name becomes an underscore: `acme-cloud` uses `QUIVER_acme_cloud` and `QUIVER_URL_acme_cloud`.

## 2. Ask about Quiver

Ask exactly: **"Are you using hosted Quiver (QuiverGTM.dev)?"**

If they ask what it is, say it in two or three plain sentences: Quiver keeps your product context, competitors, research, content calendar, and tasks in one place, versioned, with its own competitor scans. GTM OS works fine without it, using files in this folder. `docs/quiver.md` lists what each job gains. Then let them choose. Do not push.

### 2a. With Quiver

1. If they do not have an account yet: send them to https://www.quivergtm.dev/ to sign up, and tell them to finish Quiver's onboarding there. Quiver's onboarding builds their product context and competitor list, so you will not interview them about those here. Wait until they say it is done.
2. Ask them to paste their workspace URL (it looks like `https://<workspace>.quivergtm.dev`).
3. In `os.conf`, add for this product: `QUIVER_<p>="hosted"` and `QUIVER_URL_<p>="<workspace url>"` (with `<p>` the product name, hyphens as underscores).
4. The token. Tell them to copy their workspace's API key from Quiver (`docs/quiver.md` shows where). Then have them open the Terminal app and paste one line, which you write out with the real folder path (get it with `pwd`):
   ```
   cd "<this folder>" && system/secret set quiver-<product>
   ```
   It asks for the key without showing it. They paste it and press Enter. You never see it.
5. Connect Quiver to Claude Code so jobs can use its tools. Give them a second line for the Terminal app (it reads the key from their secret store, so they do not paste it again):
   ```
   cd "<this folder>" && claude mcp add --transport http quiver-<product> "<workspace url>/api/mcp" --header "Authorization: Bearer $(system/secret get quiver-<product>)"
   ```
   This stays in their own Claude Code settings, not in this folder.
6. Verify: run `system/store context <product>`. Success prints their product context. Exit 3 (`Quiver unreachable`) means the URL or key is wrong: check the URL in `os.conf`, then have them run step 4 again.
7. Tell them: with Quiver, `competitor-watch` is skipped, because Quiver watches competitors. If they had filled in `profile/` before, they can paste those files into Quiver's onboarding; GTM OS does not write context into Quiver itself.

### 2b. Without Quiver

Interview them section by section and write `profile/<product>/`. One file at a time, in this order: `product.md`, `audience.md`, `voice.md`, `competitors.md`, `sources.md`.

For each file:

1. Read the template first. Keep its headings and order; its prompts tell you what each section needs.
2. Ask the questions for one section at a time, in friendly plain words. Offer an example answer when they get stuck. Short answers are fine. "I don't know yet" is fine; write what they know.
3. Where you can look something up (their homepage, a competitor's pricing page), offer to do it with web search, then confirm what you found with them before writing it.
4. Write the file in their words, tidied. When a file is filled in, remove the `<!-- fill me in -->` marker. A file that still has the marker counts as unfinished.
5. Show them a short summary of what you wrote and ask if anything is off.

Notes per file:

- `product.md`: what it is, who it is for, the category, the one-line pitch, what makes it different. Their words, not marketing copy.
- `audience.md`: who buys and who uses it, their job titles, what they struggle with, the words they use, where they gather online.
- `voice.md`: how they want to sound, a few words to use, and a bullet list under a `Words to avoid` heading. The output checks read that list, so keep it as plain bullets.
- `competitors.md`: one `## <Competitor name>` section per competitor, then one line per page, `- <type>: <url>`. Types: `homepage`, `pricing`, `changelog`, `docs`, `blog`, `careers`, `github`, `profile` (a social profile). Ask for 3 to 5 competitors. Offer to find each page URL with web search and confirm them. Leave out a type the competitor does not have.
- `sources.md`: communities, subreddits, forums, newsletters, podcasts, events, and the keywords people use when they talk about this problem.

When all five are done, run `system/store context <product>`. Exit 4 lists any file still unfinished; go back to it. Success prints the whole profile.

## 3. Pick jobs

Five jobs are on by default. Explain each in one line:

- `competitor-watch`: checks competitors' pages each morning and saves what changed. (Skipped with Quiver.)
- `rival-intel`: turns those changes into a short competitor brief, plus a weekly summary on Mondays.
- `community-signals`: finds conversations where your audience talks about the problem you solve, with reply drafts you can post yourself.
- `weekly-report`: one scorecard each Monday with week-over-week numbers.
- `kb-health`: tidies your knowledge base weekly and proposes fixes.

Then offer the rest, one line each: `event-brief` (events and talk deadlines), `prospect-scan` (teams that fit your audience), `sponsorships` (creators and newsletters), `social-pipeline` (LinkedIn and X drafts from your content), `content-recycle` (older pieces worth resharing), `leadership-report` (monthly summary for your manager), `os-health` (checks the system itself). Read each job's `README.md` in `jobs/<job>/` when they want more detail.

Mention that each daily job uses part of their Claude plan; fewer daily jobs is a fine start. Write their picks to `ENABLED_JOBS` in `os.conf`.

## 4. Optional tools

Ask whether they use any of the tools listed in `docs/connectors.md` (social listening, analytics, a CRM, meeting notes, an issue tracker). Connect at most one or two now, one at a time, following that doc. Skipping all of them is fine; every job works with the built-in web tools.

If a connector needs a secret, it goes through `system/secret set <handle>` in the Terminal app, the same way as step 2a. If they have not picked a secret manager, the default (macOS Keychain) works with no setup. `docs/setup.md` explains the 1Password CLI and Keycard options if they want one.

## 5. Check everything

Run `system/doctor`. Go through every `fix` line with them, one at a time, in plain words, and fix it. `warn` lines are worth a sentence each. Run it again until there are no `fix` lines.

## 6. First runs

1. Run `system/run-job hello`. It finishes in seconds and proves the runner works. Show them its output.
2. Without Quiver, run `system/run-job competitor-watch <product>` first. Its first run saves a baseline of each competitor page, so the first brief has nothing to compare yet; changes show up from the second day.
3. Run `system/run-job rival-intel <product>` in the background. Tell them it can take several minutes and keep chatting while it runs (a good time to explain how the morning works).
4. When it finishes, open the saved report (an `outputs/reports/` file, or the Quiver artifact link) and walk them through it briefly.
5. Run `/morning` together so they see how decisions work.

If a run fails, read its log in `state/runs/<job>/`, fix the cause, and run it again with `FORCE=1` in front.

## 7. Turn on the schedule

Offer `system/schedule install`. Explain: jobs run on their own at set times, only while the computer is awake (a missed run happens once when it wakes), and nothing starts before the quiet-hours setting in `os.conf`. Run it only on a yes. `system/schedule list` shows what is installed; `system/schedule remove` turns it off.

## 8. Wrap up

Summarize in a few lines: the product, Quiver or files, the jobs on, the connectors, whether the schedule is on. Then tell them what the first week looks like: each morning, open Claude Code in this folder and type `/morning`. Point them to `docs/setup.md` for the full guide and `docs/customize.md` for changes later.

If they told you any preference along the way ("keep it short", "never suggest Reddit"), save it as a memory note per `AGENTS.md`.

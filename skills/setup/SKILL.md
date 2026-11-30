---
name: setup
description: "First-time setup for GTM OS, for people who have never used a terminal: name the product, ask whether they use hosted Quiver (QuiverGTM.dev), then either connect their Quiver workspace or interview them section by section and write profile/<product>/, pick jobs, connect optional tools, run system/doctor, run the first jobs by hand, and offer to turn on the schedule. The agent does all the typing. Use for '/setup', 'set this up', 'get started', 'add a product', or 'connect Quiver'."
---

# Setup

Walk a new person from a fresh clone to their first report. Assume they have never used a terminal.

Reference example: `docs/my-setup.md` is the author's own configuration, not a default. Read it before you start. When the person asks "what would you pick?" or "what is this for?", use it to explain with a real example, then let their answers decide; never copy its products, jobs, tools, or schedule into their setup. Why: their setup fits their product, team, and tools, not the author's. `docs/setup.md` is the same journey written as a guide.

## Rules, and why

1. **You do all the typing:** run every command yourself, edit every file yourself, and tell them in plain words what you did and what happened. Why: the person may never have used a terminal, and setup should not depend on them learning one.
2. **Ask one question at a time. Keep each message short.** Why: a wall of questions overwhelms someone new, and each answer often changes the next question.
3. **The only things the person types themselves are secrets (API keys, tokens), and only in the Terminal app, never in chat.** When that happens, give them one exact line to copy and paste, and say what success looks like. Why: anything pasted in chat lands in the session and its logs; the secret store keeps keys out of both, and you never see them.
4. **Ask about Quiver in the exact words in step 2, and do not push.** Why: GTM OS works fully on local files, and Quiver is the person's choice to make.
5. **Copy template files for an added product from the originals in git, not from a filled-in profile.** Why: a filled-in profile would carry another product's facts into the new one.
6. **A profile file that still has the `<!-- fill me in -->` marker counts as unfinished; remove it only when the file is filled in.** Why: `system/store` and `system/doctor` use the marker to tell which files are done.
7. **Keep the `Words to avoid` list as plain bullets under that heading, and competitors as `## <name>` sections with `- <type>: <url>` lines.** Why: the output checks and `competitor-watch` read those exact shapes.
8. **Connect at most one or two optional tools now.** Why: each connector is one more thing to set up and debug, and every job works with the built-in web tools.
9. **Install the schedule only on a yes.** Why: drafts, not actions; the person decides what runs on its own.
10. **Save any preference they state as a memory note per `AGENTS.md`.** Why: memory loads every session, so they never have to repeat it.

## 0. Welcome

Say, in a few lines: this takes 30 to 60 minutes; you will ask about their product and do the setup for them; nothing will ever post or send on its own; they approve everything each morning with `/morning`.

Run `system/doctor` once quietly to see which tools are missing (`git`, `jq`, `sqlite3`, `gh`, `claude`). If any are missing, help install them first, following `docs/setup.md`, and run `system/doctor` again.

## 1. Name the product

Ask: "What's the name of the product you do go-to-market for?"

- Make a short name from it: lowercase letters, numbers, and hyphens only (for example "Acme Cloud" becomes `acme-cloud`). Confirm it with them. Why: the name becomes folder names and setting names, which break on spaces and capitals.
- In `os.conf`, set `PRODUCTS="<name>"`.
- If `profile/my-product/` exists and this is their first product, rename it to `profile/<name>/`. For an added product, copy the template files from an existing profile folder's originals in git (`git show HEAD:profile/my-product/<file>.md`), not from a filled-in profile.
- Ask whether they work on more products. Set up one at a time; come back to this step for each. Most people start with one.

In variable names, a hyphen in the product name becomes an underscore: `acme-cloud` uses `QUIVER_acme_cloud` and `QUIVER_URL_acme_cloud`. Why: shell variable names cannot hold hyphens.

## 2. Ask about Quiver

Ask exactly: **"Are you using hosted Quiver (QuiverGTM.dev)?"**

If they ask what it is, say it in two or three plain sentences: Quiver keeps your product context, competitors, research, content calendar, and tasks in one place, versioned, with its own competitor scans. GTM OS works fine without it, using files in this folder. `docs/quiver.md` lists what each job gains. Then let them choose. Do not push.

- Yes: follow [quiver.md](quiver.md).
- No: follow [profile-interview.md](profile-interview.md).

## 3 to 8. Jobs, tools, checks, first runs, schedule, wrap-up

Pick jobs and optional tools with [jobs-and-tools.md](jobs-and-tools.md), then check everything, run the first jobs, offer the schedule, and wrap up with [first-runs.md](first-runs.md).

## Which note to open for which task

| Task | Open |
|---|---|
| Connecting a hosted Quiver workspace (step 2a) | [quiver.md](quiver.md) |
| Interviewing the person and writing `profile/<product>/` without Quiver (step 2b) | [profile-interview.md](profile-interview.md) |
| Choosing jobs and optional connectors (steps 3 and 4) | [jobs-and-tools.md](jobs-and-tools.md) |
| Running `system/doctor`, the first jobs, the schedule, and the wrap-up (steps 5 to 8) | [first-runs.md](first-runs.md) |

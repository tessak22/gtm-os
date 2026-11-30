# Setup guide

This guide takes you from nothing to your first competitor report and your first morning queue. It is written for someone who has never opened a terminal. Every command is one line you copy and paste. After each step you will see what success looks like. If a step fails, the fix is in [troubleshooting.md](troubleshooting.md).

You can also let Claude do most of this for you: finish steps 1 to 4, then type `/setup` and it walks you through the rest. This guide is the same journey written down, so you know what is happening.

## 1. What you need

- **A Mac.** Linux works too (the schedule uses cron instead of launchd), but this guide shows the Mac path.
- **A Claude subscription** (Pro or Max) or an Anthropic API account. Claude Code runs the jobs.
- **30 to 60 minutes.**
- **Optional: a hosted Quiver account** from [QuiverGTM.dev](https://quivergtm.dev). GTM OS works fully without it, using files in this folder. With it, your product context, competitors, research, content calendar, and tasks live in your Quiver workspace instead, and Quiver watches your competitors for you. [quiver.md](quiver.md) lists what each job gains. You can decide now or later.

## 2. Install Claude Code and a few tools

### Open the Terminal app

Press Command and Space together, type `Terminal`, and press Return. A window with a blinking cursor opens. This is where you paste commands. Paste with Command and V, then press Return to run it.

### Install Homebrew

Homebrew installs the other tools. Paste this and press Return:

```
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

It asks for your Mac password (the one you log in with). Nothing shows while you type it; that is normal. Press Return when you are done. It takes a few minutes.

**Success looks like:** the last lines say `Installation successful!` and then "Next steps" with two or three commands. Copy and run those commands too; they let your Terminal find Homebrew. Then check:

```
brew --version
```

You should see `Homebrew` and a version number.

### Install git, jq, and the GitHub CLI

```
brew install git jq gh
```

`sqlite3` and `curl` already come with your Mac.

**Success looks like:** no red `Error` lines. Check with:

```
git --version && jq --version && gh --version
```

Three version numbers print.

### Install Claude Code

```
curl -fsSL https://claude.ai/install.sh | bash
```

Close the Terminal window and open a new one, so it finds the new command. Then:

```
claude --version
```

**Success looks like:** a version number. The first time you run `claude` on its own, it opens your browser to sign in to your Claude account. Do that now:

```
claude
```

Sign in, then type `/exit` and press Return to leave.

## 3. Get GTM OS and open it in Claude Code

This copies GTM OS into a folder called `gtm-os` in your home folder:

```
cd ~ && git clone https://github.com/tessak22/gtm-os.git && cd gtm-os
```

**Success looks like:** `Cloning into 'gtm-os'...` and `done`. Now open it in Claude Code:

```
claude
```

From now on, "open GTM OS" means: open Terminal, run `cd ~/gtm-os`, then run `claude`. The desktop app works too: open the `gtm-os` folder in it.

When Claude Code starts in this folder, it prints a short brief of what needs you. On the first day it is nearly empty.

<a id="secrets"></a>

## 4. Choose where secrets live

Some tools need an API key, and hosted Quiver needs one too, so pick this before `/setup`. GTM OS keeps no keys in this repo. It reads them from a secret manager through one setting in `os.conf`, `SECRET_CMD`. Pick one:

**macOS Keychain (default on a Mac, nothing to install).** Leave `SECRET_CMD` empty. Save a key with `system/secret set <name>` in the Terminal app. This is the simplest choice and works with the schedule.

**On Linux** there is no Keychain, so an empty `SECRET_CMD` is an error. Use 1Password (below) or one of these, then set `SECRET_CMD` to match. `os.conf` has the same examples next to `SECRET_CMD`.

- `pass`: save a key with `pass insert gtm-os/<name>`, then set `SECRET_CMD='pass show gtm-os/{handle} | head -n 1'`.
- `secret-tool` (GNOME Keyring or KWallet): save a key with `secret-tool store --label=<name> service gtm-os account <name>`, then set `SECRET_CMD='secret-tool lookup service gtm-os account {handle}'`.

**1Password CLI (recommended if you already use 1Password).**

1. Install it:
   ```
   brew install --cask 1password-cli
   ```
2. In the 1Password app, open Settings, then Developer, and turn on "Integrate with 1Password CLI".
3. Check it works (1Password asks you to approve):
   ```
   op vault list
   ```
   You should see your vaults, such as `Private` or `Personal`.
4. In the 1Password app, save each key as an item named after its handle (for example `quiver-acme-cloud`), with the key in a field called `credential`.
5. Ask Claude to set this in `os.conf` (use your vault's name):
   ```
   SECRET_CMD='op read "op://Private/{handle}/credential"'
   ```

`system/secret set` only works with the Keychain; with 1Password you add items in the app. Scheduled jobs need 1Password unlocked when they run.

**Keycard (for sessions you start yourself).** Keycard gives a Claude Code session short-lived, scoped credentials instead of long-lived keys on disk. It does not plug into `SECRET_CMD`: Keycard reads credentials by resource URL (`keycard credential read <url>`), not by a GTM OS handle name. So keep the Keychain or 1Password as your `SECRET_CMD` for scheduled jobs, and use Keycard only for sessions you open by hand:

1. Install it, following [Keycard's coding agent guide](https://docs.keycard.ai/guides/secure-agentic-coding/):
   ```
   brew install keycardai/tap/keycard
   ```
2. Sign in and add a `keycard.toml` in this folder that lists each credential as an environment variable, as that guide shows.
3. Start Claude Code inside a Keycard session:
   ```
   keycard run claude
   ```

Inside a Keycard session those credentials are environment variables the session can read. They are short-lived and scoped, but the session can see them, unlike the keys GTM OS reads through `SECRET_CMD`. Keep GTM OS's own keys in the Keychain or 1Password.

## 5. Run /setup

In Claude Code, type:

```
/setup
```

It asks what product you do go-to-market for and turns the name into a short one (lowercase, hyphens, like `acme-cloud`). Then it asks one question: **"Are you using hosted Quiver (QuiverGTM.dev)?"**

### If you use hosted Quiver

1. Sign up at [quivergtm.dev](https://quivergtm.dev). It is self-serve.
2. Finish Quiver's onboarding there. It builds your product context (positioning, audience, voice, words to avoid) and your competitor list, so `/setup` does not ask you about those.
3. Back in Claude Code, paste your workspace URL when `/setup` asks. It looks like `https://<workspace>.quivergtm.dev`.
4. Copy your workspace's Quiver API key. It is in your Quiver workspace settings. If it has moved, check [Quiver's docs](https://quivergtm.dev/docs).
5. `/setup` gives you a line to paste into the **Terminal app** (not into Claude). It looks like this, with your real folder and product name:

   ```
   cd ~/gtm-os && system/secret set quiver-acme-cloud
   ```

   It asks for the key without showing it. Paste the key, press Return. Claude never sees it.
6. `/setup` gives you a second line for the Terminal app. It connects Quiver to Claude Code, reading the key you just saved so you do not paste it again:

   ```
   cd ~/gtm-os && claude mcp add --transport http quiver-acme-cloud "https://<workspace>.quivergtm.dev/api/mcp" --header "Authorization: Bearer $(system/secret get quiver-acme-cloud)"
   ```

   This writes the Quiver API key in plain text into your Claude Code settings file (`~/.claude.json` in your home folder). It stays on this computer and is not in the `gtm-os` folder. GTM OS keeps no keys in this repo. If you rotate the Quiver API key, save the new one with `system/secret set quiver-acme-cloud` and run this line again.
7. `/setup` checks the connection with `system/store context acme-cloud`. **Success looks like:** your product context printed back. If it says `Quiver unreachable`, the URL or key is wrong; see [troubleshooting.md](troubleshooting.md#quiver-unreachable).

With Quiver, the `competitor-watch` job is skipped, because Quiver watches your competitors and keeps the change logs.

### If you do not use Quiver

`/setup` interviews you, one section at a time, and writes five files in `profile/<your-product>/`:

- `product.md`: what it is, who it is for, the category, the one-line pitch.
- `audience.md`: who buys and uses it, what they struggle with, where they gather online.
- `voice.md`: how you want to sound, words to use, and a list of words to avoid.
- `competitors.md`: three to five competitors, each with the pages worth watching: homepage, pricing, changelog, docs, blog, careers, GitHub. Claude can look these up for you and confirm them with you.
- `sources.md`: communities, subreddits, newsletters, events, and the words people use for the problem you solve.

"I don't know yet" is a fine answer. You can edit any of these files later, or ask Claude to.

**Success looks like:** `/setup` runs `system/store context <your-product>` and prints the whole profile. If it lists `missing: profile/...`, that file still needs answers.

### Pick your jobs

`/setup` turns on five jobs by default and explains each in one line: `competitor-watch`, `rival-intel`, `community-signals`, `weekly-report`, and `kb-health`. It offers the rest too. The full list is in the [README](../README.md). Each daily job uses part of your Claude plan, so starting with these five is a good idea.

## 6. Run the doctor

In Claude Code, ask "run the doctor", or type the command yourself:

```
system/doctor
```

It prints one line per check: `ok`, `warn`, or `fix`. Each `fix` line says what to do in plain words. Ask Claude to fix each one, then run it again.

**Success looks like:** no `fix` lines. A `warn` line is worth reading but does not block you. One common warning: your schedule may use a lot of your Claude plan. Fewer daily jobs, or the cheaper model, solves it.

## 7. Run your first job by hand

Every job runs by hand with one command, schedule or not.

1. A test job that finishes in seconds and proves the runner works:
   ```
   system/run-job hello
   ```
2. Without Quiver, read your competitors' pages first. The first run saves a baseline, so there is nothing to compare yet; changes show up from the second day:
   ```
   system/run-job competitor-watch
   ```
3. Your first competitor brief. This takes several minutes:
   ```
   system/run-job rival-intel
   ```

Ask Claude to run these for you in the background so you can keep talking while they work.

**Success looks like:** a report in `outputs/reports/<year>/<month>/` (or a new artifact in your Quiver workspace), and Claude can open it for you. If the run had nothing worth reporting, it prints one quiet line instead. That is normal on day one.

Now run the morning queue:

```
/morning
```

It shows any decisions the job left, numbered. Answer in plain words: "yes to 1, skip 2". A yes becomes a task, a draft printed for you to post, or a proposed edit to your profile. Nothing posts or sends on its own.

If a job fails, `/morning` shows it first and Claude fixes it. To rerun a job the same day, put `FORCE=1` in front: `FORCE=1 system/run-job rival-intel`.

## 8. Turn on the schedule

```
system/schedule install
```

Then check what is installed:

```
system/schedule list
```

**Success looks like:** each enabled job listed with its time. `system/doctor` also reports whether the schedule matches your enabled jobs.

Jobs run only while your computer is awake. A run missed while it slept happens once when it wakes. Nothing starts before the quiet hour in `os.conf` (`QUIET_UNTIL`, 9 in the morning by default). To turn the schedule off: `system/schedule remove`.

## 9. Connect optional tools, one at a time

Every job works with Claude's built-in web search and fetch. Optional tools add richer sources: social listening, Product Hunt, your analytics, a CRM, meeting notes, an issue tracker. [connectors.md](connectors.md) lists them per job and how to connect each.

Connect one, run the job that uses it by hand, and read the report before adding the next. That way you know what each tool added.

## 10. Your first week

- **Each morning:** open GTM OS and type `/morning`. Most days take 5 to 10 minutes. Failed jobs are fixed before you see the list.
- **Day 1 and 2:** `rival-intel` is quiet or short until `competitor-watch` has two days of pages to compare. `community-signals` starts finding threads right away.
- **Monday:** the busiest morning. `weekly-report` asks for your numbers the first time (fill in `outputs/weekly-numbers.md`, or connect analytics), `kb-health` proposes tidy-ups, and `rival-intel` adds a weekly summary.
- **Through the week:** when a draft or decision misses, say why in the session ("never suggest Reddit replies for this product", "keep briefs under 300 words"). Claude saves it as a memory note and the jobs follow it from then on. [memory.md](memory.md) explains how.
- **End of week one:** turn off any job whose decisions you keep skipping, and add the ones you want. [customize.md](customize.md) shows how.

A real configuration to compare against: [my-setup.md](my-setup.md).

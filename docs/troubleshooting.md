# Troubleshooting

Start here when something looks wrong:

1. Run `system/doctor`. Each `fix` line names the problem and the next step in plain words.
2. Run `/morning`. Failed jobs show up first, and Claude fixes and reruns them.
3. Ask Claude: "why did <job> fail?" It reads the log for you.

Logs live in `state/runs/<job>/<product>/`, one file per day. The schedule's own output (for problems before a job even starts) is in `state/logs/<job>.log`.

## Installing

### `command not found: brew`

Homebrew finished, but your Terminal cannot find it yet. Scroll up in the install output to "Next steps" and run the commands listed there, then close Terminal and open a new window.

### `command not found: claude`

Close the Terminal window and open a new one. If it still fails, run the installer again:

```
curl -fsSL https://claude.ai/install.sh | bash
```

### `xcrun: error: invalid active developer path`

Your Mac needs its command line tools. Run `xcode-select --install`, click Install in the window that opens, wait for it to finish, then try again.

### `Permission denied` when running a `system/` command

The scripts lost their "can run" setting, usually from a download as a zip instead of `git clone`. From your `gtm-os` folder:

```
chmod +x system/* system/hooks/* system/checks/leak-scan system/checks/run jobs/*/*.sh
```

Better still, delete the folder and clone again as shown in [setup.md](setup.md#3-get-gtm-os-and-open-it-in-claude-code).

## Setup and the store

### Quiver unreachable

A job or `system/store context` says `Quiver unreachable: <reason>`. GTM OS stops instead of saving to local files, so nothing ends up in the wrong place.

- **Wrong URL:** check `QUIVER_URL_<product>` in `os.conf`. It is your workspace address, like `https://<workspace>.quivergtm.dev`, with no `/api/mcp` on the end.
- **Wrong or expired key:** copy a fresh key from your Quiver workspace settings (or [Quiver's docs](https://quivergtm.dev/docs) if it has moved), then save it again in the Terminal app: `system/secret set quiver-<product>`. Run the `claude mcp add` line from [quiver.md](quiver.md#connect-hosted-quiver) again too (remove the old one first with `claude mcp remove quiver-<product>`), since it holds the key.
- **No connection:** check your internet, then rerun.

Then rerun the job: `FORCE=1 system/run-job <job> <product>`.

### `missing: profile/<product>/<file>.md`

That profile file is missing or still has the `<!-- fill me in -->` marker. Jobs that need it stop with one decision instead of guessing. Ask Claude to fill it in with you ("let's finish my competitors file"), or edit it yourself and remove the marker line when done.

### `os.conf: <problem>`

A setting in `os.conf` is not valid. The message says which. Common ones: a product name with capitals or spaces (use `acme-cloud`, not `Acme Cloud`), or `QUIVER` set to something other than `off` or `hosted`.

### `secret '<name>' not found`

The key is not in your secret manager. Save it in the Terminal app: `system/secret set <name>`. On Linux, or if it says to set `SECRET_CMD`, pick a secret manager first (see [setup.md](setup.md#4-choose-where-secrets-live)). With 1Password, add an item named `<name>` with a `credential` field in the 1Password app instead (see [setup.md](setup.md#4-choose-where-secrets-live)).

### 1Password asks to unlock, or scheduled jobs fail on secrets

`op` can only read keys while 1Password is unlocked. A job that starts while it is locked fails, and `/morning` shows it. Unlock and rerun, or move the keys that scheduled jobs need to the macOS Keychain (leave `SECRET_CMD` empty and `system/secret set` each one).

### `/setup`, `/morning`, or a job skill does not show up

Claude Code finds skills through links in `.claude/skills/`, which come with the repo. Starting Claude Code in the `gtm-os` folder makes any that are missing. If a command is still missing, rebuild them, then restart Claude Code:

```
system/schedule link-skills
```

### A connector's tools are not found

Check the server is connected: `claude mcp list`. If it shows as needing sign-in, open Claude Code, type `/mcp`, and sign in. For scheduled jobs, the server name must match what the job expects (`mentiondrop`, `producthunt`, `quiver-<product>`), and tool lists in `CRM_TOOLS` or `TOOLS_<job>` must use exact tool names. See [connectors.md](connectors.md#how-connecting-works).

## Jobs and the schedule

### A job did not run

Check, in order:

- **Was the computer awake?** Jobs run only while it is. A missed daily run happens once when it wakes.
- **Quiet hours.** Nothing starts before `QUIET_UNTIL` in `os.conf`. A job that fired early waits until then.
- **Already ran today.** A daily or weekly job runs once per day per product. Rerun with `FORCE=1 system/run-job <job>`.
- **Is it enabled and installed?** It must be in `ENABLED_JOBS`, and `system/schedule list` must show it. If not, run `system/schedule install`.
- **The log.** The newest file in `state/runs/<job>/<product>/` says what happened, including skips.

### A job ran but saved nothing

It found too little to report. Most jobs end with one quiet line instead of a thin report (for example, `rival-intel` needs at least two meaningful changes). That is working as designed. On day one, `competitor-watch` only saves a baseline, so `rival-intel` has nothing to compare until day two.

### A job timed out

The run was killed after its time limit and left a failure decision. Usually a slow site or a stuck tool. `/morning` reruns it. If it keeps timing out, ask Claude to look at the log and shorten what the job fetches.

### "An output check failed"

After each run, the checks read the output for the Decisions format, your words to avoid, the job's Never lines, a source link on every decision, emails, keys, and em dashes. A failure is one decision; the report itself is saved. Say yes in `/morning` and Claude fixes the flagged lines. The details are in `state/checks/`.

### A job costs more than expected, or stopped at its spend limit

Run `system/runs summary` to see what each job cost this week and last week, then `system/runs show <job>` for the job's last run: how many turns it took and which tools it used most. A tool used far more often than usual, or a run with many more turns, usually means the job is fetching more than it needs.

- **"Stopped at its spend limit":** the run reached `MAX_BUDGET` in `os.conf` and was stopped. Raise the limit for that job alone with a line like `MAX_BUDGET_weekly_report="4.00"` (hyphens become underscores), or ask Claude to narrow what the job does. Then rerun it with `FORCE=1 system/run-job <job>`.
- **To spend less:** use a cheaper model for the job (see [customize.md](customize.md#change-the-model)), run it less often, or turn it off in `ENABLED_JOBS`.
- **Cost shows `-`:** that run had no session (some jobs do their work without Claude), or it ran before cost tracking existed, or your Claude Code is too old to report cost. Update Claude Code and the next run records it.

### Linux: the schedule does not run

On Linux, `system/schedule install` writes a marked block into your crontab. Check it with `crontab -l` and look for the `gtm-os` lines. Make sure the cron service is running on your system.

### Doctor warns the schedule may use a lot of your Claude plan

Many daily jobs times many products adds up. Turn some daily jobs off in `ENABLED_JOBS`, or use the cheaper model for them (see [customize.md](customize.md#change-the-model)).

## Memory

### Claude repeats context, or recall shows nothing

With claude-mem installed, GTM OS's recall hook stays quiet on purpose. Without it, recall only finds what has been captured so far, so it starts thin. See [memory.md](memory.md).

### Doctor warns that memory search uses simple matching

Your sqlite3 has no full-text search. Memory still saves and finds everything, but search matches words plainly instead of ranking by how well each observation fits, so recall can be less sharp. For better results, install a sqlite3 with full-text search. On macOS, run `brew install sqlite`, then put it first on your PATH (Homebrew prints the line to add to your shell profile; it looks like `export PATH="$(brew --prefix sqlite)/bin:$PATH"`). Open a new terminal and run `system/doctor` again. The next memory command builds the search index from what is already saved.

### The memory database errors

Run `system/doctor`. To keep working while you sort it out, set `MEMORY_BACKEND="none"` in `os.conf`; jobs still run but cannot dedupe against earlier runs. With Postgres, check the connection string with `system/secret set memory-postgres-url` and that `psql` is installed.

## Updating GTM OS

### `git pull` says your local changes would be overwritten

Setup edits files that come with GTM OS (`os.conf`, `profile/`, `memory/MEMORY.md`), so a plain `git pull` stops. Set your changes aside, update, then put them back. In the Terminal app, from your `gtm-os` folder:

1. Set your changes aside:
   ```
   git stash
   ```
2. Get the update:
   ```
   git pull
   ```
3. Put your changes back:
   ```
   git stash pop
   ```
4. Run `system/doctor` to check that everything still works.

**If step 3 says `CONFLICT`:** the update changed a line you had changed too. Your changes are not lost. Run `git status` to see which files are listed under "both modified". Open each one: it holds both versions between `<<<<<<<`, `=======`, and `>>>>>>>` lines. Keep the lines you want, delete the marker lines, and save. Then run `git add <file>` for each one, and `git stash drop` to clear the saved copy. Or ask Claude in a session to resolve the conflict for you; it can see both versions.

## Still stuck

Ask Claude in a session: paste the error and say what you were doing. It can read the logs, the job files, and this page. If you found a real bug in GTM OS, open an issue on the GitHub repository with the command you ran and the exact error.

# Checks, first runs, schedule, and wrap-up

Steps 5 to 8 of setup.

## Step 5. Check everything

Run `system/doctor`. Go through every `fix` line with them, one at a time, in plain words, and fix it. `warn` lines are worth a sentence each. Run it again until there are no `fix` lines.

## Step 6. First runs

1. Run `system/run-job hello`. It finishes in seconds and proves the runner works. Show them its output.
2. Without Quiver, run `system/run-job competitor-watch <product>` first. Its first run saves a baseline of each competitor page, so the first brief has nothing to compare yet; changes show up from the second day.
3. Run `system/run-job rival-intel <product>` in the background. Tell them it can take several minutes and keep chatting while it runs (a good time to explain how the morning works).
4. When it finishes, open the saved report (an `outputs/reports/` file, or the Quiver artifact link) and walk them through it briefly.
5. Run `/morning` together so they see how decisions work.

If a run fails, read its log in `state/runs/<job>/`, fix the cause, and run it again with `FORCE=1` in front.

## Step 7. Turn on the schedule

Offer `system/schedule install`. Explain: jobs run on their own at set times, only while the computer is awake (a missed run happens once when it wakes), and nothing starts before the quiet-hours setting in `os.conf`. Run it only on a yes. `system/schedule list` shows what is installed; `system/schedule remove` turns it off.

## Step 8. Wrap up

Summarize in a few lines: the product, Quiver or files, the jobs on, the connectors, whether the schedule is on. Then tell them what the first week looks like: each morning, open Claude Code in this folder and type `/morning`. Point them to `docs/setup.md` for the full guide and `docs/customize.md` for changes later.

If they told you any preference along the way ("keep it short", "never suggest Reddit"), save it as a memory note per `AGENTS.md`.

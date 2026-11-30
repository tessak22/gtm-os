# Check the job, then turn it on

## Check it

1. Run `system/checks/leak-scan jobs/<name>` and fix anything it flags.
2. Run `system/review --paths "jobs/<name>/**"`. Fix each finding and run it again until it prints no findings.
3. Do a test run: `FORCE=1 system/run-job <name> <product>`, in the background if it may take a while. Open the report with the person and ask if it is what they wanted. Adjust the `SKILL.md` and run again until they are happy.

## Turn it on (only on a yes)

Ask: "Want this to run on its schedule?"

- Yes: add the name to `ENABLED_JOBS` in `os.conf`, then run `system/schedule install` (it also links the job so Claude Code can find it). Confirm with `system/schedule list`.
- No: leave it off. It still runs by hand any time with `system/run-job <name>`.

Tell them where it lives (`jobs/<name>/`) and that `/morning` will show its decisions. If they stated a preference along the way, save it as a memory note per `AGENTS.md`.

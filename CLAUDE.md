@AGENTS.md

## Claude Code notes

- Shared skills live in `skills/` and job skills in `jobs/<job>/`. Claude Code finds them through `.claude/skills/` links that `system/schedule link-skills` keeps current. The links are committed, so a fresh clone has every skill on its first session; after adding a skill or job, run `system/schedule link-skills` and commit the new link. Never edit the links by hand.
- Start of session: the `SessionStart` hook prints the state-of-work brief. Lead with what it says needs the person.
- Hooks in `.claude/settings.json` capture edits, session summaries, and recall into the memory database. Do not disable them to save time.
- Commands that need a secret typed in (`system/secret set <handle>`) need a real terminal. Ask the person to run them in the Terminal app, with the exact line to paste. Never ask for a token in chat.
- Long jobs (`system/run-job`) can take many minutes. Run them in the background and keep talking with the person.
- The person's daily entry points: `/setup` once, `/morning` each day, `/add-a-job` to grow the system.

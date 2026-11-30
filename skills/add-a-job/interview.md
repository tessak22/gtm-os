# Interview: what the job should do

Ask, one at a time, with an example answer when they get stuck:

1. **What should it do?** One or two sentences in their words. ("Every Friday, find podcasts that interviewed founders in our space and suggest three to pitch.")
2. **How often, and when?** Daily at a time, weekly on a day and time, or every N minutes (rare). Suggest a time after the existing jobs (see `SCHEDULE` lines in `jobs/*/job.sh`) and after the quiet hours in `os.conf`.
3. **What does it read?** The web, the product context, past reports, a connector they already set up (`docs/connectors.md`).
4. **What makes a result worth reporting?** This sets the threshold for the silent rule ("fewer than 2 new podcasts: stay quiet").
5. **What should it ask you to approve?** These become its decisions. Each must be a task, a draft they post themselves, or a proposed profile change.
6. **What must it never do or say?** Words, claims, sources to avoid. These become `Never:` lines.
7. **Which products?** One, or all of them.

Pick a short name with them: lowercase letters, numbers, and hyphens (`podcast-scout`). It must not match an existing folder in `jobs/` or `skills/`.


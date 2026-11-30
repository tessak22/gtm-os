---
name: add-a-job
description: "Walks the person through creating a new scheduled job: interviews them about what it should do, how often, what it reads, and what it must never do; creates jobs/<name>/ from the jobs/hello template with job.sh, SKILL.md, expectations.md, and README.md filled in; runs an independent review and a test run; and adds it to the schedule only on a yes. Use for '/add-a-job', 'make a new job', 'automate this every week', or 'can this run on its own'."
---

# Add a job

Help the person turn a repeated task into a job. They may not be technical: you write every file and run every command, and explain each step in a sentence. Ask one question at a time.

A job drafts and proposes; it never acts. If what they describe would post, publish, send, spend, or merge, say so plainly and shape it into a job that drafts the thing and raises a decision instead.

## 1. Interview

Ask, one at a time, with an example answer when they get stuck:

1. **What should it do?** One or two sentences in their words. ("Every Friday, find podcasts that interviewed founders in our space and suggest three to pitch.")
2. **How often, and when?** Daily at a time, weekly on a day and time, or every N minutes (rare). Suggest a time after the existing jobs (see `SCHEDULE` lines in `jobs/*/job.sh`) and after the quiet hours in `os.conf`.
3. **What does it read?** The web, the product context, past reports, a connector they already set up (`docs/connectors.md`).
4. **What makes a result worth reporting?** This sets the threshold for the silent rule ("fewer than 2 new podcasts: stay quiet").
5. **What should it ask you to approve?** These become its decisions. Each must be a task, a draft they post themselves, or a proposed profile change.
6. **What must it never do or say?** Words, claims, sources to avoid. These become `Never:` lines.
7. **Which products?** One, or all of them.

Pick a short name with them: lowercase letters, numbers, and hyphens (`podcast-scout`). It must not match an existing folder in `jobs/` or `skills/`.

## 2. Create the folder

Copy the template: `cp -R jobs/hello jobs/<name>`. Read every file in the copy, then rewrite each one:

- **`job.sh`:** keep the template's structure. Set `SCHEDULE` (`daily HH:MM`, `weekly <0-6> HH:MM` with 0 as Sunday, or `every <minutes>`), `PROMPT` (load `job-conventions`, then this job's `SKILL.md`, for the product in `GTM_PRODUCT`), and `ALLOWED_TOOLS` (only what step 1 named: web search and fetch, `Bash(system/fetch *)` for public JSON (never raw `curl`), `Bash(gh search *)`, `Bash(system/store *)`, `Bash(system/memory *)`, and a connector's read-only tools). Scope reads to the repo paths the job uses, such as `Read(skills/**)`, `Read(jobs/<name>/**)`, `Read(profile/**)`, `Read(outputs/**)`, and `Glob(./**)` and `Grep(./**)`; never a bare `Read`, `Glob`, or `Grep`. The runner adds the store tools for files or Quiver mode itself. Remove `NO_SESSION` from the template; a real job needs a session. Add `NEEDS_SECRETS` only if a `PRE` step needs a key, and fetch it inside `PRE`, never in the session.
- **`SKILL.md`:** front matter with `name: <name>` and a one-paragraph `description`. Then the steps in plain words: what to gather, how to judge it, the threshold, the report sections, and the decisions it may raise. Point to `job-conventions` for store, dedupe, voice, silent rule, and the Decisions format instead of repeating them.
- **`expectations.md`:** three kinds of lines the checks and reviewer read:
  - `Do: ...` what every run must do.
  - `Expect: ...` what a good report looks like.
  - `Never: ...` what it must never do or say. Put a banned literal phrase in backticks; the checks fail any report that contains it.
- **`README.md`:** what it does, when it runs, what it needs, and a short sample of its output, for a person browsing the folder.

## 3. Check it

1. Run `system/checks/leak-scan jobs/<name>` and fix anything it flags.
2. Run `system/review --paths "jobs/<name>/**"`. Fix each finding and run it again until it prints no findings.
3. Do a test run: `FORCE=1 system/run-job <name> <product>`, in the background if it may take a while. Open the report with the person and ask if it is what they wanted. Adjust the `SKILL.md` and run again until they are happy.

## 4. Turn it on (only on a yes)

Ask: "Want this to run on its schedule?"

- Yes: add the name to `ENABLED_JOBS` in `os.conf`, then run `system/schedule install` (it also links the job so Claude Code can find it). Confirm with `system/schedule list`.
- No: leave it off. It still runs by hand any time with `system/run-job <name>`.

Tell them where it lives (`jobs/<name>/`) and that `/morning` will show its decisions. If they stated a preference along the way, save it as a memory note per `AGENTS.md`.

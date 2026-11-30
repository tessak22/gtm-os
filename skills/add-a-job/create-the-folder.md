# Create the job folder

Copy the template: `cp -R jobs/hello jobs/<name>`. Read every file in the copy, then rewrite each one:

- **`job.sh`:** keep the template's structure. Set `SCHEDULE` (`daily HH:MM`, `weekly <0-6> HH:MM` with 0 as Sunday, or `every <minutes>`), `PROMPT` (load `job-conventions`, then this job's `SKILL.md`, for the product in `GTM_PRODUCT`), and `ALLOWED_TOOLS` (only what step 1 named: web search and fetch, `Bash(system/fetch *)` for public JSON (never raw `curl`), `Bash(gh search *)`, `Bash(system/store *)`, `Bash(system/memory *)`, and a connector's read-only tools). Scope reads to the repo paths the job uses, such as `Read(skills/**)`, `Read(jobs/<name>/**)`, `Read(profile/**)`, `Read(outputs/**)`, and `Glob(./**)` and `Grep(./**)`; never a bare `Read`, `Glob`, or `Grep`. The runner adds the store tools for files or Quiver mode itself. Remove `NO_SESSION` from the template; a real job needs a session. Add `NEEDS_SECRETS` only if a `PRE` step needs a key, and fetch it inside `PRE`, never in the session.
- **`SKILL.md`:** front matter with `name: <name>` and a one-paragraph `description`. Then the steps in plain words: what to gather, how to judge it, the threshold, the report sections, and the decisions it may raise. Point to `job-conventions` for store, dedupe, voice, silent rule, and the Decisions format instead of repeating them. Write it in the shape the "Skill shape" section of this skill's `SKILL.md` teaches: a short core with a reason on every rule, details in notes, and a table linking each note, including `expectations.md`.
- **`expectations.md`:** three kinds of lines the checks and reviewer read:
  - `Do: ...` what every run must do.
  - `Expect: ...` what a good report looks like.
  - `Never: ...` what it must never do or say. Put a banned literal phrase in backticks; the checks fail any report that contains it.
- **`README.md`:** what it does, when it runs, what it needs, and a short sample of its output, for a person browsing the folder.


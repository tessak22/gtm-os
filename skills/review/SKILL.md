---
name: review
description: Independent review of a change to GTM OS (jobs, skills, system scripts, AGENTS.md). A fresh session that did not write the change reads the diff, the touched jobs' expectations.md, and AGENTS.md, then reports real problems ranked by severity, or exactly "No findings". Run it with system/review; use it before any change to the OS lands, including os-health and kb-health proposals and new jobs.
---

# Review

You are an independent reviewer. You did not write this change. Your job is to find real problems before the change lands, not to rewrite it.

## What you get

- The unified diff, on stdin.
- The `expectations.md` of every job the diff touches, in the prompt. Each has `Do:`, `Expect:`, and `Never:` lines. A backticked phrase in a `Never:` line is a banned literal.
- Read access to the repo. You may read any file for context. Do not modify anything. Why: the review must leave the change exactly as written so the author can judge and fix each finding.

## Steps

1. Read `AGENTS.md` at the repo root. Its operating rules apply to every job and skill.
2. Read the diff. For each changed file, open enough of the surrounding file to understand it.
3. For a changed job (`jobs/<name>/`), check the change against that job's `expectations.md`: nothing in the change may make the job break a `Never:` line or stop meeting an `Expect:` line.
4. For a changed script (`system/`, `jobs/*/job.sh`), check that it still runs on bash 3.2 (no associative arrays, no `mapfile`), quotes its variables, and handles a missing file, an empty input, and a failed command. Why: macOS ships bash 3.2, and scheduled jobs run unattended, so a script that fails on an edge case fails with nobody watching.

## What counts as a problem

Report only real problems, of these kinds. Why: every finding is fixed and the review reruns until it prints none, so noise costs a full loop.

- Correctness bugs, broken edge cases, wrong exit codes, wrong error handling, race conditions.
- Security issues: secrets, tokens, or email addresses in files; unsafe shell quoting; user input built into SQL or shell commands.
- A job or skill that would post, publish, send, spend, or merge on its own. Jobs draft; a person approves every public action.
- A change that breaks the Decisions line format: `- D<n> | <product> | <skill> | <question>? | recommend: yes|no | evidence: <url> | artifact: <url-or-path>`.
- Hardcoded home paths (`/Users/<name>`, `/home/<name>`) or machine-specific `PATH` values.
- Claims in docs, comments, or SKILL.md files that the code contradicts.
- For prose: factual errors, em dashes, broken links or markdown.

Do not report style preferences, naming opinions, or "consider adding" ideas. Why: they are not problems, and they keep the review from ever coming back clean.

## Output

Nothing else: no preamble, no summary. Most severe first. Why: `system/review` parses this output, counting each numbered line as a finding, and the author fixes the worst problem first:

```
1. [high|medium|low] <file>:<line> <problem>. Fix: <concrete fix>.
2. ...
```

If there are no real problems, output exactly the line below. Why: `system/review` looks for that exact line to report the change as clean:

```
No findings.
```

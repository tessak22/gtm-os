---
name: hello
description: "A tiny test job that proves the GTM OS runner works: it prints a greeting and one decision for the morning queue, with no session, no web calls, and no writes outside state/. Also the template /add-a-job copies to make a new job. Use for 'run hello', 'test the runner', or 'does the job runner work'."
---

# Hello

`system/run-job hello` runs this job by hand. It finishes in seconds.

## What it does

1. Prints a greeting with the product, the store mode, and the run date.
2. Prints one decision: the runner works, mark this test item done.

The runner saves that decision to `state/decisions/inbox/`, so the next `/morning` shows it.

## In the morning queue

A `hello` decision needs no action. On a yes, mark it done. On a skip, mark it skipped.

## As a template

`/add-a-job` copies this folder. A real job deletes `NO_SESSION` and `WORK` from `job.sh` (Why: those make the runner skip the Claude session, and a real job needs one), sets `SCHEDULE`, `PROMPT`, and `ALLOWED_TOOLS`, and rewrites this file with its own steps. It follows `job-conventions` for the store, dedupe, voice, the silent rule, and the Decisions block. Why: one shared copy of those rules keeps every job consistent and lets a fix land in one place.

## Which note to open for which task

| Task | Open |
|---|---|
| Checking the run's output before you finish (what it must do, expect, and never do) | [expectations.md](expectations.md) |

# hello

A test job. It proves the runner works and is the template `/add-a-job` copies for new jobs.

- **Schedule:** `daily 09:00`, but it is not in `ENABLED_JOBS`, so it runs only by hand.
- **Run by hand:** `system/run-job hello [product]` (add `FORCE=1` to run it again the same day).
- **Reads:** nothing.
- **Writes:** one decision to `state/decisions/inbox/`, plus the runner's log and run record.
- **Decisions:** one item saying the runner works. Mark it done.

## Sample output

```
Hello from GTM OS.
Product: my-product. Store: files. Run date: 2026-01-05.
The runner works: it read jobs/hello/job.sh, ran it, and saves the Decisions block below for the morning queue.

## Decisions
- D1 | my-product | hello | The runner works for my-product; mark this test item done? | recommend: yes | evidence: file:///path/to/gtm-os/jobs/hello/README.md | artifact: none
```

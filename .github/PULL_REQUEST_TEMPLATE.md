## What changed

## Why

## Checks

- [ ] `bats tests/` passes
- [ ] `shellcheck` is clean on every Bash file in `system/` and `jobs/` (the command is in CONTRIBUTING.md)
- [ ] `system/checks/leak-scan` is clean: no keys, emails, home paths, or real names
- [ ] No em dashes (`git grep -n "$(printf '\342\200\224')"` prints nothing outside the em dash rule and test fixtures)
- [ ] Docs updated: `README.md`, the job's `README.md`, and the page in `docs/` that covers the change
- [ ] For a change to `jobs/`, `skills/`, `system/`, or `AGENTS.md`: `system/review` or `system/gate <name>` result pasted below
- [ ] Nothing new posts, publishes, sends, spends, or merges without a yes in `/morning`

## Review result

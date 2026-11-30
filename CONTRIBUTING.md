# Contributing to GTM OS

Thanks for helping. GTM OS is mostly Markdown and Bash: jobs, skills, and the scripts in `system/` that run them. Most changes are a job's instructions, a skill, or a doc.

Read [AGENTS.md](AGENTS.md) first. It holds the rules every agent in this repo follows, and every contribution keeps them:

- Nothing posts, publishes, sends, spends, or merges on its own. Jobs draft and raise decisions; the person approves in `/morning`.
- Product context comes from the store (`system/store context <product>`), never from memory or an old report.
- Facts with links. No invented numbers, quotes, or sources. No em dashes.

## Run the checks

You need `bats`, `shellcheck`, `jq`, and `sqlite3` (`brew install bats-core shellcheck jq` on macOS; `sudo apt-get install bats shellcheck jq sqlite3` on Debian or Ubuntu). CI runs these same steps on macOS and Linux for every push and pull request.

```
bats tests/
```

The test suite. Tests use fake harnesses and fake `curl`, so they make no network calls and spend nothing. Run one file with `bats tests/<name>.bats`.

```
GTM_SQLITE_NO_FTS=1 bats tests/memory.bats tests/hooks.bats tests/doctor.bats
```

The memory tests again with full-text search turned off, as on sqlite builds that lack it.

```
shellcheck -x $( { grep -rlE '^#!/usr/bin/env bash' system jobs; ls system/lib/*.sh system/memory.d/*.sh system/store.d/*.sh system/schedule.d/*.sh system/checks/rules/*.sh jobs/*/job.sh; } 2>/dev/null | sort -u)
```

Shellcheck, on every Bash file in `system/` and `jobs/`, the same list CI uses in [.github/workflows/ci.yml](.github/workflows/ci.yml). It should print nothing.

```
system/checks/leak-scan
```

The leak scan. It looks for home folder paths, email addresses, and key shapes from `system/checks/leak-patterns.txt`, plus private names from a denylist kept outside the repo (`~/.config/gtm-os/leak-denylist.txt` locally, the `LEAK_DENYLIST` secret in CI). It exits 0 when clean.

```
git grep -n "$(printf '\342\200\224')" -- . ':!system/checks/rules/em-dash.sh' ':!tests/fixtures/**'
```

The em dash rule: this should print nothing. GTM OS writes in plain sentences, and the output checks fail any report with an em dash, so the repo holds itself to the same rule. Use a colon, a comma, parentheses, or two sentences.

## Never commit secrets or personal data

GTM OS is a public copy of a system people run on their real work, with real products, people, and keys nearby. The leak scan exists because one stray path, email, or customer name in a commit is public for good. Before you open a pull request:

- No API keys, tokens, or connection strings anywhere, including tests and fixtures. Scripts read secrets through `system/secret` and `SECRET_CMD`; nothing else holds them.
- No real names, emails, or handles of customers or users. Use made-up products (Acme Cloud, Northwind Edge) and `example.com` URLs in examples and evals.
- Nothing from `state/` or `outputs/`. Both are gitignored; keep it that way.
- If the leak scan flags a term that belongs in the repo, add a line to `system/checks/leak-allowlist.txt` (`<path glob><TAB><term>`) and say why in the pull request.

## Third-party content

GTM OS ships only skills and text its author and contributors wrote. Do not copy content from courses, books, purchased frameworks, or other people's skill packs, even paraphrased closely. Link to the source instead and add a line to [skills/THIRD-PARTY.md](skills/THIRD-PARTY.md) saying what was left out, why, and where to get it. Write your own rules in your own words, or leave the method out.

## Add a job

The easiest path is to open the repo in Claude Code and type `/add-a-job`. The [add-a-job skill](skills/add-a-job/SKILL.md) interviews you, writes the folder from the `jobs/hello` template, runs the leak scan and an independent review, and test-runs the job before it goes on the schedule. If you write one by hand, follow the same contract.

Every job is one folder, `jobs/<name>/`, where the name is lowercase letters, numbers, and hyphens and does not match any folder in `jobs/` or `skills/`. It holds:

| File | What it holds |
|---|---|
| `job.sh` | Sourced by `system/run-job`. Sets `SCHEDULE` (`daily HH:MM`, `weekly <0-6> HH:MM` with 0 as Sunday, or `every <minutes>`), `PROMPT`, and `ALLOWED_TOOLS`. Optional: `PRE` and `POST` functions, `NEEDS_SECRETS`, `JOB_TIMEOUT`, `FAIL_HINT`, `RUN_ONCE=1`, or `NO_SESSION=1` with a `WORK` function. The full list is at the top of `system/run-job`. |
| `SKILL.md` | The job's instructions, in the skill shape below. |
| `expectations.md` | `Do:`, `Expect:`, and `Never:` lines. The output checks and the reviewer read them. |
| `README.md` | What it does, its schedule, what it needs, and a sample of its output. |
| `evals/` | Optional worked examples: `case-*.md` files and an `expected.md`, run with `system/eval <name>`. |

Grant only the tools the job needs, scoped to the paths it uses: never a bare `Read`, `Glob`, or `Grep`, never raw `curl` (use `system/fetch` for public pages), and secrets only inside `PRE`. Every job reads [skills/job-conventions/SKILL.md](skills/job-conventions/SKILL.md) and ends with a Decisions block in that format.

Before you open the pull request, run `system/gate <name>`. It runs an independent review in a fresh Claude session and the job's evals, and passes only when both are clean. Add the job to the table in `README.md`, with the cadence taken from its `SCHEDULE`.

## The skill shape

Every `SKILL.md`, for jobs and for skills in `skills/`, follows one shape. [skills/knowledge/SKILL.md](skills/knowledge/SKILL.md) is the model.

- **`SKILL.md` is always read**, so it stays under 6,000 bytes. It says what the skill is for, lists its rules with a short "Why:" after each, and ends with a `## Which note to open for which task` table.
- **Notes are opened only when needed.** Procedures, formats, long tables, and examples go in sibling `.md` files, each linked from that table.
- **Scripts are run, never read.** Fixed steps go in scripts; judgment goes in notes.

[tests/skill-shape.bats](tests/skill-shape.bats) checks the size, that every linked note exists, that every note is linked, and that the table is there.

## Pull requests

- Keep each pull request to one change, and say what it changes and why.
- Update the docs that describe what you changed: `README.md`, the job's `README.md`, and the page in `docs/` that covers it.
- A change to `jobs/`, `skills/`, `system/`, or `AGENTS.md` gets an independent review with `system/review` (or `system/gate` for a job or skill). Paste the result into the pull request.
- Fill in the checklist in the pull request template.

Problems or wishes for hosted Quiver belong on the [Quiver repo](https://github.com/built-for-devs/quiver/issues), not here.

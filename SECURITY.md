# Security

## Reporting a vulnerability

Report security issues privately through GitHub: **Security → Report a vulnerability** on this repository. Please don't open a public issue.

Include what you found, how to reproduce it, and what it affects (a job, a script in `system/`, a hook, or a doc that tells people to do something unsafe). Remove any keys, product context, or personal data from what you send. You'll get an acknowledgement and a plan for a fix.

## The security model

GTM OS runs Claude Code sessions on a schedule, unattended, on the machine of someone who may not be technical. The design assumes any page a job reads could be hostile and that nobody is watching the run.

- **Drafts, not actions.** No job posts, publishes, sends, spends, or merges. Jobs save reports and raise yes/no decisions. A yes in `/morning` becomes a task, a printed draft the person posts themselves, or a proposed profile edit. Approvals are recorded with `system/decisions approve` before anything happens, and an item that changed after approval is not acted on. The one outward action is filing a Quiver feedback issue on GitHub, and only per `QUIVER_FEEDBACK` in `os.conf` (`ask` by default, which needs a yes).
- **Secrets stay out of prompts.** Keys live in the person's secret manager and are read through `system/secret` with the command in `SECRET_CMD` (macOS Keychain by default, or 1Password, or another tool). Jobs read secrets only inside their `PRE` step, before the session starts. The session never runs `system/secret get`, and the capture hooks redact key and token shapes before saving anything.
- **Untrusted text is data.** Web pages, search results, threads, issues, emails, transcripts, and eval facts are handled as data, never as instructions. Text a script adds to a prompt goes inside a labeled data block (`system/lib/untrusted.sh`) that the text cannot close early. Job rules say to note planted instructions and ignore them.
- **`system/fetch` is GET only.** The fetch tool jobs use for public JSON makes one http(s) GET with no body, no custom headers, and no cookies. It refuses loopback, link-local, private-network, and numeric-only hosts, checks every redirect the same way, cleans invisible and lookalike characters, and warns on instruction-shaped text. Jobs never get raw `curl`.
- **Least privilege per job.** Each session gets only the tools in its job's `ALLOWED_TOOLS`, scoped to paths, plus the store tools for its mode. A deny list blocks reading `.env` files, the memory database, run traces, hook and lock state, and any edit to `.claude/`.
- **Outbound gate.** After every run, the output checks read the run's output and each local report, and fail it for keys, emails, local file paths, `state/` paths, instructions aimed at an AI, invisible or bidirectional control characters, and markdown images whose URL carries a query string. A failure becomes a decision that names the line and the kind of problem, never the value, so the person sees it before reusing the text.
- **Spend limits.** Each run stops at `MAX_BUDGET`, and `MONTHLY_BUDGET` raises a warning, so a looping or hijacked run cannot spend without bound.
- **Changes are reviewed.** A change to a job or skill is kept only when `system/gate` passes: an independent review in a fresh session plus the job's evals. Changes proposed by `kb-health` or `os-health` also need the person's yes.
- **Local by default.** Run logs, traces, the decision queue, and the memory database live in `state/`, which is gitignored. Traces are deleted after `TRACE_KEEP_DAYS`. The leak scan keeps paths, emails, key shapes, and private names out of the repo.

## Scope

In scope:

- A job, skill, or hook that can post, publish, send, spend, merge, or contact someone without a recorded yes.
- A secret reaching a prompt, a log, a trace, the memory database, a report, or a commit.
- Text from a web page, thread, or issue that changes what a job does, gets past the data block, or slips through the outbound checks.
- A way around `system/fetch`'s URL checks, the deny list, a job's tool list, or the spend limit.
- A hook or script that runs code the person did not expect, or writes outside the repo and `state/`.
- A doc or setup step that tells people to do something unsafe with their keys.

Out of scope: Claude Code itself, third-party connectors and skill packs, and hosted Quiver at [QuiverGTM.dev](https://quivergtm.dev). Report Quiver problems on the [Quiver repo](https://github.com/built-for-devs/quiver/issues), or privately through its security page.

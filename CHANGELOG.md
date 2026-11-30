# Changelog

## v0.1.0 (2026-11-30)

The first release. GTM OS runs go-to-market for a developer tool from a folder on your own computer, with Claude Code doing the work and you approving every step each morning.

### Setup

- `/setup` in Claude Code interviews you about your product, audience, voice, and competitors, writes your profile, picks your jobs, and runs the first ones with you. You never have to type a command yourself.
- Works fully on local files. Hosted Quiver from [QuiverGTM.dev](https://quivergtm.dev) is optional.
- `system/doctor` checks the setup and names each fix in plain words.
- Secrets stay in the macOS Keychain, 1Password, or a command you choose. Claude never sees them.

### Scheduled jobs

Each job ends with a short list of yes/no decisions for the morning queue. Five are on by default (`competitor-watch`, `rival-intel`, `community-signals`, `weekly-report`, `kb-health`). Every other job is off until you turn it on.

- Competitors: daily page snapshots, a daily brief with a Monday summary, and a monthly hands-on teardown.
- Community: threads from people who fit your audience, with reply drafts you post yourself.
- Reporting: a weekly report built on the Five Key Numbers and the seven developer journey stages, and monthly and quarterly leadership reports.
- Journey: a weekly walk of your product as a brand-new developer, each stage scored and timed.
- Feedback and changes: feedback turned into records and drafted issues, and merged product changes turned into drafted docs and changelog notes.
- Pipeline and reach: prospects, sponsorships, a 12-month events and CFP calendar, social drafts, content reuse, and an early adopter and advisory board tracker.
- Upkeep: weekly checks of your notes and of the system itself.

### Skills you run by hand

`/morning` for the decision queue, `/add-a-job` to build a new job with you, and skills for blog posts, editing, content publishing and performance, teardowns, tracking plans, journey metrics, strategy and targets, dogfooding, developer evaluations, "you asked, we built" roundups, revenue influence, docs audits, changelogs, and READMEs.

### Safety

- Drafts, not actions: nothing posts, publishes, sends, spends, or merges on its own.
- Each job can use only the tools it lists. Text from web pages is treated as data, never as instructions.
- Every report is checked before it reaches you: decision format, words to avoid, a source link on every decision, no emails or keys.
- Run logs, the decision queue, and the memory database stay on your machine and are never committed.

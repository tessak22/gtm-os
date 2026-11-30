# My setup

This is how I run my own copy, as a worked example. `/setup` reads this page when you ask "what would you pick?", so it is written to be useful as a reference, not as a recommendation to copy all of it. Start with the five default jobs and grow from there.

## What I work on

I lead DevRel and go-to-market at Mozilla for two developer products:

- **A web data API** that lets a model research live sources, extract the data it needs, and automate web tasks.
- **A hosted cloud browser for agents**, plus a related browser product for agents that I cover in the same workspace.

So I run two products, each with its own hosted Quiver workspace. Every job runs once per product and the morning queue groups decisions by product.

My copy is older than GTM OS and has grown jobs specific to my products. GTM OS is the clean version of it. Where my copy does something GTM OS does differently, I say so.

## My week

Quiet hours end at 9:00. Every scheduled job runs between 9:00 and 10:00, and my morning queue runs at 10:00, so everything has finished by the time I look.

**Every day**

| Time | Job | What it does for me |
|---|---|---|
| 9:00 | rival-intel | Competitor brief per product from Quiver's competitor scans |
| 9:10 | community-signals | Threads worth answering, with reply drafts I post myself |
| 9:20 | feedback capture | New product feedback from meeting notes and public feedback issues, saved to Quiver |
| 9:25 | content-recycle | Published posts due for a second life (I run it daily; the GTM OS default is weekly) |
| 9:30 | feedback close | Checks routed feedback for shipped work and drafts the reply to the person who raised it |
| 9:50 | merge-ready | Lists pull requests that passed review and every check, one decision each |

**All day**

| Every | Job | What it does for me |
|---|---|---|
| 60 minutes | change pipeline | When product code merges, drafts the docs PR and the changelog PR |
| 120 minutes | content distribute | Prepares approved posts for the website and builds a distribution kit when a post goes live |

**Weekly**

| When | Job | What it does for me |
|---|---|---|
| Mon 9:05 | competitor-teardown | A hands-on teardown of one competitor per product, first Monday of the month |
| Mon 9:20 | kb-health | Tidies the knowledge base and proposes fixes |
| Mon 9:30 | os-health | Checks the system itself |
| Mon 9:35 | feedback trends | Groups the week's feedback by theme for the product teams |
| Mon 9:40 | event-brief | Events and CFPs where developers building agents gather |
| Mon 9:45 | weekly-report | The Monday scorecard per product |
| Mon 9:50 | leadership-report | Monthly review, first Monday of the month |
| Mon 9:55 | leadership-report (quarterly) | Quarterly business impact report, first Monday of each quarter |
| Tue 9:05 | journey audit | Walks the new-developer journey for both products and times each stage |
| Tue 9:40 | prospect-scan | Teams that fit each product's audience |
| Wed 9:40 | sponsorships | Creators and newsletters worth sponsoring |
| Wed 9:45 | early adopters | Refreshes the early adopter program records for the cloud browser |
| Thu 9:40 | social-pipeline | LinkedIn and X drafts from the content calendar |
| Fri 9:30 | content-performance | Last week's results per post and per channel |

GTM OS ships the journey audit, the feedback loop (as one job, `feedback-loop`), and the change pipeline as jobs, off by default. My copies go further because of how my team works: my journey audit signs up a throwaway test account and runs the quickstart code, my feedback loop files issues and posts replies after my yes, and my change pipeline opens docs and changelog pull requests for review. The GTM OS versions draft those steps and leave the filing, posting, and merging to you. GTM OS also ships the monthly competitor teardown (as `competitor-deep-dive`), the quarterly business impact report (as a mode of `leadership-report`), and early adopters (as `early-adopters`, reading a roster you keep on your computer instead of my CRM). Merge-ready is specific to how my team works and is not in GTM OS.

My copy offers a merge as a decision when a pull request in an allowlisted repo has passed an independent review and every check. It merges only on my yes. GTM OS does not ship that: it never merges.

## Connectors

- **Hosted Quiver**, two workspaces. Context, competitors, research, the content calendar, tasks, and every report live there. `competitor-watch` is off for both products because Quiver watches competitors, alongside Rival, my own competitor tracking app.
- **MentionDrop** for social listening in `community-signals` and `rival-intel`.
- **Product Hunt** for launches and comment threads.
- **Granola** for meeting notes. Feedback capture reads it.
- **PostHog** for product analytics in `weekly-report`, `leadership-report`, and `content-performance`.
- **Linear** for routing product feedback to engineering. Docs and integration feedback goes to GitHub issues.
- **Airtable and Attio** as CRMs: one for each product. `prospect-scan` searches the right one before it adds anyone.
- **GitHub** (`gh`) for searches, docs and changelog PRs, and feedback replies.

## My morning

A scheduled Claude Code thread in T3 runs at 10:00 on weekdays and runs the morning queue. By the time I open it, failed jobs have been fixed and rerun. I read the list, answer in one line ("yes to 1 through 4, skip 5"), and it files the tasks, prints the drafts I post myself, and carries out the rest of what I approved.

On weekends nothing waits for me. Open items carry forward to Monday.

## Memory

- **claude-mem** captures what every session works on and brings back related past work when I start something new. With it installed, GTM OS's own recall stays quiet.
- **Claude Code memory** holds my preferences: how I want reports written, words I never use, how I want decisions grouped. When I correct something, it becomes a note, and every job follows it from then on.

## Secrets

1Password is the source of truth for every key. Scheduled jobs read a copy of the few keys they need from the macOS Keychain, so they still run when 1Password is locked. After I rotate a key in 1Password, I sync the copy.

## What I changed from the defaults, and why

- **Quiver on for both products.** Each product keeps its own context, competitors, and calendar in its own workspace, and Quiver's competitor scans replace `competitor-watch`.
- **All jobs inside one hour, queue at 10:00.** I want one sitting per day, with everything already done.
- **Feedback and docs jobs on.** I own developer feedback and the docs for both products, so feedback capture, close-the-loop replies, and the change pipeline earn their place. If you don't own docs, skip the change pipeline.
- **Two leadership reports.** Monthly for the cross-functional review, quarterly for business impact.
- **Keychain copy of keys.** Scheduled jobs read keys from the Keychain, so a locked 1Password never stops a morning run.

## If I were starting over

1. Connect Quiver, or fill in the profile carefully. Every job is only as good as the context it reads.
2. Turn on `rival-intel` and `community-signals` and build the habit of `/morning` every day for two weeks before adding anything.
3. Add `weekly-report` next, by hand at first. Filling in the numbers yourself for a few weeks shows you which ones matter before you wire up analytics.
4. Add the feedback loop once you have users talking to you.
5. Add everything else one job at a time, and turn off any job whose decisions you skip three weeks running.

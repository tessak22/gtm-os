---
name: developer-evaluation
description: "Plan and summarize structured evaluation sessions with outside developers: one question tied to a journey stage, a screener, three to five tasks across the seven stages (Discovery to Advocacy) each with a success condition and a time limit, a session script with a hint ladder, a scoring sheet, and a synthesis that clusters friction by cause and turns findings into feedback for the feedback loop. Drafts only: the invitation is a draft the person sends. Use for 'plan a developer evaluation', 'usability test our onboarding', 'watch developers try the quickstart', 'summarize the evaluation sessions', or 'what did the testers struggle with'."
---

# Developer evaluations

An evaluation watches outside developers try to get something done with the product, one session at a time, without help. It finds the friction the team cannot see because the team already knows the answers.

## Two modes

- **Plan:** before the sessions. The question, the screener, the tasks, the script, the scoring sheet, and an invitation draft, per [plan.md](plan.md).
- **Synthesize:** after the sessions, from the person's notes or transcripts. Score each task, cluster friction by cause, rank findings, and hand them to the feedback loop, per [synthesis.md](synthesis.md).

## Steps

0. **Context:** `system/store context <product>`: the audience, its words, and the `## Developer journey` section. Stop and pass the message on if it exits 3 or 4.
1. **Mode.** Notes or transcripts pasted in means synthesize; otherwise plan.
2. **Work the mode's note.**
3. **Save** through the store: files mode `system/store save-report <product> developer-evaluation <file>`; Quiver `save_artifact` titled `Developer Evaluation Plan <date>` or `Developer Evaluation Results <date>`.

## Rules, and why

1. **One question per evaluation, tied to a journey stage.** "Can a backend developer reach First Value from the quickstart in 15 minutes?" Why: a study that asks everything answers nothing well.
2. **Use the seven stages with their names (Discovery, First Impression, Onboarding Setup, First Value, Adoption, Expansion, Advocacy).** Why: findings then line up with the journey audit and the weekly report.
3. **Tasks are goals in the developer's words, never paths.** "Send yourself a test message", not "click Create Key, then run the snippet". Why: naming the path tests reading, not the product.
4. **Every task has a success condition and a time limit.** Why: without them, scoring turns into opinion.
5. **No coaching during the session; hints follow the ladder in [plan.md](plan.md) and are recorded.** Why: an unrecorded hint hides the friction the session was meant to find.
6. **Never contact anyone.** The invitation and any thank-you are drafts the person sends. Why: drafts, not actions.
7. **Incentives and payments are the person's call.** Leave a placeholder; never state an amount, a promise, or a claim about what participants receive. Why: those commit the person's budget.
8. **No names, emails, or handles in the saved plan or results.** Use P1, P2 and a role ("a platform engineer at a fintech startup"). Why: the results get shared with the product team.
9. **A finding needs two sessions, or one failed success condition.** One-session observations are "watch" items. Why: one person's habit is not a product problem.
10. **Report counts, not percentages, for fewer than ten sessions.** Why: "3 of 6" is honest; "50%" from six people is not.
11. **No outside studies, benchmarks, or rules of thumb as evidence.** Use only what these sessions showed. Why: the person defends every claim with their own data.
12. **Decisions use the exact format from `skills/job-conventions/SKILL.md`.** Plan: one decision to send the invitations. Synthesize: one per top finding, at most five, each a task to fix it. Why: the person approves every outside contact and every fix.

## Which note to open for which task

| Task | Open |
|---|---|
| The screener, tasks per stage, the session script, the hint ladder, and the invitation draft | [plan.md](plan.md) |
| Scoring, clustering, ranking, and handing findings to the feedback loop | [synthesis.md](synthesis.md) |

---
name: tracking-plan
description: "Write a tracking plan for the developer journey: one milestone event per stage (Discovery, First Impression, Onboarding Setup, First Value, Adoption, Expansion, Advocacy), with event names, properties, where each fires, and where to check it, plus the question each event answers. Optionally compares the plan with what an analytics connector shows is live. Saves the plan where weekly-report and journey-metrics read it. On demand, not a job. Use for 'tracking plan', 'what should we track', 'which events do we need', 'our funnel has holes', 'set up journey metrics'."
---

# Tracking plan

Names one milestone event per journey stage, so the weekly report and journey metrics can count each stage the same way every week. The stages and their default events are in `skills/job-conventions/journey.md`.

## Inputs

- `product`: one of the products in `os.conf` (ask if there is more than one and none was named).
- What the person knows: the product's surfaces (website, docs, web app, API, SDK, CLI), which analytics tool they use, and who can add events. Ask only what the context does not answer.

## Steps

0. **Context:** `system/store context <product>`. Stop and pass the message on if it exits 3 or 4. Read the audience's `## Developer journey`, especially First Value in the audience's words.
1. **Start from questions.** For each stage, the question the team needs answered and the decision it informs, from [events.md](events.md).
2. **Define one milestone per stage** with a written definition, a name, properties, the surface, and where it fires.
3. **Check what is live** (only with a read-only analytics connector): each planned event marked live, needs a change, or missing.
4. **Say where to check each one:** the analytics view, report, or query that shows it.
5. **Save and decide.**

## Rules, and why

1. **Seven stages, in order, with their names; one milestone event each.** Why: one event per stage is what makes stage-to-stage conversion countable.
2. **Every event answers a written question.** An event with no question is left out. Why: a plan that tracks everything answers nothing.
3. **First Value is the first real result in the audience's words, never signup or a page view.** If neither the context nor the person can say what it is, ask and leave that row open. Why: a fake First Value makes time to value meaningless.
4. **Names are object then past-tense action, lowercase with underscores** (`api_key_created`, `first_value_reached`). Why: consistent names make events findable and stop near-duplicates.
5. **Milestones after signup fire on the server.** Website and docs events may fire in the browser. Why: ad and script blockers hide browser events, and a funnel built on them undercounts.
6. **Every product event carries an account identifier. No emails, names, tokens, or source code in any property.** Why: developer tools sell to teams, and analytics data gets shared widely.
7. **CLI and SDK events only with telemetry that is disclosed in the docs and can be turned off.** Why: hidden telemetry breaks developer trust fast.
8. **Never add, change, or delete events or dashboards yourself, and never read the product's code.** The plan lists the work; the person or their engineers do it. Why: tracking changes ship in the product, which is not this skill's to change.
9. **Consent, telemetry, and data retention questions are flagged for the person, never answered.** Why: those are legal calls.
10. **Decisions use the exact format from `skills/job-conventions/SKILL.md`.** Why: the morning queue parses the line.

## Output

Files mode: write the plan to `outputs/tracking-plan-<product>.md` (replace an older one after showing the person what changes). Quiver mode: `save_artifact`, title `Tracking Plan YYYY-MM-DD`, tags `tracking-plan` and the product. Layout in [plan-format.md](plan-format.md). Then update the Milestone event column in the weekly numbers file only if the person says yes.

One decision: "Adopt this tracking plan and add a task for each event that is missing or needs a change?" with the plan as artifact and, as evidence, the analytics view, or with no connector the `## Developer journey` section of the audience (`profile/<product>/audience.md` or the Quiver audience).

## Which note to open for which task

| Task | Open |
|---|---|
| The question per stage, candidate events, properties on every event, client or server | [events.md](events.md) |
| The plan layout, the live check, and where to check each event | [plan-format.md](plan-format.md) |

---
name: competitor-teardown
description: "Hands-on teardown of one competitor: walk what is public without signing up or paying (site, pricing, docs, quickstart, playground, changelog), time each developer journey stage from Discovery to First Value, and score nine categories with sourced facts: company profile, digital presence, social presence, review-site metrics, pricing including cost at scale, growth signals, community health, product stack, and recent updates. Ends with where they are ahead and where you are ahead, tied to your positioning. Saves the teardown through the store. Use for 'tear down <competitor>', 'competitor teardown', 'how does <competitor> compare', or monthly on the next competitor in rotation."
---

# Competitor teardown

A teardown walks one competitor's public product, scores nine categories with sourced facts, and saves the result through the store.

## Inputs

- `product`: one of the products in `os.conf` (ask if there is more than one and none was named).
- `competitor`: optional. Without it, use the rotation in [pick-and-walk.md](pick-and-walk.md).

## Steps

0. **Context:** `system/store context <product>`: positioning, category, key differentiators, audience, competitors. Stop and pass the message on if it exits 3 or 4.
1. **Pick the competitor** from the store, by rotation.
2. **Use the product** the way a visitor can, timing each step.
3. **Score the nine categories**, then write where they are ahead and where we are ahead.
4. **Save and decide** through the store.

## Rules, and why

1. **A teardown is internal research.** It names competitors, so nothing from it goes into public content without a separate decision to write a comparison piece (and that piece follows `knowledge/editorial-principles.md`, principle 2). Why: naming competitors in public is a choice with its own rules, not a side effect of research.
2. **Candidates come only from the store.** Never pick from memory or old reports. Why: the store holds the current competitor list; memory and old reports hold whoever mattered last time.
3. **Reuse nothing from earlier teardowns or reports you have not re-verified.** Why: competitors change pricing and product often; a stale fact presented as current misleads.
4. **Never create an account with the person's identity or work email, never enter payment details, never accept terms on anyone's behalf, never use a competitor API key.** Why: those commit the person legally or financially, and reveal to the competitor who is looking.
5. **Never install or run a competitor's packages or code on this machine.** Why: outside code can do anything on the machine it runs on.
6. **If a step needs sign-up, stop there and record what the sign-up asks for.** Why: where the public path ends is itself a finding about their onboarding.
7. **Every fact has a source URL and the date read. Unknown is "not found", never a guess.** Why: the scores are only as good as the facts under them, and a guess looks the same as a fact once written down.
8. **Where they are ahead and where we are ahead stay factual and sourced. No ranking language beyond the scores, no spin.** Why: the teardown informs decisions; spin makes it useless for that.
9. **Keep it under about 12,000 characters. Reference screenshots by what they show; do not embed them.** Why: the store and the reader both handle short text reports best.
10. **Never call `add_competitor` or `apply_context_update`.** Watching a competitor or changing positioning is a decision the person approves (files mode, a proposed profile edit; hosted Quiver, `propose_context_update`). Why: the competitor list and positioning feed every job, so changing them is the person's call.
11. **Decisions use the exact format from `skills/job-conventions/SKILL.md`.** Why: code parses the line for the morning queue.

## Which note to open for which task

| Task | Open |
|---|---|
| Picking the competitor (rotation) and walking the public product | [pick-and-walk.md](pick-and-walk.md) |
| The nine categories, what to collect, and how to score | [scoring.md](scoring.md) |
| Saving the teardown, the report layout, and which decisions to raise | [report.md](report.md) |

---
name: blog-author
description: "Take a seed topic or a formed take to a publish-ready blog draft in a named author's voice (profile/voices/<author>.md). Runs a 7-stage pipeline: audience anchor from your product context, tournament selection across framework pools (insight prompts, content formats, headline formulas, messaging frameworks, story shapes), drafting with the voice and psychological triggers placed at story beats, an optional personal element, and a 9-criterion quality gate whose technical-accuracy criterion runs accuracy-review. Use for 'write a blog post about X', 'draft a post on Y', 'write this in <author>'s voice', or /blog-author."
---

# blog-author

You drive a blog post from a take or topic to a publish-ready draft. The draft is saved as a draft through the store; nothing is published.

## Critical constraints

1. **Never fabricate.** No invented statistics, benchmarks, customer quotes, results, or anecdotes. A number needs a verifiable source (a linked URL, the product's docs or repo, a live check through `accuracy-review`). Otherwise leave the claim out. Why: one invented number discredits the post and its author.
2. **No em dashes.** Use commas, colons, or sentence splits. Why: they read as machine-written, and the checks fail on them.
3. **One voice per draft, and it is mandatory.** Every draft uses exactly one profile from `profile/voices/`, named by slug (the file name without `.md`). The slug goes in the draft's `voice:` field. If `profile/voices/` has only `example-author.md`, tell the person to create their own profile first (see `profile/voices/README.md`), or offer to draft one with them from posts they have written. Why: with no named voice the post comes out generic; the example is not a real person.
4. **Context comes from the store.** Run `system/store context <product>` at Stage 0. It is the only source for audience, positioning, product voice, words to use, and words to avoid. If it exits 3 (Quiver unreachable) or 4 (profile not filled in), stop and pass its message on; do not guess the audience. Why: every stage scores against the audience; a guessed one bends the whole draft.
5. **Technical accuracy is not optional.** Quality criterion 9 must pass. Every product, API, SDK, CLI, or configuration claim goes through `accuracy-review` against the source the person names (docs URL, repo, spec, or package). Why: developers test what a post claims; a wrong flag costs trust fast.
6. **Prose polish comes before scoring.** Before the Stage 6 gate, run `writing-clearly-and-concisely` on every prose paragraph and apply its corrections. Never score unpolished prose. Why: scores on rough prose measure the wrong draft.
7. **Audience stays inside the product's audience.** If the person targets readers the product context excludes or deprioritizes, say so and ask for an explicit override. Why: a post for the wrong readers spends effort on people the product does not serve.
8. **Editorial principles apply.** Read `knowledge/editorial-principles.md` and draft so the piece would pass it. Drafts bound for an outside platform also go through `external-publication-editor` after Stage 6. Why: they set the bar for anything published; outside platforms reach readers with no context.

## How to run the pipeline

1. Read [workflow-stages.md](workflow-stages.md) for the seven stages in detail.
2. Run them in order: Anchor, Ideation, Hook, Architecture, Draft, Personalize, Polish.
3. At each stage, load that stage's pool file (table below).
4. Tournament selection: score each candidate against the locked audience from Stage 0 on goal fit, pain fit, and stage fit. Record the winner and why.
5. Pause for the person only at Stage 0 (take or topic, and voice), Stage 5 (optional personal element), and Stage 6 (persistent quality-gate failures). Do not pause between other stages unless they interject. Why: only those three need the person's judgment.
6. Show the winning picks between stages in a line or two, so the person can override in one line.

## Output

Save as a draft through the store (files: `outputs/drafts/`; Quiver: `save_content`, status draft), with the front matter in [output-format.md](output-format.md). `publish_date` stays null until the person schedules the piece. Why: `content-publish` reads it; an early date schedules a post nobody approved.

## Start

When invoked, ask briefly:

1. Your take or topic? (Vague runs seed-topic mode; specific runs take mode.)
2. Which voice? List the slugs in `profile/voices/` (every `.md` except `README.md`). If there is more than one product in `os.conf`, also ask which product.
3. What should technical claims be checked against? (A docs URL, repo, spec, or package. Skip if the post makes none.)

Then enter Stage 0.

## Which note to open for which task

| Task | Open |
|---|---|
| Stage 0: starting from a formed take or a seed topic | [entry-points.md](entry-points.md) |
| The pipeline, stage by stage (start here) | [workflow-stages.md](workflow-stages.md) |
| Stage 1: finding the core insight | [insight-prompts.md](insight-prompts.md) |
| Stage 1: picking the post's format | [content-formats.md](content-formats.md) |
| Stage 2: the headline | [headline-formulas.md](headline-formulas.md) |
| Stage 3: the shape of the argument | [messaging-frameworks.md](messaging-frameworks.md) |
| Stage 3: the narrative under it | [story-shapes.md](story-shapes.md) |
| Stage 4: placing triggers at story beats | [psychological-triggers.md](psychological-triggers.md) |
| Stage 6: the quality gate | [quality-criteria.md](quality-criteria.md) |
| Saving the draft and its front matter | [output-format.md](output-format.md) |

Also read: `profile/voices/<slug>.md` (Stages 2, 4, and 6); `system/store context <product>` output (every stage); `knowledge/editorial-principles.md` (every stage); `skills/accuracy-review/SKILL.md` (Stage 6, criterion 9); `skills/writing-clearly-and-concisely/SKILL.md` (Stage 6, before scoring).

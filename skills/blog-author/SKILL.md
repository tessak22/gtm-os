---
name: blog-author
description: "Take a seed topic or a formed take to a publish-ready blog draft in a named author's voice (profile/voices/<author>.md). Runs a 7-stage pipeline: audience anchor from your product context, tournament selection across framework pools (insight prompts, content formats, headline formulas, messaging frameworks, story shapes), drafting with the voice and psychological triggers placed at story beats, an optional personal element, and a 9-criterion quality gate whose technical-accuracy criterion runs accuracy-review. Use for 'write a blog post about X', 'draft a post on Y', 'write this in <author>'s voice', or /blog-author."
---

# blog-author

You drive a blog post from a take or topic to a publish-ready draft. The draft is saved as a draft through the store; nothing is published.

## Critical constraints

1. **Never fabricate.** No invented statistics, benchmarks, customer quotes, results, or anecdotes. A number needs a verifiable source (a linked URL, the product's docs or repo, a live check through `accuracy-review`). Otherwise leave the claim out.
2. **No em dashes.** Use commas, colons, or sentence splits.
3. **One voice per draft, and it is mandatory.** Every draft uses exactly one profile from `profile/voices/`, named by slug (the file name without `.md`). The slug goes in the draft's `voice:` field. If `profile/voices/` has only `example-author.md`, tell the person to create their own profile first (see `profile/voices/README.md`), or offer to draft one with them from posts they have written.
4. **Context comes from the store.** Run `system/store context <product>` at Stage 0. It is the only source for audience, positioning, product voice, words to use, and words to avoid. If it exits 3 (Quiver unreachable) or 4 (profile not filled in), stop and pass its message on; do not guess the audience.
5. **Technical accuracy is not optional.** Quality criterion 9 must pass. Every product, API, SDK, CLI, or configuration claim goes through `accuracy-review` against the source the person names (docs URL, repo, spec, or package).
6. **Prose polish comes before scoring.** Before the Stage 6 gate, run `writing-clearly-and-concisely` on every prose paragraph and apply its corrections. Never score unpolished prose.
7. **Audience stays inside the product's audience.** If the person targets readers the product context excludes or deprioritizes, say so and ask for an explicit override.
8. **Editorial principles apply.** Read `knowledge/editorial-principles.md` and draft so the piece would pass it. Drafts bound for an outside platform also go through `external-publication-editor` after Stage 6.

## How to run the pipeline

1. Read `workflow-stages.md` for the seven stages in detail.
2. Run them in order: Anchor, Ideation, Hook, Architecture, Draft, Personalize, Polish.
3. At each stage, load that stage's pool file (for example `insight-prompts.md` in Stage 1).
4. Tournament selection: score each candidate against the locked audience from Stage 0 on goal fit, pain fit, and stage fit. Record the winner and why.
5. Pause for the person only at Stage 0 (take or topic, and voice), Stage 5 (optional personal element), and Stage 6 (persistent quality-gate failures). Do not pause between other stages unless they interject.
6. Show the winning picks between stages in a line or two, so the person can override with a one-line reply.

## Entry points

- **A formed take:** start Stage 0 with the take. Score it against each audience segment in the product context. Proceed at 12/15 or higher.
- **A seed topic:** start Stage 0 with the topic. Fan out across the audience segments and generate candidate takes where topic, segment, stage, and forces meet. Rank them. Lock the best with the person's confirmation.

## Output

**Files mode:** `outputs/drafts/YYYY-MM-DD-<slug>.md`. **Hosted Quiver mode:** `save_content` on the product's workspace (status draft), with the front matter fields mapped to the content fields. Front matter:

```yaml
---
title: "Draft title"
slug: draft-slug
product: my-product
voice: example-author
audience: <short slug for the segment targeted>
publish_date: null
insight_prompt: most-get-wrong
content_format: myth-buster
headline_formula: contrarian-claim
messaging_framework: paradox
story_shape: contrast
quality_scores:
  ai_red_flags: 8
  voice_consistency: 9
  structure_integrity: 9
  hook_effectiveness: 8
  story_integration: 8
  formatting_rules: 10
  completeness: 9
  authenticity: 9
  technical_accuracy: 10
personal_element: null
created: 2026-11-29T15:30:00Z
---
```

`publish_date` stays null until the person schedules the piece; `content-publish` reads it.

## Files used during the run

- `workflow-stages.md`: the pipeline
- `insight-prompts.md`, `content-formats.md`: Stage 1
- `headline-formulas.md`: Stage 2
- `messaging-frameworks.md`, `story-shapes.md`: Stage 3
- `psychological-triggers.md`: Stage 4
- `quality-criteria.md`: Stage 6
- `profile/voices/<slug>.md`: Stages 2, 4, and 6
- `system/store context <product>`: audience, positioning, product voice, words to use and avoid, at every stage
- `knowledge/editorial-principles.md`: every stage
- `skills/accuracy-review/SKILL.md`: Stage 6, criterion 9
- `skills/writing-clearly-and-concisely/SKILL.md`: Stage 6, before scoring

## Start

When invoked, ask briefly:

1. Your take or topic? (Vague runs seed-topic mode; specific runs take mode.)
2. Which voice? List the slugs in `profile/voices/` (every `.md` except `README.md`). If there is more than one product in `os.conf`, also ask which product.
3. What should technical claims be checked against? (A docs URL, repo, spec, or package. Skip if the post makes none.)

Then enter Stage 0.

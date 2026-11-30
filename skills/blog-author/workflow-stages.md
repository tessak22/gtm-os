# Workflow stages

The seven stages `blog-author` runs, from take or topic to a saved draft. Every stage has inputs, steps, an output, and a gate. Do not move past a stage until its gate passes.

| Stage | Name | Produces |
|---|---|---|
| 0 | Anchor | Locked audience segment and take |
| 1 | Ideation | Core insight and content format |
| 2 | Hook | Headline and opening paragraph |
| 3 | Architecture | Section-by-section blueprint |
| 4 | Draft | Full body in the chosen voice |
| 5 | Personalize | Optional personal element from the author |
| 6 | Polish | Quality gate passed, draft saved |

## Shared vocabulary

- **Segment:** one specific group of readers from the product context's audience, defined by a shared situation and goal. One post, one segment.
- **Struggling moment:** the concrete situation that sends this segment looking for help ("the nightly import failed again and the CEO noticed").
- **Forces:** the four forces from jobs-to-be-done thinking. Push (pain of the current situation), pull (appeal of something better), anxiety (fear of the switch), habit (comfort of the current way). Strong push and high anxiety call for reassurance and proof; strong pull and low habit call for momentum and specifics.
- **Stage:** where the reader is in their journey: unaware of the problem, aware of the problem, comparing solutions, or already using one and trying to get more from it.
- **Fit scores:** every tournament scores candidates 1 to 5 on **goal fit** (how directly it serves the segment's goal), **pain fit** (how directly it addresses a named pain), and **stage fit** (whether it meets the reader where they are).

---

## Stage 0: Anchor

### Purpose

Lock the segment and the take before any tournament runs. Everything downstream refers back to this lock. A take that does not clear the threshold is not ready to write; say so instead of settling for a weaker target.

### Inputs

- The person's seed topic or formed take.
- The chosen voice slug (a file in `profile/voices/`).
- `system/store context <product>`: the audience, the core problem, the customer's own words, why alternatives fall short. This is the only audience source.
- `knowledge/editorial-principles.md`.

### Steps

1. Decide whether the input is a seed topic (a subject) or a formed take (a specific claim with an angle).
2. Derive segments from the product context's audience: each distinct situation or job it describes is a segment. Pull each segment's pains, struggling moment, and vocabulary from the same context.
3. If the person targets readers the context excludes or deprioritizes, say so and suggest the closest segment. Continue with the excluded audience only on their explicit override.
4. Seed topic: generate 3 to 5 candidate takes, one per relevant segment, at different stages.
5. Formed take: keep it as written and score it against each relevant segment.
6. Score each candidate on goal fit, pain fit, and stage fit (15 possible). The minimum to proceed is 12.
7. Present the top candidate with the reasoning. If the top two are within one point, present both and pause.

### Pauses

- At entry, for the take or topic and the voice.
- At confirmation, when the top two are within one point or the audience needed an override.

### Output

The anchor: take, segment slug, struggling moment, forces profile, and stage. Every later stage receives it.

### Gate

- Top candidate scores 12/15 or higher.
- `profile/voices/<slug>.md` exists and has the six required sections (see `profile/voices/README.md`).
- No unresolved audience conflict.

On failure: show the scores and ask the person to sharpen the take or pick another segment.

---

## Stage 1: Ideation

### Purpose

Pick the insight prompt that pulls the most value out of the take, then the content format that delivers it best. Insight first, because the format depends on it.

### Inputs

- The anchor.
- `insight-prompts.md` and `content-formats.md`.
- Front matter of the person's recent drafts and published pieces (files mode: `outputs/drafts/`; hosted Quiver: `list_content`), for variety.

### Steps

1. Score every insight prompt on goal fit, pain fit, stage fit, and insight strength (how much new understanding it is likely to produce from this take), 20 possible.
2. Variety check: if the same prompt won the last two drafts, subtract 3.
3. Apply the winning prompt to the take and write the **core insight** in 2 to 4 sentences.
4. Score every content format against the core insight and the anchor, with the same variety check.
5. Show the winners: prompt, core insight, format, and why.

### Output

Core insight, insight prompt slug, content format slug.

### Gate

- Winning prompt scores 14/20 or higher.
- Winning format scores 14/20 or higher against the core insight.
- The core insight is specific: it names at least one tool, pattern, number, or mechanism.

---

## Stage 2: Hook

### Purpose

Write the headline and the opening paragraph. The headline comes from a tournament across the formulas; the opening keeps the headline's promise and opens a question the reader wants answered.

### Inputs

- Anchor, core insight, format.
- `headline-formulas.md`.
- `profile/voices/<slug>.md` (opening moves).

### Steps

1. Score every formula for fit and impact (1 to 5 each). Subtract 2 if the same formula won either of the last two drafts.
2. Write three headlines with the winning formula. Pick the strongest and note why.
3. Write the opening, 3 to 5 sentences. It must:
   - Deliver the promise the headline makes.
   - Open at least one question the post answers later.
   - Use the voice profile's opening moves.
4. First-three-sentences test: each sentence must earn the next. Rewrite any of the first three that could be cut.

### Output

Headline, opening paragraph, and the open questions with where each gets answered.

### Gate

- The headline clearly follows its formula.
- Tension appears within the first three sentences.
- No banned phrases, no words to avoid, no em dashes.

---

## Stage 3: Architecture

### Purpose

Blueprint every section before writing body copy. Two tournaments: messaging framework (the argument), then story shape (the narrative). The blueprint combines format, framework, and story into one map.

### Inputs

- Everything so far.
- `messaging-frameworks.md` and `story-shapes.md`.

### Steps

1. Start from the format's section pattern.
2. Score the messaging frameworks for fit with the core insight and the anchor, with the variety check. Apply the winner to the argument across sections.
3. Score the story shapes for fit with the anchor, the format, and the framework, with the variety check.
4. Map the winning shape's beats onto the sections.
5. For each section, record:
   - **Purpose:** what it does for the reader.
   - **Argument step:** which step of the framework lives here.
   - **Story beat:** Open, Commit, Build, Turn, Payoff, or Meaning.
   - **Triggers:** from the beat-to-trigger table below.
   - **Hand-off:** how it leads into the next section.

### Output

The blueprint, one entry per section.

### Gate

- Every section has an argument step and a story beat.
- At least three different triggers are planned across the post.

---

## Stage 4: Draft

### Purpose

Write the full body from the blueprint, in the chosen voice, with triggers placed at their beats and nothing fabricated.

### Inputs

- Everything so far.
- `profile/voices/<slug>.md`.
- `psychological-triggers.md`.
- Product voice and words to avoid from the product context.

### Steps

1. Load the voice profile: Identity, Signature phrases, Sentence patterns, both Vocabulary sections, Banned phrases, Story domain.
2. For each section, write 2 to 5 paragraphs:
   - Open with the argument step and the story beat.
   - Move the narrative with consequence and complication: "so" for what follows, "but" for what gets in the way. Avoid "and then" chains.
   - Place the planned triggers where they fit naturally. Never force one.
   - End on the planned hand-off.
3. Never fabricate:
   - No invented statistics, benchmarks, quotes, customers, or results.
   - No invented methods, parameters, flags, or error types.
   - No claims about competitors without a citation.
   - If a claim cannot be verified, turn it into a question or remove it.
4. Apply the house rules at every paragraph: no em dashes, nothing from the words-to-avoid list, no superlatives without proof, active voice, present tense.
5. Close with the conclusion the blueprint planned.

### Output

A complete first draft.

### Gate

- Every blueprint section is present.
- No placeholder text, TODOs, or scaffolding.
- No em dashes.

### Beat-to-trigger table

| Story beat | Position | Best triggers |
|---|---|---|
| Open | First 10% | Concrete specifics, open loop, vivid scene |
| Commit | 10 to 25% | Identity match, the hidden problem, cost of waiting |
| Build | 25 to 70% | Contrast, borrowed authority, ease and speed |
| Turn | 70 to 80% | Belief reversal, the hidden problem |
| Payoff | 80 to 90% | Desire, vivid scene |
| Meaning | 90 to 100% | Identity match, ease and speed |

---

## Stage 5: Personalize

### Purpose

Offer the author the chance to add one personal element the skill cannot invent: a metaphor, a story, an example, an opinion, or a case study. Voice carries identity; a real personal detail carries texture.

### Steps

1. Show the draft with a short summary of its structure, insight, and voice.
2. Ask: "Want to add a personal element? A metaphor, story, example, opinion, case study, or none."
3. If they pick one, collect the actual content and place it where it fits (usually Turn, Payoff, or Meaning).
4. If they pick none, continue.

### Pause

This is the one required pause after Stage 0. Wait for the answer.

### Output

The draft with the element in place, and `personal_element` set to `metaphor`, `story`, `example`, `opinion`, `case-study`, or `null`.

### Gate

The author has answered.

---

## Stage 6: Polish

### Purpose

Run the nine-criterion quality gate, revise up to three times, and save the draft.

### Inputs

- Everything so far.
- `quality-criteria.md`.
- `skills/writing-clearly-and-concisely/SKILL.md`.
- `skills/accuracy-review/SKILL.md` and the source of truth the person named.
- `knowledge/editorial-principles.md`.

### Steps

1. Run `writing-clearly-and-concisely` on all prose and apply its corrections.
2. Voice pass against the profile's Identity, Signature phrases, Sentence patterns, and Banned phrases.
3. Red-flag scan from `quality-criteria.md` (criterion 1).
4. Score criteria 1 through 9 in order: pass or fail, a 0 to 10 score, and specific feedback on a fail. Technical accuracy runs last because `accuracy-review` is the most expensive check.
5. Final formatting: no em dashes, clean heading levels, correct code fences.
6. All nine pass: save the draft (files mode: `outputs/drafts/YYYY-MM-DD-<slug>.md`; hosted Quiver: `save_content` as a draft) with every score in the front matter.
7. Any fail:
   - **Attempt 1:** targeted fixes for the failing criteria, then rescore.
   - **Attempt 2:** still failing, show the persistent failures and what was tried, apply the next-best fix, rescore.
   - **Attempt 3:** last attempt.
   - **After three:** save the best version, list what still fails, and ask the person how to proceed (reframe the take, adjust the voice profile, or accept known limits).
8. Technical accuracy: any claim `accuracy-review` cannot settle goes to the person as an open question. Never guess.

### Pause

Only when the gate still fails after three attempts, or a technical claim cannot be resolved.

### Output

A saved draft with complete front matter.

### Gate

- All nine criteria pass (pass and a score of 7 or higher).
- No unverified technical claims.
- The draft is saved with the right slug and front matter.

### Next step for drafts going outside your site

A draft bound for Medium, dev.to, Hashnode, a guest post, or any surface outside the person's own site goes through `external-publication-editor` before it ships. Tell the person:

"This draft is ready for the external-publication-editor audit. Run it next to check the draft against your editorial principles before it goes to <platform>."

When the piece is scheduled, `content-publish` prepares it for the person's own site and `content-distribute` builds the channel versions.

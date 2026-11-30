---
source: GTM OS template
date: 2026-11-29
trust: verified
review_by: 2027-05-29
---

# Editorial Principles

These are the standards your published content meets before it ships, on your own site and on any outside surface (Medium, dev.to, Hashnode, newsletters, syndication partners). The `external-publication-editor` skill audits every external piece against this file, and `blog-author`, `content-publish`, and `content-distribute` read it too.

This file is a template. The ten principles below are a sensible starting set. Edit them to fit your product and your audience: change the examples, add red flags you keep catching, delete a principle that does not apply. Lines marked `<!-- fill me in -->` are where your product's specifics go.

These principles are rules, not disclaimers. They shape tone, framing, citations, competitive posture, and disclosure. Content that does not meet them does not ship.

---

## 1. Honest about limitations

Never claim the product solves problems it does not. Never imply capabilities it does not have.

**Apply this by:**

- Naming gaps openly when they matter to the reader's decision.
- Including a section on where the product is weaker or less mature in every comparison piece.
- Saying so when a reader's use case does not need the product at all.
- Known gaps worth stating plainly when relevant: <!-- fill me in: two or three real gaps in your product today -->

**Red flags to remove:**

- "The only solution that..."
- "Handles everything..."
- "Never worry about X again..."
- Any sentence an experienced practitioner would roll their eyes at.

---

## 2. Fair competitive framing

Never disparage competitors. Describe them accurately, acknowledge their strengths, and differentiate on real trade-offs.

**Apply this by:**

- Stating what a competitor does well before describing where your product fits differently.
- Using neutral, technical language about their architecture, pricing, and trade-offs.
- Getting the category right. Tools that look similar often solve different problems. How you categorize the main alternatives: <!-- fill me in: one line per competitor, from your profile or Quiver competitor list -->
- Linking every competitor benchmark or claim to its source.

**Red flags to remove:**

- "Unlike [competitor], which fails at..."
- "[Competitor] is outdated..."
- Framing a competitor as incompetent rather than differently positioned.
- Cherry-picked benchmarks without conditions, date, or method.

---

## 3. Transparent about AI involvement

Disclosure is a principle, not a footnote. If your content is AI-assisted, say so where your readers would expect to find it, and never let a piece pretend to be something it is not.

**Apply this by:**

- Keeping a publication-level disclosure current and visible. Your wording: <!-- fill me in, for example "Drafted with AI assistance, edited and fact-checked by our team." -->
- Removing fabricated personal anecdotes ("I tested this last weekend", "When I was debugging this at 2am").
- Removing invented author perspective. If a perspective is claimed, it is real.
- Never implying a single human author for content that is AI-assisted and team-edited.

**Red flags to remove:**

- First-person anecdotes that did not happen.
- Invented team experiences, customer stories, or war stories.
- Fake timestamps or specifics meant to manufacture credibility ("Last Tuesday we saw...").

---

## 4. Reader agency and respect

Treat readers as capable decision-makers. No fear-mongering, no artificial urgency, no "use X or fail" framing.

**Apply this by:**

- Presenting trade-offs, not verdicts. Let readers decide for their context.
- Assuming the literacy your audience has. Do not over-explain what they already know.
- Framing your product as one option that fits specific situations, not a universal answer.
- Cutting any section that does not earn the reader's time.

**Red flags to remove:**

- "You're doing X wrong if..."
- "Stop using [competitor] and start..."
- "Before it's too late", "Don't get left behind".
- Condescending explanations of basics.

---

## 5. Responsible use of what you sell

Every product category has a way it can be misused. Content never teaches or normalizes that misuse.

**Apply this by:**

- Naming the misuse risk in your category: <!-- fill me in: for example, for automation tools, ignoring site terms and rate limits; for data tools, collecting personal data without consent -->
- Framing powerful capabilities around legitimate use cases.
- Acknowledging the interests of the people on the other side (site operators, end users, the public).

**Red flags to remove:**

- How-tos whose real purpose is getting around someone else's protections.
- Treating limits and safeguards as obstacles to defeat rather than signals to respect.

---

## 6. Open and verifiable

Every factual claim is sourced. Every benchmark is linkable. Every statistic is attributable.

**Apply this by:**

- Linking each benchmark to the original source, and checking that the page contains the number claimed.
- Replacing "studies show" and "research indicates" with a specific linked source, or removing the claim.
- Attributing quotes to named people or publications.
- Noting possible bias when citing a vendor's own content about itself.

**Red flags to remove:**

- "Studies show..." without a study.
- Made-up statistics ("70% of teams report...").
- Quotes from unnamed "experts" or "industry leaders".
- Benchmark numbers with no source link.

---

## 7. Privacy and user consideration

When content touches user data, authentication, sessions, or storage, it defaults to a privacy-conscious stance.

**Apply this by:**

- Using examples that do not require sensitive data.
- Noting responsible handling whenever personal data appears.
- Never publishing code that logs credentials, tokens, or user data.
- Presenting retention limits, minimization, and consent as defaults.

---

## 8. Positioning discipline

Every external piece reinforces your current positioning. Positioning comes from your product context (`system/store context <product>`: your profile files, or hosted Quiver from QuiverGTM.dev). Read it before reviewing.

**Apply this by:**

- Checking whether the framing reinforces the positioning or drifts into a different pitch.
- Pulling drift back toward the positioning where you can.
- Flagging pieces that cannot reinforce the positioning without forcing it. They may not be worth publishing.

**Red flags to remove:**

- Category framing your positioning rejects.
- Any term on your words-to-avoid list.
- Closing calls to action that list every feature without tying back to the thesis.

---

## 9. Voice discipline

Content matches your product voice (from the product context) and, for bylined pieces, the author's profile in `profile/voices/`.

**Apply this by:**

- No em dashes.
- No superlatives without proof ("best", "fastest", "only", "most powerful").
- Short, direct sentences in the reader's language, not marketing language.
- Leading with the reader's outcome, not the product's features.
- House rules specific to you: <!-- fill me in, or delete this line -->

---

## 10. Editorial hygiene

Remove AI-content fingerprints before publication.

**Always strip:**

- Footers or credits naming content tooling.
- A table of contents on pieces under about 2,500 words.
- Formulaic transitions: "Here's the short version", "That sounds straightforward until you ship it", "A lot of teams...", "In practice", "At scale", "Let's dive in".
- Endings where the final section turns into a product pitch.
- Over-bolded phrases (an SEO habit, not editorial value).
- Hollow lists where every bullet starts the same way or has the same shape.
- Section summaries that restate what was just said.
- Any "You're probably..." opener.

---

## Review protocol

Every external piece passes this sequence before publication (the `external-publication-editor` skill runs it):

1. **Voice pass.** Match the product voice and author profile. Strip voice violations.
2. **Principle pass.** Check principles 1 through 7. Flag violations.
3. **Fact-check pass.** Verify every citation, benchmark, statistic, and technical claim (the `accuracy-review` skill does the technical part).
4. **Positioning pass.** Confirm the piece reinforces the positioning.
5. **Hygiene pass.** Strip AI fingerprints per principle 10.
6. **Human final pass.** A person reads the full piece end to end before it ships.

A piece that cannot pass all six steps does not ship. A flagged piece is corrected or dropped, never published with known issues.

The test for every piece: would a reader who finds it on an outside platform, then clicks through to your site, feel that both reflect the same product and the same values? If not, it is not ready.

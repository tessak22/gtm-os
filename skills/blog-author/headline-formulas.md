# Headline formulas

Stage 2. Score each formula against the core insight and the anchor for fit and impact (1 to 5 each), subtract 2 if it won either of the last two drafts, then write three headlines with the winner and pick the strongest.

Technical readers distrust hype. Every formula here works only when the headline is specific and the post backs it up. No manufactured urgency, no clickbait.

Slugs: `contrarian-claim`, `myth-callout`, `specific-number`, `proof-first`, `behind-the-scenes`, `unlikely-comparison`, `resource-list`, `obstacle-removed`.

---

## Contrarian claim (`contrarian-claim`)

**Pattern:** a clear statement that runs against the segment's default. "<Common practice> is <the opposite of what they think>."

**Example:** "Your retry logic is making the outage worse"

**Use when:** the post proves the claim with evidence. Pairs with `most-get-wrong` and `myth-buster`.

**Sharpen with:** a specific object ("your retry logic", not "error handling").

---

## Myth callout (`myth-callout`)

**Pattern:** names the belief directly as a myth or a misunderstanding. "The <topic> myth that <consequence>."

**Example:** "The 'just add an index' myth that doubled our write latency"

**Use when:** the belief has a common name or phrase the reader will recognize.

**Sharpen with:** the cost of the myth in the second half.

---

## Specific number (`specific-number`)

**Pattern:** a real, sourced number at the front. "<Number> <unit> <result> by <change>."

**Example:** "41 ms to 6 ms by moving one join"

**Use when:** the number is measured and the post shows how. Never round up, never invent.

**Sharpen with:** odd, exact numbers read as real ones; state conditions in the opening.

---

## Proof first (`proof-first`)

**Pattern:** leads with the evidence or the credential that makes the reader trust the claim. "What <N> <real cases> taught us about <topic>."

**Example:** "What 200 failed deploys taught us about health checks"

**Use when:** the authority is real and checkable: a dataset, the source code, a long run of real cases.

**Sharpen with:** the kind of evidence named exactly (deploys, support tickets, lines of source).

---

## Behind the scenes (`behind-the-scenes`)

**Pattern:** promises a look at how something really works or happened. "How we <did the thing> (and what broke)."

**Example:** "How we migrated 3 TB without a maintenance window, and the part that went wrong"

**Use when:** the author has inside knowledge of a real event or system and can share it.

**Sharpen with:** admitting the part that went wrong; it reads as honest.

---

## Unlikely comparison (`unlikely-comparison`)

**Pattern:** puts two things side by side that the reader would not pair. "<Topic> is a <surprising analogue> problem."

**Example:** "Rate limiting is a restaurant reservation problem"

**Use when:** the comparison holds up technically and explains something the reader struggled with.

**Sharpen with:** a concrete analogue the segment knows from daily life.

---

## Resource list (`resource-list`)

**Pattern:** promises a usable collection. "The <N> <tools, checks, commands> we use to <outcome>."

**Example:** "The 7 checks we run before every schema migration"

**Use when:** each item is genuinely useful and explained. Not a padded listicle.

**Sharpen with:** an outcome the segment cares about, not "best tools".

---

## Obstacle removed (`obstacle-removed`)

**Pattern:** the outcome the reader wants without the thing they dread. "<Outcome> without <obstacle>."

**Example:** "Zero-downtime deploys without Kubernetes"

**Use when:** the obstacle is real and common in the segment, and the post delivers the outcome.

**Sharpen with:** naming the dreaded thing exactly.

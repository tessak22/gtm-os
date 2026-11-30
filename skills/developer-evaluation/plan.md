# Planning an evaluation

Part of the `developer-evaluation` skill.

## 1. The question

One sentence: who, which stage, what result, what time. Example: "Can a Python developer who has never seen the product get a first successful response from the quickstart within 15 minutes?"

## 2. The screener

Six questions, built from the audience in the context:

1. Role and what they build.
2. Languages and stack they use most.
3. The last time they had the problem the product solves, and what they did.
4. Tools they use for it today.
5. Company size.
6. One disqualifier: works on this product or a direct competitor.

Decide whether you want newcomers, current users, or both, and keep them in separate groups.

## 3. Sample

Plan five to eight sessions per group. With fewer than five, most findings stay "watch" items.

## 4. Tasks per stage

Three to five tasks in journey order. Pick the stages the question covers; a First Value question usually needs the stages before it.

| Stage | Example task (in the developer's words) | Success condition |
|---|---|---|
| Discovery | "Tell me what this product does and who it is for." | States both in their own words |
| First Impression | "Find out what it costs to try, and where to start." | Names the free tier or price and the start link |
| Onboarding Setup | "Get set up so you could make your first request." | Account, key, and SDK or CLI ready |
| First Value | "Get your first real result." | The product returns a real result for them |
| Adoption | "Now do <a second, different task from the audience's job>." | Second task works; a deliberate mistake gets an error that says how to fix it |
| Expansion | "Find out how you would run this in production and what changes cost." | Finds limits, plans, and the changelog |
| Advocacy | "Find where you would ask a question or share this with a teammate." | Finds the community or support path |

Each task gets a time limit: the stage's time benchmark in `skills/job-conventions/journey.md` (or the product's `## Developer journey` override), doubled. Where the benchmark is a click count rather than a time, use 5 minutes.

## 5. The session script

1. Welcome and consent: what the session is, that the product is being tested, not them, and how notes or a recording are used and kept.
2. Think aloud: ask them to say what they are looking for and what they expect.
3. Tasks, one at a time, read word for word.
4. Hint ladder, used only after two minutes stuck or a direct request, and recorded each time:
   1. "What would you try next?"
   2. "Where would you expect to find that?"
   3. Point to the page, not the answer.
   4. Give the answer, and mark the task failed.
5. Close: "What was hardest?" and "What would you tell a teammate about this?"

## 6. The scoring sheet

One row per task per participant: participant (P1, P2), task, result (done, done with hint, failed), minutes, hint level, the moment it got hard (what they said, paraphrased), page URL.

## 7. The invitation draft

Plain words in the product's voice: what the session is, how long, what they will do, what happens with the notes, and a placeholder `<incentive, if any: your call>`. No promises about the product. Saved in the plan; the person sends it.

## Plan layout

```
# Developer Evaluation Plan <YYYY-MM-DD> (<product>)
## Question
## Who and how many      (groups, screener)
## Tasks                 (table: stage, task, success condition, time limit)
## Session script
## Scoring sheet         (blank table)
## Invitation draft
## Decisions
```

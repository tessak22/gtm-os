# Setup without Quiver: the profile interview

Step 2b of setup, when the person does not use hosted Quiver.

Interview them section by section and write `profile/<product>/`. One file at a time, in this order: `product.md`, `audience.md`, `voice.md`, `competitors.md`, `sources.md`. `strategy.md` is optional: once the five are done, offer the `strategy` skill to set their company stage and targets, or leave it for later.

For each file:

1. Read the template first. Keep its headings and order; its prompts tell you what each section needs.
2. Ask the questions for one section at a time, in friendly plain words. Offer an example answer when they get stuck. Short answers are fine. "I don't know yet" is fine; write what they know.
3. Where you can look something up (their homepage, a competitor's pricing page), offer to do it with web search, then confirm what you found with them before writing it.
4. Write the file in their words, tidied. When a file is filled in, remove the `<!-- fill me in -->` marker. A file that still has the marker counts as unfinished.
5. Show them a short summary of what you wrote and ask if anything is off.

Notes per file:

- `product.md`: what it is, who it is for, the category, the one-line pitch, what makes it different. Their words, not marketing copy.
- `audience.md`: who buys and who uses it, their job titles, what they struggle with, the words they use, where they gather online. Then the `## Developer journey` section: the start page and what First Value means for their users, in the users' words. Keep the default benchmarks unless they name their own.
- `voice.md`: how they want to sound, a few words to use, and a bullet list under a `Words to avoid` heading. The output checks read that list, so keep it as plain bullets.
- `competitors.md`: one `## <Competitor name>` section per competitor, then one line per page, `- <type>: <url>`. Types: `homepage`, `pricing`, `changelog`, `docs`, `blog`, `careers`, `github`, `profile` (a social profile). Ask for 3 to 5 competitors. Offer to find each page URL with web search and confirm them. Leave out a type the competitor does not have.
- `sources.md`: communities, subreddits, forums, newsletters, podcasts, events, and the keywords people use when they talk about this problem.

When all five are done, run `system/store context <product>`. Exit 4 lists any file still unfinished; go back to it. Success prints the whole profile.

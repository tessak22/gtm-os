# What each stage needs from the docs

Part of the `docs-audit` skill. Stage names and "done when" lines come from `skills/job-conventions/journey.md`; the product's own overrides in the audience's `## Developer journey` section win.

| Stage | The developer needs | Typical pages |
|---|---|---|
| Discovery | What the product does and for whom, in one screen; the core concepts named in their words | Docs home, overview, "what is" page, README |
| First Impression | Free tier, limits, and price, or a link to them; where to start; supported languages and platforms | Pricing link, getting started index, SDK list |
| Onboarding Setup | Sign-up and key steps, install commands per language, auth explained, the environment variables named | Install, authentication, keys, configuration |
| First Value | One quickstart per main language that ends in a real result, with the expected output shown | Quickstart, first request, hello world |
| Adoption | A second task that matches the audience's job, the API or CLI reference, errors with how to fix each | Guides, examples, reference, error codes |
| Expansion | Limits and quotas, production checklist, changelog, versioning and migration, plans and upgrades | Rate limits, production, changelog, migration guides |
| Advocacy | Where to ask and report, how to contribute, community links, examples others built | Support, community, contributing, showcase |

## Quickstart checks (read, not run)

For each quickstart, line by line:

1. Every import or require is shown.
2. Every placeholder (key, ID, URL) is named and says where to get it.
3. Install commands match the package name in the reference and the newest release.
4. Every step is stated; nothing depends on an earlier page the quickstart does not link.
5. The expected output is shown.
6. Names in the code (methods, parameters, flags) match the reference page.
7. The page says how long it takes or how many steps there are, and that matches what you counted.

A failed check is "broken as read" with the line quoted. Never claim the code fails when run.

## Freshness checks

- Last updated date, when the page shows one; older than the newest breaking change in the changelog is stale.
- Version numbers, method names, and screenshots match the newest release notes.
- Links to removed pages (a 404 on fetch) are broken.

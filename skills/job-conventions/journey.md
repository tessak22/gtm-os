# The developer journey: seven stages

Every job and skill that talks about the developer journey uses these seven stages, in this order, with these names. A report never uses a shorter or older version of the journey.

| # | Stage | The developer is done when | Default benchmark | Default milestone event |
|---|---|---|---|---|
| 1 | Discovery | They can say what the product does and who it is for | Under 60 seconds: one scroll of the landing page and the README | `site_visited` (first visit to the site or docs, with its source) |
| 2 | First Impression | They know the free tier, the price, and where to try it | Pricing and the free tier one click from the landing page; under 2 minutes | `signup_completed` |
| 3 | Onboarding Setup | They have an account, a key, and the SDK or CLI installed | Verification email in under 2 minutes; installed and signed in within 5 minutes | `setup_completed` (key created, SDK installed, or first request received) |
| 4 | First Value | The quickstart's first call returns a real result | Under 10 minutes from the first page load | `first_value_reached` (first successful use of the core job) |
| 5 | Adoption | A second, different task works, and a mistake gets an error that says how to fix it | The API reference and a second example one click from the quickstart | `core_action_repeated` (the core job on 3 distinct days within 28) |
| 6 | Expansion | They know how changes reach them, how to run in production, and how usage grows | Changelog, limits, and plans one click from the docs | `usage_expanded` (a second project, a teammate invited, or a plan upgrade) |
| 7 | Advocacy | They know where to ask, where to share, and who else uses it | Community and feedback paths one click from the homepage or docs | `product_shared` (an invite, a referral, a share, or a public mention) |

## Product overrides

The `## Developer journey` section of the audience profile (`profile/<product>/audience.md`, or the audience in Quiver) can restate any stage's "done when", benchmark, or milestone event for this product. Where it does, it wins over this table. Why: First Value for a database is not First Value for an email API.

## Time to value

- **Walked** (journey-audit): from the first page load in Discovery to the First Value exit, waits included.
- **Measured** (analytics, journey-metrics): from the First Impression milestone to the First Value milestone, as a median and 75th percentile in days or hours.

Say which one a number is. Why: the two are measured from different start points and cannot be compared as one series.

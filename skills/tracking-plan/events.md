# Questions and candidate events per stage

Part of the `tracking-plan` skill. Replace each starting question with the team's own when they have one.

| Stage | Question | Decision it informs | Candidate milestone | Fires |
|---|---|---|---|---|
| Discovery | Which sources send visitors who go on to sign up? | Where to spend effort | `site_visited` (first visit, with source) | Browser |
| First Impression | What share of visitors sign up, and from which pages? | What the homepage and pricing lead with | `signup_completed` | Server |
| Onboarding Setup | What share of signups have a key and the SDK or CLI working within a day? | Which setup step to fix | `setup_completed` (or `api_key_created` plus `first_request_received`) | Server |
| First Value | What share reach the first real result, and how long does it take? | What onboarding changes | `first_value_reached` (the product's own first result) | Server |
| Adoption | What share use the core job again in the following weeks? | Which feature to teach next | `core_action_repeated` (the core job on 3 distinct days in 28) | Server |
| Expansion | Which accounts add projects, teammates, or move up a plan? | Who to talk to about growing | `usage_expanded` (or `teammate_invited`, `plan_upgraded`) | Server |
| Advocacy | Which developers share, refer, or write about the product? | Who to ask for proof and talks | `product_shared` (or `referral_sent`, public mentions counted by hand) | Server, or counted |

## Properties on every event

| Property | Type | Notes |
|---|---|---|
| `distinct_id` | string | Anonymous id before signup, user id after |
| `account_id` | string | The team or organization; absent only before signup |
| `surface` | one of: web, docs, app, api, sdk, cli | Where the event came from |
| `source` | string | First-touch `utm_source`, copied from the user at signup |
| `environment` | one of: production, sandbox | Keeps test traffic out of the funnel |

Stage events add what their question needs, for example `duration_ms` on `first_value_reached` or `plan` on `usage_expanded`. Booleans start with `is_` or `has_`; durations end in their unit; timestamps are UTC.

## Naming

- `<object>_<past-tense action>`, lowercase with underscores.
- One event per meaning. A failure is its own event (`first_request_failed`), not a property on the success.
- No person, customer, or experiment names in event names.

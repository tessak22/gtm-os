# Plan layout and the live check

Part of the `tracking-plan` skill.

## Layout

```
# Tracking Plan: <product>, YYYY-MM-DD

First Value for this audience: <in their words>
Unit: <developer or account>. Adoption threshold: <for example 3 distinct days in 28>.

| Stage | Question | Milestone event | Definition | Properties | Surface | Fires | Where to check | Status |
Seven rows, Discovery to Advocacy. Status: live, needs a change, missing, or not checked.

## Properties on every event
## Other events            (only ones that answer a listed question)
## Where to check          (per event: the analytics view, saved report, or query, and how to trigger it to test)
## Work to do              (per missing or changed event: what to add, where it fires, who owns it)
## Open questions          (consent, telemetry, retention; and any stage with no agreed definition)
```

## The live check (needs a read-only analytics connector)

List the events firing over a period you name, with their volume and properties. Compare with the plan:

| In the plan | Live | Status |
|---|---|---|
| Yes | Same name and properties | live |
| Yes | Different name or missing properties | needs a change |
| Yes | No | missing |
| No | Yes, answers a listed question | add to the plan |
| No | Yes, answers no question | list as a candidate to retire; the person decides |

Without a connector, every status is "not checked", and "Where to check" says what to look for once events fire: trigger the action yourself, then find the event and its properties in the analytics tool's live event view.

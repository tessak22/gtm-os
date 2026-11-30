# Early adopters report format

Part of the `early-adopters` job. Title: `Early Adopters YYYY-MM-DD`. Save through the store per `job-conventions` (job `early-adopters`; Quiver tags `gtm-job`, `early-adopters`, the product). No names, emails, or handles anywhere.

```
# Early Adopters: <product>, YYYY-MM-DD

## Program
| Tier | Members | Quiet 21+ days | Case study candidates | TAB members |

## Needs attention
| ID | Tier | Company | Why (quiet n days, case study ready, TAB ready) | Draft |
The Draft column names the heading in the local drafts file.

## TAB agenda: <quarter>          (only when prep is due)

## Roster updates                 (only when a connector showed something newer)
| ID | Column | Roster says | Source says | Source |

## Coverage
Roster rows read, connectors used or missing.
```

## Decisions

```
- D1 | <product> | early-adopters | Send the check-in in <drafts file> to the <tier> member <id> at <company> (quiet <n> days)? | recommend: yes | evidence: <roster path> | artifact: <saved report path or URL>
- D2 | <product> | early-adopters | Send the case study ask in <drafts file> to <id> at <company> and mark them as asked? | recommend: yes | evidence: <roster path> | artifact: <saved report path or URL>
- D3 | <product> | early-adopters | Invite <id> at <company> to the Technical Advisory Board with the invite in <drafts file>? | recommend: yes | evidence: <roster path> | artifact: <saved report path or URL>
- D4 | <product> | early-adopters | Schedule the <quarter> TAB meeting and send the agenda in this report? | recommend: yes | evidence: <newest feedback-loop report> | artifact: <saved report path or URL>
- D5 | <product> | early-adopters | Update the roster with the changes listed in this report? | recommend: yes | evidence: <connector source> | artifact: <saved report path or URL>
```

Most days quiet first, then candidates, then TAB prep, then roster updates. Recommend no for a TAB invite when the member's feedback is mostly praise. The first-run fill-in decision:

```
- D1 | <product> | early-adopters | Fill in outputs/early-adopters/<product>/roster.md with your early adopters, then rerun early-adopters? | recommend: yes | evidence: outputs/early-adopters/<product>/roster.md | artifact: none
```

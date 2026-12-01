# Format `confluence` -> `confluence-page.md`

One page for the team's Confluence. The readers are BA, PM, QA and developers who want the overview. It sits in the middle: the main cases, while edge cases, log lines, queries and code stay in the other files. Nothing is published.

## Template

~~~markdown
# {{the feature or the problem, in product words}}

{{Status: Bug confirmed / Works as designed / Waiting for decisions}} · {{[KEY](link)}}

**{{the outcome in 1-2 sentences: what the situation is, what is decided or open}}**

## How it works
```mermaid
{{main flow in business terms, up to about 12 nodes}}
```
1. {{the same flow as numbered steps}}

## Requirements
| ID | Requirement | Source | Today |
| --- | --- | --- | --- |

## Main cases
| Case | What happens | Result |
| --- | --- | --- |

## Impact
{{who, what, how often: one to three lines, numbers from impact.md when it exists}}

## Decisions
| Decision | Who or where | Date |
| --- | --- | --- |

## Open questions
| Question | Who can answer | Status |
| --- | --- | --- |
~~~

## Checks

- The bold outcome line comes right after the status line.
- No class, table or method names, no log lines, SQL or code.
- The cases table has about 3-7 rows: typical paths and the case from the ticket.
- Leave out "Decisions" and "Open questions" when they are empty. There is no Background and no Related section.
- No more than 70 lines.

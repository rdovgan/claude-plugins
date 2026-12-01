# Format `confluence` -> `confluence-page.md`

One page in the style of a team Confluence page, ready to paste. The reader is anyone on the team: BA, PM, QA, or a developer who wants the overview. It sits at a middle level of detail, so edge cases, code and the steps stay in `analysis.md`. Nothing is published: the Atlassian tools are read-only here.

## Template

~~~markdown
# {{the feature or the problem, in product words}}

| Status | Jira | Updated |
| --- | --- | --- |
| {{Analysed / Waiting for decisions / Ready for development}} | {{[KEY](link)}} | {{YYYY-MM-DD}} |

{{3-5 sentences: the outcome - what is decided or recommended, what changes for users, effort S/M/L, what is still open}}

## How it works
```mermaid
{{main flow in business terms, up to about 12 nodes; only if it helps}}
```
1. {{the same flow as numbered steps, in plain words}}

## Requirements
| ID | Requirement | Today |
| --- | --- | --- |
| R1 | {{plain wording}} | {{matches / does not match / unclear}} |

## Main cases
| Case | Result |
| --- | --- |
| {{typical path or the case from the ticket}} | {{expected / differs: how}} |

## Solution
{{the recommended option in plain words: what changes for users and processes, main risk; other options one line each}}

## Decisions
| Decision | Who / where | Date |
| --- | --- | --- |

## Open questions
| Question | Who answers |
| --- | --- |
~~~

## How to write it

- The paragraph under the header table is the answer. Someone who reads only that paragraph knows the outcome. The page has no background section.
- Use product words: screens, statuses, roles, partners, fields. No class, table or method names, no log lines, SQL or code.
- List 3-7 main cases.
- Mark confirmed facts and assumptions.
- Drop "Decisions" and "Open questions" when they are empty.
- Mask personal and secret data.
- After writing, tell the user in one line how to paste it. In Confluence Cloud, use `+` -> Markdown, or paste into the editor. A mermaid block needs a Mermaid macro.

## Checks

- The first text after the header table is the outcome, not the history of the ticket.
- No code identifiers or code blocks other than mermaid.
- No "Background", "Related" or links section. The Jira link lives in the header table.
- No more than about 80 lines.

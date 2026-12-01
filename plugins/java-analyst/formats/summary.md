# Format `summary` -> `analysis.md`

The analysis of the task in one file. The reader is a developer who will implement it alone and may not know the legacy code. They open the file to learn what to build, where, and in what order.

## Template

~~~markdown
# {{KEY}}: {{recommended solution in one line, e.g. "Validate the rate in RateService before saving; no schema change"}}

- Effort: {{S/M/L}} · Main risk: {{risk - mitigation}}
- Repositories: {{repo (module), ...}}

## How it works now
- {{fact}} - `{{repo/path/File.java}}` `{{method}}`: {{what it means for this task}}

```mermaid
{{only if the flow, the sequence or the states cannot be followed in text: current vs proposed, up to about 15 nodes}}
```

## Requirements
| R | Requirement | Handled today | Change |
| --- | --- | --- | --- |
| R1 | {{short wording}} | {{`File.java` method, or "not handled"}} | {{what must change, or "nothing"}} |

## Options
| | {{A: name}} (recommended) | {{B: name}} |
| --- | --- | --- |
| Idea | {{one line}} | {{one line}} |
| Covers | {{R-ids}} | {{R-ids; name the ones left out}} |
| Risk | {{...}} | {{...}} |
| Effort | {{S/M/L}} | {{S/M/L}} |

Why {{A}}: {{reasons tied to the findings and the decisions}}. It changes if: {{condition}}.

```java
// {{target repo/path/File.java}}
{{sketch of the recommended option against the real classes}}
```

## Plan
Branch `{{fix|feature|epic}}/{{TICKET}}/{{Short-description}}` from `{{base}}`{{; DB change deployed first / merge order across repositories, when they apply}}.

### 1. {{step}}
- R: {{R-ids}} · Files: `{{repo/path/File.java}}`
- {{what to do}}
- [ ] {{verifiable criterion}}
- Tests: {{test class - what it verifies}}

## Traps
- {{what looks right but breaks here}} - `{{evidence}}`

## Open questions
- {{question}} - {{who answers}}; blocks step {{n}}
~~~

## How to write it

- The title line is the recommendation. If the task is wrong, impossible or already done, the title says so and the file stays short.
- "How it works now" holds only the facts the plan depends on. Each fact carries its evidence inline. Mark an unverified point "assumption: <how to verify>".
- One requirements table, so coverage is not repeated in the plan. Every `R*` is covered by a step or marked "out of scope: <reason>" in the Change column.
- Options: 2-3 realistic ones in one table, or one row of reasons when only one option is realistic. Only the recommended option gets a code sketch. The sketch is an illustration in a code block and is never applied. Do not add a sentence saying so.
- The plan has ordered steps. The developer ticks the boxes. Prerequisites go in the one line above the steps.
- Cut "Traps" and "Open questions" when they are empty. Add impact on other repositories only as a step or a trap, never as a separate inventory.

## Checks

- The first line is `# <KEY>: <recommendation>`. The next lines are effort and risk, not background or the restated ticket.
- Every cited file, class and method exists.
- `R*` appear in the requirements table and in the steps.
- Each step has files, at least one `- [ ]` criterion and tests.
- No repeats: the reasons for the recommendation appear once, and the requirements appear once in the table.
- No more than about 150 lines. Past that, a section is too detailed.

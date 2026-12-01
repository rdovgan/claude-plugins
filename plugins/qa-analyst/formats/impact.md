# Format `impact` -> `impact.md`

How big the problem is, counted in the data. The reader is QA, a PM or a lead deciding priority, a hotfix or a data correction.

## Template

~~~markdown
# Impact: {{KEY}}

**{{N affected records (share of all)}}, {{growing / stable / stopped since DATE}}: {{severity critical / major / minor}} - {{why, in one line}}**

## Conclusions
- {{who suffers most and why}}
- {{what it means for the fix: hotfix or not, data correction or not}}
- {{what the numbers prove and what they only suggest}}

## Numbers
| Measure | Value | Query |
| --- | --- | --- |
| {{affected records}} | {{n, share}} | Q1 |

### By {{status / partner / day}}
| {{Dimension}} | Affected | Of all | Share |
| --- | --- | --- | --- |

## Queries
{{env and period in one line}}

Q1. {{what it counts}}
```sql
SELECT ...
```

Not counted: {{what could not be counted and why}}
~~~

## Checks

- The line after the `# ` title is the bold result: size, trend, severity.
- `## Conclusions` comes before the tables.
- Every number in a table points to its query `Q*`, and every `Q*` is written out under "Queries".
- Use 2-3 breakdowns, the ones that explain the problem.
- Write the "Not counted" line only when something truly was not counted. Without database access, it says so and the numbers come only from the logs or the ticket.
- No program code.
- No more than 70 lines.

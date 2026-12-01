# Format `decision` -> `decision-table.md`

Which result the system must give for every combination of conditions, and what it gives today. The reader is QA testing logic with many conditions. Expected results come from the requirements `R*`.

## Template

```markdown
# Decision table: {{KEY}}

**{{N of M combinations behave wrongly; K are not defined by the requirements}}**

## Conclusions
- {{what the wrong combinations have in common}}
- {{which rows matter most to test and why}}

## Conditions
| Condition | Values | From |
| --- | --- | --- |
| C1 {{name}} | {{values}} | {{R-id, screen, field}} |

## Table
| # | C1 | C2 | Expected | Req | Today | TC |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | {{value}} | {{value or "any"}} | {{result}} | {{R-id}} | {{matches / differs: how / unknown}} | {{TC-id}} |

## Transitions
| From | Event | To | Allowed | Req | Today |
| --- | --- | --- | --- | --- | --- |

## Gaps in the requirements
- {{combination the requirements do not define - question for whom}}
```

## Checks

- The bold result line comes first, then `## Conclusions` before the tables.
- Every expected result names its `R*`.
- Leave out "Transitions" when statuses do not matter, and leave out "Gaps" when there are none.
- No more than about 20 rows per table. Split a bigger one by a main condition.
- No program code.

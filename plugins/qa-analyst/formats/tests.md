# Format `tests` -> `test-cases.md`

Test cases that a QA engineer runs as written and can move into a test management tool as they are. Expected results come from the requirements `R*`, not from how the system behaves today.

## Template

```markdown
# Test cases: {{KEY}}

Environment: {{env}} · Preconditions for all: {{accounts, roles, settings, flags}}

### TC-1. {{what is checked, in product words}}
{{R-ids}} · {{positive / negative / edge / regression}} · {{high / medium / low}}
Preconditions: {{state}} · Data: {{records and how to get them, masked}}

| # | Step | Expected result |
| --- | --- | --- |
| 1 | {{action}} | {{what the user sees, what is stored or sent}} |

Verify beyond the screen: {{query, log line or status}}

## Coverage
| Requirement | Test cases |
| --- | --- |
| R1 | {{TC-ids, or "not testable: reason"}} |
```

## Checks

- Every case has `### TC-N`, its requirement ids, a type and a priority, and a steps table with an expected result on every step.
- Steps use concrete (masked) values. No "check that it works".
- The coverage table lists every `R*`.
- Leave out "Verify beyond the screen" when there is nothing beyond the screen.
- No program code. A SQL check query is allowed.

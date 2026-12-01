---
name: present-tests
description: Output format "tests" (on by default) - write test-cases.md, test cases TC-1, TC-2, ... with requirements, type, priority, preconditions, test data and a steps table with an expected result on every step, plus the coverage of every R*. Run by analysis-report when the tests format is in the report. No code.
---

# present-tests

Test cases a QA engineer can run as written and move into a test management tool. Follow `${CLAUDE_PLUGIN_ROOT}/formats/common.md` and `formats/tests.md`, in English: product words, no program code, personal data masked.

**Input:** the task folder `.claude/qa-analysis/<task>/` (`notes.md`, and `01-research.md` and `02-interview.md` when written) and what this conversation established, plus `answer.md` when it is written. Take the expected results from the requirements `R*`, not from the current behaviour.

## Steps

1. Write `.claude/qa-analysis/<task>/test-cases.md` following `formats/tests.md`:
   - test cases `### TC-1`, `### TC-2`, ..., each with the field table (requirements `R*`, type: positive / negative / edge / regression, priority, preconditions, test data) and the steps table `| # | Step | Expected result |`, an expected result on every step;
   - steps are concrete actions on screens or API calls with real (masked) values, so anyone can run the case as written; add the SQL check query to find or verify the data when useful;
   - cover the main path, the case from the ticket, negative and edge cases, and the regression areas the analysis found; for an investigation the first case reproduces the incident, for a fix check the cases retest the fix and its neighbours;
   - the coverage table lists every `R*` with its cases, or "not testable" with the reason.

The Stop hook requires at least one `### TC-N`, a steps table for each case and `R*` references when the format is in the report.

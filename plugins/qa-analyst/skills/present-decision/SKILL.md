---
name: present-decision
description: Output format "decision" - write decision-table.md, the decision table of the business rule (combinations of conditions -> expected result from R*, today's result) and the status transition table, with conclusions on wrong combinations and gaps in the requirements. Run by analysis-report when the decision format is in the report.
---

# present-decision

For logic with many conditions: roles, statuses, types, flags, partner settings. The table shows every combination, so the cases that are easy to miss become visible, and the gaps in the requirements become questions.

**Input:** the task folder `.claude/qa-analysis/<task>/` (`notes.md`, and `01-research.md` and `02-interview.md` when written) and what this conversation established: the requirements `R*`, the real conditions in the code path, the test cases if written (`test-cases.md`).

## Steps

1. List the conditions that change the result (C1, C2, ...) and their values, each with where it comes from: a requirement, a screen, a field. Take them from the requirements and from the conditions the code really checks; a condition the code checks but the requirements do not mention is a finding.
2. Build the table: one row per combination that gives a different result. Merge rows with "any" where a condition does not matter; keep it under about 20 rows, split by a main condition if larger. For each row: the expected result with its `R*`, today's result from the code, logs or data (matches / differs: how / unknown), and the test case that covers it.
3. When statuses matter, add the transition table: from, event, to, allowed or not, requirement, today. Include the forbidden transitions that the system must refuse.
4. Write `decision-table.md` following `${CLAUDE_PLUGIN_ROOT}/formats/decision.md`.
5. Conclusions: which combinations are wrong and what they have in common, which ones the requirements do not define (each becomes a question under "Gaps in the requirements" and under Questions in `answer.md` when the summary is in the report), which are impossible and why, which rows matter most to test.

## Rules

- Follow `${CLAUDE_PLUGIN_ROOT}/formats/common.md` and the format file named above, in English.
- Take numbers only from the sources run in this session: queries, log reads, `git log`. Never use memory or estimates. When something cannot be counted, say so in one line instead of guessing.
- Mask personal and secret data in every table and line.

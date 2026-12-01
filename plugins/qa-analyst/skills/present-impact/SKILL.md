---
name: present-impact
description: Output format "impact" - write impact.md, how many and which records, users and partners the problem touches, counted in the database with a re-runnable SELECT behind every number, broken down by status, partner, period, with a conclusion on size, trend and priority. Run by analysis-report when the impact format is in the report.
---

# present-impact

For the question "how big is this?": a QA engineer, a PM or a lead deciding priority, a hotfix or a data correction.

**Input:** the task folder `.claude/qa-analysis/<task>/` (`notes.md`, and `01-research.md` and `02-interview.md` when written) and what this conversation established: what the problem is and how to recognise an affected record, the tables and fields found.

## Steps

1. Define in one sentence which record counts as affected, and the condition that finds it in the data. If no field or combination of fields marks the case, say so under "Limits" and count what can be counted (for example all records that went through the same path).
2. Count with the `db` MCP server, one `SELECT` per call, read-only: the affected records and their share of all, the first and last case, then breakdowns by the dimensions that matter for this task (status, partner, channel, environment, day). Two or three breakdowns are enough; choose the ones that explain the problem. Aggregate in the query (`COUNT`, `GROUP BY`), do not pull rows.
3. Write `impact.md` following `${CLAUDE_PLUGIN_ROOT}/formats/impact.md`. Every number in the tables refers to its query (`Q1`, `Q2`) under "Queries".
4. Conclusions: size, trend (growing, stable, stopped, and since when), who suffers most and why, what it means for the severity and the fix (hotfix or not, data correction needed or not), what the numbers do not show.

If there is no database access, write only what the logs or the ticket allow and say under "Limits" that the data was not counted.

## Rules

- Follow `${CLAUDE_PLUGIN_ROOT}/formats/common.md` and the format file named above, in English.
- Take numbers only from the sources run in this session: queries, log reads, `git log`. Never use memory or estimates. When something cannot be counted, say so in one line instead of guessing.
- Mask personal and secret data in every table and line.

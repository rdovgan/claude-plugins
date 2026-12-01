---
name: analysis-report
description: Write the report of a QA task in the formats asked for, and only those - summary (answer.md - the verdict, why, next steps, the ticket text), tests, impact, decision, logs, regression, confluence, visual - from the notes, the research and the conversation, then have report-checker check it. Run by /qa-analyst:report (the REPORT button), /qa-analyst:present and /qa-analyst:analyze, or when the user asks for the report in words. Not for answering questions; those are answered in chat. No code examples, never changes code.
---

# analysis-report

**No code changes.** Write documents in `.claude/qa-analysis/<task>/` and nothing else. A report comes at the end of a conversation, once the user has settled the questions and picked the formats. Write those formats and nothing more. Each enabled format is one required file. Anything else, such as a diagram where it really helps, is your call inside those files.

## Who reads it

A QA engineer, possibly not technical, who will test, file or update a ticket, and talk to developers. Write in product words (screens, statuses, users, partners, fields). **No program code**: no snippets, no "how to fix", no implementation options. SQL check queries, `curl` calls, shell commands and masked log lines are allowed as evidence. Class, method and file names go only on the "For the developer:" line of `answer.md`.

## Steps

1. **Formats.** Take the list the caller gives (the flags of the command, or the formats selected now). Before anything else, write it to `.claude/qa-analysis/<task>/.formats`, space separated (for example `summary impact`). The Stop hook checks exactly these formats.
2. **Rules.** Read `${CLAUDE_PLUGIN_ROOT}/formats/common.md` and `formats/<format>.md` for each format. Each format file holds the reader, the template, the checks and the length limit. Write in English.
3. **Sources.** Read `notes.md`, and `01-research.md` and `02-interview.md` when they exist. Use what this conversation established. Re-open the sources you cite (log lines, query results, pages, code) rather than writing from memory of a summary. Research only what the formats need and the conversation did not cover.
4. **Requirements.** The requirements `R*` drive `tests`, `decision` and the "Why" of the summary. If neither `notes.md` nor `01-research.md` numbers them and one of those formats is in the report, first add `## Requirements` with `- **R1** ...` to `notes.md`, each with its source.
5. **Write**, in this order, skipping formats not in the list:
   1. `tests`: run `present-tests` (`test-cases.md`).
   2. `impact`, `decision`, `logs`, `regression`: run `present-impact` (`impact.md`), `present-decision` (`decision-table.md`), `present-logs` (`log-stats.md`, only when the task has logs), `present-regression` (`regression.md`).
   3. `summary`: write `answer.md` following `formats/summary.md`. Use the conclusions of the files above. Point to them, for example "see impact.md", instead of copying their tables.
   4. `confluence`: run `present-confluence` (`confluence-page.md`).
   5. `visual`: run `present-visual` (`visual.json`, `visual.html`, published as a private Artifact).
6. **Check.** Run the `report-checker` subagent. Pass it the folder, the formats with their `.md` files and `${CLAUDE_PLUGIN_ROOT}/formats/`, and nothing from this conversation. Leave `visual` out of the check. If the result is `fail`, fix every listed item and run it again. Stop after 2 rounds of fixes.
7. **Record.** Write the last checker output verbatim to `.check.md` in the folder, after the last edit to the report. The Stop hook requires it to be newer than the report files.

## Rules

- Every file, log line, query result and page you cite must exist. Check with Grep, Read or the tool that produced it.
- Do not propose changes to code, configs, secrets or data. If a fix is obvious, say only what is wrong and where to look, on the "For the developer:" line.
- If research shows the task is wrong, already fixed, a duplicate, or cannot be answered with the access you have, say so in the verdict line and keep the files short.

## Finish

One short message with:

- the folder;
- the verdict in one line;
- the files written;
- the artifact link, if `visual` ran;
- if the last check failed, its open items as a list.

Do not paste the documents.

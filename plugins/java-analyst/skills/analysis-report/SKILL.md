---
name: analysis-report
description: Write the report of a task in the formats asked for, and only those - summary (analysis.md - recommendation, current code, options, plan), dev (dev-guide.md), confluence, visual - from the notes, the research and the conversation, then have report-checker check it. Run by /java-analyst:report (the REPORT button), /java-analyst:present and /java-analyst:analyze, or when the developer asks for the report in words. Not for answering questions: those are answered in chat. Never changes code.
---

# analysis-report

**No code changes.** You write documents in `.claude/analysis/<task>/` and nothing else. Code in the documents is an illustration inside markdown code blocks and is never applied.

A report comes at the end of a conversation. Write the formats the developer picked and nothing more. Each enabled format is one required file. Outside those files, add a diagram or a table wherever it really helps, even when `visual` is off.

## Steps

1. **Formats.** Take the list the caller gives: the flags of the command, or the formats selected now. Before anything else, write it to `.claude/analysis/<task>/.formats`, space separated (for example `summary dev`). The Stop hook checks exactly these formats.
2. **Rules.** Read `${CLAUDE_PLUGIN_ROOT}/formats/common.md` and `formats/<format>.md` for each format. Each format file has the reader, the template, how to write it and the checks. Write in English.
3. **Sources.** Read `notes.md`, plus `01-research.md` and `02-interview.md` when they exist, and use what this conversation established. Re-open the key source files you cite rather than writing from memory of a summary. Research only what the formats need and the conversation did not cover.
4. **Requirements.** The requirements `R*` are the backbone of `summary` and `dev`. If neither `notes.md` nor `01-research.md` numbers them, first add `## Requirements` to `notes.md` with `- **R1** ...` lines, each with its source.
5. **Write**, in this order, skipping formats not in the list:
   1. `summary` -> `analysis.md`;
   2. `dev` -> the `present-dev-guide` skill (`dev-guide.md`);
   3. `confluence` -> the `present-confluence` skill (`confluence-page.md`);
   4. `visual` -> the `present-visual` skill (`visual.json`, `visual.html`, published as a private Artifact).
6. **Check.** Run the `report-checker` subagent. Pass it the folder, the formats with their files (`visual.json` for visual) and `${CLAUDE_PLUGIN_ROOT}/formats/`, and nothing from this conversation. If the result is `fail`, fix every listed item and run it again. For visual, fix `visual.json` and rebuild. Stop after 2 rounds of fixes.
7. **Record.** Write the last checker output verbatim to `.check.md` in the folder, after the last edit to the report. The Stop hook requires it to be newer than the report files.

## Finish

One short message with:

- the folder;
- the recommendation in one line;
- the files written;
- the artifact link, if `visual` ran;
- the open questions;
- if the last check failed, its open items as a list.

Do not paste the documents.

## Rules

- Every file or class you cite must exist. Check with Grep or Read.
- Do not propose changes to secrets, prod configs or credentials.
- If research shows the task is wrong, impossible or already done, the title line of `analysis.md` says so and the documents stay short.

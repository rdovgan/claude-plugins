---
name: task-report
description: Write the report of a task in the formats asked for, and only those - pr (PR description), qa (message to QA, after a code change or after an investigation with no code), review (self-review by java-reviewer), summary (session note in Obsidian) - into .claude/reports/<KEY>/, then have report-checker check it. Run by /java-developer:report (the REPORT button) or when the developer asks for the PR description, a QA message or the report in words. Never unasked.
---

# task-report

Write the formats asked for and nothing more. Do not change code here. If the report shows a gap, such as failing tests or an open criterion, say so instead of fixing it quietly.

## Steps

1. **Formats.** Take the list the caller gives. Before anything else, write it to `.claude/reports/<KEY>/.formats`, space separated (for example `pr qa`). The Stop hook checks exactly these formats.
2. **Rules.** Read `${CLAUDE_PLUGIN_ROOT}/formats/common.md` and `formats/<format>.md` for each format. Each format file holds the reader, the template and the checks. These replace any habit of writing an intro or a summary.
3. **Sources.** Gather only what the formats need. Use the spec `.claude/specs/<KEY>.md` if there is one. Use the diff of the branch against its base (`git diff <base>...HEAD --stat`, then the files that matter), `git log <base>..HEAD`, the last test run in this session, the ticket, and this conversation: the queries run, endpoints called and logs read during an investigation. Every statement must come from them.
4. **Write**, in this order, skipping formats not in the list:
   1. `review`: run the `java-reviewer` subagent on the branch against the base, then save `review.md` following `formats/review.md`.
   2. `pr`: write `pr.md`.
   3. `qa`: pick the kind as `formats/qa.md` says, write it to `.qa-kind`, then write `qa.md`.
   4. `summary`: run the `session-summary` skill. The note goes to the Obsidian vault, not this folder, and is not checked here.
5. **Check.** Run the `report-checker` subagent. Pass it the folder, the formats with their files and `${CLAUDE_PLUGIN_ROOT}/formats/`, and nothing from this conversation. If the result is `fail`, fix every listed item and run it again. Stop after 2 rounds of fixes.
6. **Record.** Write the last checker output verbatim to `.check.md` in the folder, after the last edit to the report. The Stop hook requires it to be newer than the report files.

## Finish

One short message with:

- the folder;
- the files written;
- the `qa` kind;
- the review verdict, if `review` ran;
- what is not done yet;
- if the last check failed, its open items as a list, so the developer can decide.

Do not paste the documents.

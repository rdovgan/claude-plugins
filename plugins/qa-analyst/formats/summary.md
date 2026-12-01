# Format `summary` -> `answer.md`

The answer to the QA task and the text to paste into the ticket. The reader is a QA engineer, maybe not technical, who will test, file or update a ticket, and talk to developers.

## Template

~~~markdown
# {{KEY}}: {{short title}}

**{{Verdict: Bug / Works as designed / Requirement gap / Data or config problem / Environment or integration problem / Cannot tell yet}}: {{the answer in one plain sentence}}** (confidence: {{high / medium / low}})

## Why
- {{fact in product words}}
  ```sql
  {{query, curl call or masked log line that shows it}}
  ```
  {{what the result shows}}
- Assumption: {{statement}} - confirm by: {{check}}

## Affected
{{who and what: users, partners, channels; how often, since when}}

## Next for QA
- {{file the bug below / run TC-1..TC-4 / retest after X / ask Q1}}

## For the ticket
~~~

Under "For the ticket", write one of these, ready to paste:

- **Bug.** Title `<where> - <what goes wrong> - <condition>`. Then environment, preconditions, steps, expected (with `R*`), actual, evidence (ids, masked lines) and severity with its reason.
- **Not a bug.** A comment of 2-5 lines: the result, what it rests on, the next step. It never opens with a description of the problem.

Then, only when they exist:

- `## Questions` with `- **Q1** to <role>: <question> - matters because <impact>`.
- One line `For the developer:` with the places to look: `repo/path/File.java` `method`, the log source, the tables. No code.

Add a mermaid flow in business terms (now vs required, or the timeline of the case) only when the cause cannot be followed in text.

## Checks

- The line after the `# ` title is the bold verdict line with a confidence.
- Every fact under "Why" has its evidence right under it, or names the requirement `R*` or page it comes from.
- Assumptions are marked "Assumption:".
- "For the ticket" is a bug report or a comment, not both, and it is short.
- Class, method and file names appear only on the "For the developer:" line.
- No program code. SQL, curl, shell commands and masked log lines are allowed.
- No more than 60 lines.

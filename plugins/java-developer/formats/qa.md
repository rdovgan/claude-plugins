# Format `qa` -> `qa.md`

A message to the QA engineer. It is pasted into the Jira ticket as it is. The reader tests the product and does not read code.

## Kind

Pick it yourself and do not ask:

- **change**: the branch has commits or uncommitted changes against its base (`git diff <base>...HEAD --stat` and `git status --short` are not empty). QA tests what changed.
- **investigation**: the code did not change. The work was research, such as a bug that is not ours, a data or config problem, or how something works. QA gets the answer and the way to see it for themselves.

`--qa=change` or `--qa=investigation` in the arguments overrides the choice. Write the kind (`change` or `investigation`) to `.qa-kind` in the report folder. The Stop hook reads it there, so the pasted text stays clean.

## Template: investigation

~~~markdown
**{{KEY}}: {{the answer in one line, e.g. "Bookings stay PENDING because the partner returns 409 on confirm; not our bug"}}**

{{1-3 sentences: what happens and why, whether it is a bug and whose}}

How to see it:
1. {{DB / endpoint / log / screen}} on {{env}}:
   ```sql
   {{SELECT that shows it, masked}}
   ```
   {{what the result shows and what to look at}}
2. {{next check, same shape: curl call, log search, screen path}}

What QA should do: {{retest after X is deployed / confirm on stage with Y / file a bug for the partner / nothing}}
Open: {{question - who answers}}
~~~

Give 1-4 checks, each on an environment QA can reach. Make the checks prove the answer line.

## Template: change

```markdown
**{{KEY}}: {{what a user sees differently now, in one line}}**

Test on: {{env, build or "after merge to <branch>"}} · PR: {{link or "not opened yet"}}

| # | Do | Expect |
| --- | --- | --- |
| 1 | {{action in product words}} | {{what the user sees, what is stored or sent}} |

Test data: {{accounts, partners, records; masked}}
Also retest: {{area that shares the changed code or data - why}}
Not included: {{part of the ticket not done or not testable here}}
```

Write one row per acceptance criterion of the spec, plus the bug's reproduction for a fix. When the result can only be seen in the DB or a log, put the query or the log line in the Expect cell.

## Checks

- The first line is a bold line with the key and the answer or the change. Neither kind has a "What changed" or "Background" section.
- investigation: at least one check with a command or query, or an exact screen path, followed by what it shows. The "What QA should do" line is filled.
- change: a steps table with at least one row. No class, method or file names in the steps.
- Drop the "Open", "Also retest" and "Not included" lines when they would say nothing.
- No more than 25 lines, code blocks included.

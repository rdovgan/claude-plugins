# Format `regression` -> `regression.md`

What to retest after a fix or a release, and in what order. The reader is QA planning the retest.

## Template

```markdown
# Regression: {{KEY}}

**Risk {{high / medium / low}}: full retest of {{areas}}, smoke check of {{areas}}**

{{from}} -> {{to}} in {{repositories}}

## Checklist
- [ ] {{check in product words, highest priority first}}

## Conclusions
- {{what can be skipped and why}}
- {{what nobody has tested yet}}

## Changes
| Change (product words) | Commits | Area | Req | Risk |
| --- | --- | --- | --- | --- |

## Areas to retest
| # | Area | Why it can break | Priority | Test case |
| --- | --- | --- | --- | --- |
```

## Checks

- The bold risk line comes first, then the checklist.
- Every change names its commits.
- Every area to retest says why it can break: shared code, the same table, the same partner call.
- No diff pasted and no program code.
- No more than 60 lines.

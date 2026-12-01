# Format `pr` -> `pr.md`

The PR title and description, pasted into Bitbucket as they are. The reader is a reviewer who will open the diff next.

## Template

```markdown
{{TICKET}} {{imperative summary}}

## What
- {{change, at the level of behaviour and the main classes}}

## Why
{{TICKET}}: {{the reason in one line}}

## How it was tested
- `mvn -o test` ({{modules}}): {{passed / failed: what / not run: why}}
- {{new or changed tests: class - what they cover}}
- {{manual check: env and result, or why it cannot be checked there}}

## Notes for reviewers
- {{trade-off, risky spot or intentional deviation, with `File.java`}}

## Merge order
1. {{repo - PR}}
```

## Checks

- The first line is the PR title, `<TICKET> <imperative summary>`, with no heading mark.
- What has 1-5 bullets. Every class or file it names is in the diff.
- How it was tested gives the real result of a test run in this session, or says plainly that the tests were not run and why.
- Drop "Notes for reviewers" and "Merge order" when they would say nothing. Merge order is only for changes that span repositories.
- No AI attribution.
- No more than 40 lines.

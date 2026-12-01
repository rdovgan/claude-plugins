# Format `review` -> `review.md`

The `java-reviewer` report on the branch against its base. The reader is the developer, before opening the PR.

## Template

```markdown
## Verdict
{{Ready for PR / Needs changes}}: {{the blocking findings in one line, or "no blockers"}}

## Blocker
- `{{file:line}}` - {{problem}} - {{fix}}

## Must fix
- ...

## Consider
- ...
```

## Checks

- `## Verdict` comes first.
- Every finding has `file:line` on a changed line.
- Drop empty groups.
- A finding left as it is on purpose is marked "intentional: <reason>", and the `pr` format mentions it under notes for reviewers.

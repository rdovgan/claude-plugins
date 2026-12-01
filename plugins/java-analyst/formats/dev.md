# Format `dev` -> `dev-guide.md`

How to build the recommended option in this codebase. The reader is a developer who codes it alone and wants the way explained, not the solution written. `analysis.md` (when it is in the folder) says what to do and in what order. This guide covers how, and does not repeat the plan.

## Template

~~~markdown
# {{KEY}}: how to build {{option name}}

## Design
```mermaid
classDiagram
  {{existing classes as they are; new ones <<new>>, changed members <<changed>>}}
```
- {{class - its role; what is new or changed}}

```mermaid
sequenceDiagram
  {{target call path from the entry point to the stored result}}
```

## Patterns
### {{pattern, e.g. "Validation in the service layer"}} ({{R-ids}})
`{{repo/path/File.java:line}}`
```java
{{excerpt copied from the file, up to about 15 lines}}
```
Take: {{what to copy}}. Avoid: {{legacy part not to copy}}.

## Templates
### `{{target repo/path/File.java}}`
```java
{{skeleton in the codebase style: signatures, // TODO: what to do, see <reference>}}
```

## Test templates
### `{{target test file}}`
```java
{{test class skeleton; one method per requirement with // given / when / then TODOs}}
```

## Traps
- {{trap}}: {{why it breaks here}} - `{{evidence}}`; instead: {{what to do}}
~~~

## How to write it

- Find the reference code first: code in this codebase or a sibling repository that already solves a similar problem the team's way. Use `code-explorer` when the area is large. Prefer recent, clean code. If the only examples are legacy, say what not to copy.
- Copy excerpts from the file. Never retype them from memory or invent them.
- A template stops at the signature and the TODO. No business logic, finished conditions or complete queries.
- Name a design pattern (strategy, adapter, ...) only when it really fits this code.
- Tie each pattern, template and test to the `R*` it serves.
- Leave out a trap that `analysis.md` already lists.

## Checks

- Has a `classDiagram` or a `sequenceDiagram`, and at least one code block of reference code or a template.
- Every excerpt matches its file and line.
- Templates contain TODOs, not finished logic.
- `R*` are referenced.
- No step list, effort or option comparison: those belong to `analysis.md`.

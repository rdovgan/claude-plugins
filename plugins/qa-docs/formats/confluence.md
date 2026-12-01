# Format `confluence` -> `confluence/*.html`

The domain document as Confluence pages, built by `domain-confluence` from the verified `doc/`. The readers are QA, analysts, product and support, who come with a question about the domain.

## Checks

- Every page opens with an info panel of key facts: values, statuses, the rule that matters most. It does not describe the page ("This page describes...").
- No sections for background, sources or related pages. Commits and requirement links sit only in the collapsed "How this page was made" on the root page.
- Facts only from `doc/`. Every statement in a "Code references" expand points to a line that exists.
- Business words in the text. Class and method names appear only inside the "Code references" expands.
- No fact repeated across pages. Link to `rules.html#brN` instead.
- No more than 3 panels on a page. A process page fits on about two screens.

# Format `visual` -> `visual.json` and `visual.html`

An interactive page for readers who take things in visually, published as a private Artifact. It is built from the fixed template `templates/visual/visual.html`, so you write only the data. The data shape and the build steps are in the `present-visual` skill.

## Content rules

- `verdict.summary` is the recommendation, up to about 200 characters. It does not restate the task.
- Visible texts are short: every `title`, `name`, `summary` and `label` is up to about 80 characters. Reasons and detail go into `info`.
- Leave out every section the task has nothing for. Leave out `sources`.
- `meta.lang` is `en`.
- No code on the page. File paths in `steps.files` are fine.
- Nothing secret or personal: the page leaves the machine.

## Checks (report-checker reads `visual.json`)

- `verdict.summary` gives the recommendation itself, not a description of the analysis.
- `options` has exactly one `recommended`. `steps` and `options` match `analysis.md` when it exists.
- No secrets, host names, IP addresses or personal data in any field.

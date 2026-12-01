# Changelog

Format: [Keep a Changelog](https://keepachangelog.com/), versions follow semver. Every behavior change bumps the version in `plugin.json`.

## java-developer [0.13.0], java-analyst [0.11.0], qa-analyst [0.7.0] and qa-docs [0.7.0] - 2026-12-01

### Changed
- Result-first outputs (D-50). Reports, Jira comments and chat answers open with the result. They have no intro, no restated problem, no closing recap, and no sources, reading order or metadata. Reports are in English. The rules are in `formats/common.md`, the same file in all four plugins.
- Each format has a contract, `formats/<format>.md`, holding its reader, template, checks and length limit. The contracts replace the old report templates.
- One file per format; an enabled format is a required file. Diagrams are drawn where they help, even with `visual` off.
  - java-analyst: `summary` is now one `analysis.md` (was `00`, `03`-`06`); `dev` is `dev-guide.md`.
  - qa-analyst: `summary` is now one `answer.md` (was `00`, `03`, `04`, `06`). The other formats lost their number prefixes: `test-cases.md`, `impact.md`, `decision-table.md`, `log-stats.md`, `regression.md`. Data formats put the conclusions first.
- java-developer: `qa` is now a message to QA, `qa.md` (was `qa-handoff.md`), ready to paste into Jira. It has two kinds, picked from the diff. `change` gives the steps to test. `investigation` covers research with no code: the answer, the queries, endpoint calls or screens that show it, and what QA should do. `--qa=change|investigation` overrides the choice.
- `pr` and `review` open with the PR title and the verdict.
- qa-docs: the domain README and the Confluence root page have no Sources section. Commits and requirement links sit in the status line and in "How this page was made". `/qa-docs:ask` answers start with the answer.

### Added
- `report-checker` subagent in every plugin. After the report is written, it checks the files with a fresh context against the rules and the contracts, greps the cited code, and returns pass/fail with quotes and fixes. The report is fixed for up to 2 rounds; open items are listed to the user. Its verdict is saved to `.check.md`.
- The Stop hooks require `.check.md` to be newer than the report and reject intro, outro and navigation sections. The shared script is `hooks/scripts/checks.sh`.

### Removed
- java-developer `templates/qa-handoff.md` and `templates/pr-description.md`; the report templates of java-analyst and qa-analyst (`01-research.md` and `02-interview.md` stay).

## qa-docs [0.6.2] - 2026-12-01

### Fixed
- `/qa-docs:export` works with the Atlassian MCP server v2, which writes pages with `createConfluenceContent` / `updateConfluenceContent` and runs other operations through `executeRead` / `executeWrite`. The guard refused all of them as "read-only", so no page could be published. It now gives them the same checks as `createConfluencePage` / `updateConfluencePage` (configured space and parent, only pages qa-docs exported, only pages, no moves out of the tree), named or through `executeWrite` on the plugin's own server; lets `executeRead` through for read-style operations (`getContentFormatGuide`, `getConfluenceSpace`) and `discover`; and still blocks `executeDestructive` and every other write. The export skill and the settings template use the new names.

## java-developer [0.12.1], java-analyst [0.10.1], qa-analyst [0.6.1] and qa-docs [0.6.1] - 2026-11-19

### Fixed
- Switching a format or pressing **▶ REPORT** no longer shows `⚠ <plugin>: formats: ...` under the prompt. Claude Code draws a plugin's status line with a ⚠ mark, so the list of formats looked like a warning; the `formats` row above the prompt already shows them, and the status line is gone (D-44).

## java-developer [0.12.0], java-analyst [0.10.0], qa-analyst [0.6.0] and qa-docs [0.6.0] - 2026-11-18

### Added
- Team terms (D-49). In Ukrainian texts the agent keeps terms from the code, Jira and Confluence and developer jargon in English (`nightly rate`, `unbundling`, `задеплоїти`) instead of translating them word for word. The session start gives the rule and the glossary: `reference/glossary.md` of the plugin, `glossary.md` in the workspace root (`JAVA_TEAM_GLOSSARY`), and the project's `.claude/glossary.md` (qa-docs: `qa-docs/glossary.md`), where the agent adds a term the user corrected.
- The Stop hooks send back a report (qa-docs: a document) that contains a translation from the glossary's "Avoid" column; `*` in an entry matches any ending, so case forms are caught. Shared script `hooks/scripts/glossary.sh`, the same in all four plugins.

## java-developer [0.11.0] and qa-docs [0.5.0] - 2026-11-18

### Added
- The `formats` row with the yellow **▶ REPORT** button (D-44, D-47) in java-developer and qa-docs too; all four plugins share `hooks/formats.tsx`.
- java-developer: a report on request (D-48), `/java-developer:report [KEY] [--pr --qa --review --summary]` and the `task-report` skill, into `.claude/reports/<KEY>/` (excluded from git). Formats: `pr` (PR description from the team template, on), `qa` (QA handoff with checks from the acceptance criteria and a Jira comment, new template `qa-handoff.md`, on), `review` (`java-reviewer` report, off), `summary` (session note in Obsidian, off). A new Stop hook, `verify-report.sh`, checks only the formats of the report. `JAVA_DEVELOPER_FORMATS` overrides the options.
- qa-docs: output formats (D-48) `confluence` (on) and `visual` (off, new `domain-visual` skill and `scripts/build-visual.sh`, an interactive overview published as a private Artifact). `/qa-docs:report [slug]` builds them for a documented domain; the Stop hook checks the formats of that run (`.formats.txt`). `QA_DOCS_FORMATS` overrides the options.

### Changed
- qa-docs: after the approval only the selected formats are built; with `confluence` off, `confluence/` is not built (an updated old page still gets it).

## java-analyst [0.9.0] and qa-analyst [0.5.0] - 2026-11-18

### Changed
- Talk first, report on request (D-47). Questions and clarifications are answered in chat without documents; a Jira key in a prompt no longer starts the full workflow. What is settled is kept in a few lines of `<task>/notes.md`. The `analysis-research` and `analysis-interview` skills run only inside `/analyze` (or to fill a gap in a report), not on every question.
- The Stop hook checks only the formats of the report written in this session (listed in `<task>/.formats`, or the format files written when there is none), never a conversation. With only `impact` selected, only `07-impact.md` is required.
- The core documents are a format, `summary`, on by default: qa-analyst `00-README`, `03-flows`, `04-findings`, `06-ticket-notes`; java-analyst `00-README`, `03-flows`, `04-findings`, `05-proposals`, `06-implementation-guide`. `01-research` and `02-interview` are working files of `/analyze`.
- qa-analyst: a test design task no longer forces `05-test-cases.md`; select `tests` for it.
- `/<plugin>:present <format>` no longer needs a finished analysis; it is `/<plugin>:report <task> --<format>`.

### Added
- `/java-analyst:report` and `/qa-analyst:report [task] [--format ...]`: write the report in the selected formats from the notes, the research and the conversation. Saying "make the report" does the same.
- A yellow **▶ REPORT** button at the end of the `formats` row runs the report command with the formats switched on there.

## java-analyst [0.8.1] and qa-analyst [0.4.1] - 2026-11-18

### Fixed
- The `formats` row reads `JAVA_ANALYST_FORMATS` / `QA_ANALYST_FORMATS` the way the shell hooks do: an empty value counts as unset (the row used to show every format off and lock the buttons while the hooks used the plugin options), names are split on commas and spaces, and case does not matter (`Visual, impact` showed `visual` as off although the hooks ran it).

## java-analyst [0.8.0] and qa-analyst [0.4.0] - 2026-11-18

### Changed
- qa-analyst: test cases are an output format, `tests` (D-45), on by default, so nothing changes until someone switches it off. Off, `05-test-cases.md` is not written and the Stop hook does not ask for it, except for a test design task. Per run: `--tests`; for a finished analysis: `/qa-analyst:present tests`. The new `present-tests` skill holds the rules for the cases; `analysis-report` runs it before `00-README.md`.

### Added
- qa-analyst data formats (D-46), each a document with tables and a `## Conclusions` section in plain text, off by default: `impact` (`07-impact.md`, affected records counted in the DB with the queries), `decision` (`08-decision-table.md`, decision and status transition tables against `R*`), `logs` (`09-log-stats.md`, error statistics lined up with deploys and commits), `regression` (`10-regression.md`, changes between two releases, areas to retest, checklist). Flags `--impact --decision --logs --regression`, `/qa-analyst:present <format>`, one skill each (`present-*`). They run after `00-README.md` and before the views, which use their numbers. The Stop hook checks each one that is on.
- Format toggles (D-44): a `formats` row above the prompt shows the plugin's output formats, the enabled ones on a violet background; a click turns one on or off, the same as `/plugin configure`. The enabled formats are also the plugin's status line under the prompt (`formats: dev, visual`). With `*_FORMATS` set the row only shows the formats and says so. Needs a Claude Code build with hooks modules (`hooks/formats.tsx`); the shell hooks work without it.

## [0.10.1], java-analyst [0.7.1], qa-analyst [0.3.1] and qa-docs [0.4.1] - 2026-11-18

### Changed
- The `jira` MCP server uses `https://mcp.atlassian.com/v2/mcp`. Atlassian removes the `/v1/mcp` endpoint on 2027-03-01. Re-authorize the server after the update (`/mcp`).

## qa-analyst [0.3.0] - 2026-11-17

### Changed
- `05-test-scenarios.md` is now `05-test-cases.md`, required for every type of task: test cases `TC-1`, `TC-2`, ... with a field table (requirements, type positive / negative / edge / regression, priority, preconditions, test data) and a steps table with an expected result on every step, ready to move into a test management tool; a coverage table maps every `R*` to its cases. The Stop hook requires at least one `### TC-N` and a steps table for each case.
- The visual page shows the test cases with their type and the expected result of each step.

## qa-analyst [0.2.0] - 2026-11-15

### Added
- Output formats (D-43), switched on in the plugin options (`/plugin configure qa-analyst@team-plugins`, `userConfig`), per run with `--visual` / `--confluence`, or later with the new `/qa-analyst:present <format> [task]`. `QA_ANALYST_FORMATS` overrides the options for one shell.
- `visual` (`present-visual`): an interactive page built by `scripts/build-visual.sh` from `visual.json` and the fixed template `templates/visual/visual.html` (verdict, next steps, flow diagrams side by side, log timeline, requirements donut with filters, checklist of test scenarios with progress, ticket text with a copy button, info buttons for long text, light and dark theme), published as a private Artifact; the link goes into `00-README.md` as `- Visual:`. Personal data is masked and no raw dumps go to the page.
- `confluence` (`present-confluence`): `confluence-page.md`, a middle-depth page for the whole team from `templates/confluence/page.md`.
- The session start hook names the formats that are on; the Stop hook requires their files and rejects program code in `confluence-page.md`.

## java-analyst [0.7.0] - 2026-11-15

### Added
- Output formats (D-43), the same mechanism as in `qa-analyst`: plugin options, `--dev` / `--visual` / `--confluence` per run, `/java-analyst:present <format> [task]`, `JAVA_ANALYST_FORMATS`.
- `dev` (`present-dev-guide`, on by default): `07-dev-guide.md`, a teaching guide for a developer who codes the task alone: class and sequence diagrams of the design, the patterns this codebase uses with real reference code (`path:line`), templates with TODOs for the new pieces and their tests, traps, a requirements map. It explains; it does not write the solution. The Stop hook requires a class or sequence diagram, code blocks and `R*` references in it.
- `visual` and `confluence` as in `qa-analyst`, with solution options (effort, risk, recommended) and the implementation plan on the page instead of test scenarios.

### Fixed
- The main-project hint at session start never fired (escaped `&&`).

## qa-analyst [0.1.0] - 2026-11-15

### Added
- New plugin `qa-analyst` (D-42): task analysis for QA, built from `java-analyst` 0.6.0. `/qa-analyst:analyze <key | link | text | log path>` runs research, interview and report and writes `.claude/qa-analysis/<task>/`: `00-README` (the answer), `01-research`, `02-interview`, `03-flows` (business terms), `04-findings` (verdict, cause, impact, retest areas, technical references for developers), `05-test-scenarios` (`T*`), `06-ticket-notes` (bug report or ticket comment to paste). Plain language, no code examples, no fix proposals.
- Logs as a source: a path, a pasted fragment or a Jira attachment; the `log-reader` agent builds a timeline from big logs and masks personal data. `zcat`, `gzcat`, `zgrep`, `zegrep` are on the read-only Bash allowlist. Research also searches Jira for earlier tickets about the same behaviour.
- The Stop hook also requires an `## Answer` in `00-README.md`, numbered scenarios in `05-test-scenarios.md`, and rejects program code blocks (Java, JS, Python, diff, ...) in the QA documents; mermaid, SQL, log lines and request bodies are allowed.
- The session start hook warns when `java-developer`, `java-analyst` or `qa-docs` is enabled in the same project.

### Fixed (compared to `java-analyst` 0.6.0)
- The main-project hint in `session-start.sh` never fired: the condition had escaped `\&\&`.
- `guard-files.sh` refused a write into a folder that does not exist yet (a new `.claude/qa-analysis/<task>/`) when the project path goes through a symlink; it now resolves the nearest existing ancestor.

## qa-docs [0.4.0] - 2026-10-28

QA feedback: moving a domain to Confluence still took manual work. The pages were dry and written for testers only, and the diagrams were mermaid code with a path on the server.

### Added
- `confluence/` in every domain: the document as Confluence pages, written by the new `domain-confluence` skill from `doc/` after approval. The files are Confluence HTML bodies, exactly what the export sends (`contentFormat: "html"`): info, note and warning panels, status lozenges, Jira cards, a table of contents on long pages, and code references folded into "Code references" expands instead of inline. `pages.json` holds the tree (file, title, source `doc/` page, parent). Templates in `templates/confluence/` follow the team's own pages: the root has "new here? read in this order", the overview picture, a routing table "I need to... → page", processes, "facts people forget", the main differences in a warning panel, terms and sources. Each process page has a summary panel, the diagram, steps, a worked example with numbers, rules, a table "situation / what the user sees / what is stored", edge cases and how to check. Mirror documents get `page.html` and `changes.html` in the old page's structure. Adds no facts.
- `scripts/confluence-pages.sh <domain> [--check]`: checks the pages (tree, unique titles, placeholders, leftover markdown, storage XML, diagrams with their PNG, links between pages) and writes `confluence/preview/` (the pages with Confluence-like styles, pictures and a page tree) to open in a browser. `--check` also reports pages older than `doc/`.
- `scripts/confluence-attach.sh <domain> <page>`: uploads the page's diagrams as attachments through the Confluence REST API with the user's own token (`QA_DOCS_CONFLUENCE_EMAIL`, `QA_DOCS_CONFLUENCE_TOKEN`), only to pages in the domain's `meta.json`. Records them in `meta.json` `confluence.attachments` and skips unchanged PNGs.
- `scripts/confluence-body.sh <domain> <page> [--no-images]`: the body to send, with attachment ids and page URLs filled in (or the PNG path when there is no token).
- `/qa-docs:confluence <slug>`: build or rebuild the pages and the preview; publishes nothing.

### Changed
- `/qa-docs:export` publishes `confluence/` as it is (rebuilding it first if it is older than `doc/`), creates the pages, uploads the pictures, then sends the bodies. Manual edits are compared against the page as read back after the last export. Page ids stay keyed by the `doc/` path, so pages exported by 0.3 are updated in place.
- `/qa-docs:document`, `update-page`, `rewrite` and `domain-verify` build `confluence/` after approval; `/qa-docs:refresh` rebuilds it.
- `check-refs.sh` also checks `<code>` references in `confluence/*.html`. The Stop hook checks the pages. The file guard allows `.html` only in `domains/<slug>/confluence/`. The Bash guard refuses commands that mention the token variables. `/qa-docs:check` reports whether the token and `curl` are available. `server/README.md` covers the token setup.
- 16 more cases in `test-fixtures/qa-docs/test-guards.sh`.

## [0.10.0] - 2026-10-28

### Added
- `spec-reviewer` subagent (java-developer, `model: opus`, read-only): reviews the spec before implementation for ticket requirements no step covers, consumers of changed public methods, endpoints, DTOs and events in the main project and other repositories, DB changes without a changelog or deploy order, access checks the plan drops, and invariants of the touched code (transactions, idempotency, cache). Report is grouped as blocker / must fix / consider, each item backed by `repo/path:line` or a ticket quote. `task-spec` calls it once for complex tasks and for standard ones that touch a contract, a table or several repositories, updates the spec, and tells the user what changed. Until now the stronger model saw only the finished diff, where a gap in the plan is the most expensive to fix.

## qa-docs [0.3.0] - 2026-10-22

QA feedback after the first real run: the document was one long page that was hard to read, it lacked diagrams of the complex processes (in Confluence the diagrams showed only as mermaid code), and there was no way to bring an existing Confluence page up to date.

### Changed
- The document is a set of short linked pages in `domains/<slug>/doc/` instead of one `domain.md`: `README.md` (summary, overview diagram, list of processes, links), `flows/<flow>.md` (one page per process: diagram, steps, rules it applies, error paths, edge cases, what to test), `reference/rules.md`, `states.md`, `data.md`, `config.md`, `integrations.md`, `differences.md`, `open-questions.md`. Rules are stated once in `rules.md` and linked from the process pages. `domain-research` names its sub-flows as the processes that become pages, and `flow-tracer` returns the participants of each flow for its sequence diagram.
- Required diagrams: an overview `flowchart` of actors, systems and data stores; a `sequenceDiagram` per process that crosses more than one component (a `flowchart` otherwise, plus one for decision-heavy logic); a `stateDiagram-v2` per entity with statuses.
- `/qa-docs:export` publishes a page tree: the overview page under the configured parent and the other pages as its children, with links between pages turned into Confluence links. Manual edits are compared per page (`export/last-export/<path>`). Pages of a removed process are emptied with a note; qa-docs does not delete pages.
- `domain-verify` checks the required pages and diagrams, and splits the fact check by page groups. The Stop hook checks the page set, links between pages and that diagrams are rendered. `check-refs.sh` skips `export/` and `source/`.
- `guard-mcp.sh`: page ids in `confluence.pages` count as exported pages (update, create children).

### Added
- `scripts/render-diagrams.sh <domain> [--check]`: every mermaid block in `doc/` is preceded by its picture line `![Title](diagrams/<name>.png)`; the script saves the block as `doc/diagrams/<name>.mmd` and renders `<name>.png` with mermaid-cli when it changed, and reports syntax errors. The PNGs stay on the server: the Atlassian MCP server cannot upload attachments, so Confluence pages keep the mermaid code and name the PNG path. `QA_DOCS_MMDC` and `QA_DOCS_CHROME` in `config.env`; `server/README.md` has the install steps; `/qa-docs:check` and session start report a missing mermaid-cli. Without it everything works without PNGs.
- `/qa-docs:update-page <Confluence link>`: an up-to-date version of an old page in the same structure (same headings, order, tables and terms; content corrected from the code; new behaviour placed in the section where it belongs), plus `doc/changes.md` (was / now / reference for every change, what was confirmed, what could not be checked). Layout `mirror` in `meta.json` with `source` (page id, version). The old page is never edited: the export puts the new page and its "what changed" child under the qa-docs parent and adds one footer comment with the link on the old page (`createConfluenceFooterComment`, allowed by the guard only on a mirror's `source.pageId`, and on the `ask` list). It reuses the facts of a documented domain that covers the same area.
- `/qa-docs:rewrite <slug>`: moves a document of the 0.2 format into the page set from the existing research, without tracing again; session start names such domains.
- 25 more cases in `test-fixtures/qa-docs/test-guards.sh` (renderer with a stub mermaid-cli, page trees, the link comment, the Stop hook on the page set).

## [0.9.0] and java-analyst [0.6.0] - 2026-10-21

### Added
- `task-triage` (java-developer): sizes a new task as **trivial**, **standard** or **complex** right after the ticket is read. Trivial tasks (1-2 files, behavior fully stated, no API, schema or multi-repo change) skip the Confluence sweep, `code-explorer`, the interview, the spec file and `java-reviewer`: a plan of up to 3 lines in chat, the change, the module's tests, a 3-line self-check. Standard runs a light research and a short spec. "quick" and "full" override the level; the agent escalates when a task turns out bigger. Feedback was that one-line fixes ran the full cycle for half an hour.
- `scripts/jira-attachments.sh <KEY>` (java-developer, java-analyst): downloads ticket attachments into `.claude/attachments/<KEY>/` (added to `.gitignore`) through the Jira REST API with a personal API token (`JAVA_TEAM_JIRA_EMAIL`, `JAVA_TEAM_JIRA_TOKEN`, optional `JAVA_TEAM_JIRA_URL`). The Atlassian MCP server returns attachment metadata only, so screenshots and logs could not be opened. `task-research` and `analysis-research` call it when a ticket has attachments that matter and ask the user to paste them when the token is not set. `check-env.sh` and onboarding mention the variables; `templates/settings.json` allows `api.media.atlassian.com`, where Jira redirects attachment downloads.

### Changed
- `task-research` runs `task-triage` after reading the ticket and follows its level; the `prompt-submit` reminder no longer demands a spec for every Jira key. The `CLAUDE.md` template (Workflow, Definition of done), `/java-developer:help`, onboarding and the cheat sheet describe the trivial path. Existing projects pick up the new `CLAUDE.md` text with `/java-developer:update-claude-md`.

### Fixed
- java-analyst: the Bash guard refused the plugin's own `scripts/check-env.sh` and `mark-onboarded.sh`, so `/java-analyst:setup` and onboarding could not run them. Scripts in the plugin's `scripts/` are allowed now, except `db-mcp.sh`.

## qa-docs [0.2.0] - 2026-10-20

### Changed
- Usage limits: one run on a workspace of 30 repositories used two full 5-hour limits. `flow-tracer`, `source-reader` and `fact-checker` run on `model: sonnet` instead of the session model. `domain-research` has a budget (`QA_DOCS_MAX_SUBFLOWS`, default 6 sub-flows, one wave, only the repositories in scope), spot-checks the agents' facts instead of re-reading all the code, and stops after research to ask whether to write the document, trace the rest, or stop. `domain-verify` runs at most 3 `fact-checker` agents on rules, values, states and flow steps only. `domain-scope`, `module-map` and `/qa-docs:refresh` follow the same limits.
- `flow-tracer` and `fact-checker` search inside a repository (`path`), read large files in parts, and report an oversized sub-flow as an open end instead of tracing it all.
- `guard-files.sh` blocks `Grep` with `output_mode: content` over the whole workspace; listing matching files there is still allowed.

### Added
- `/qa-docs:ask <question>`: an answer from the code (existing documents first) with `repo/path:line`, at most 2 agents, no files written.
- `templates/server/ignore` for `<workspace>/.ignore` (build output, dependencies, minified files are not searched); `/qa-docs:check` reports when it is missing. `QA_DOCS_MAX_SUBFLOWS` in `config.env`; session start prints the budget.

### Fixed
- Writing the first file of a new domain was refused when the workspace path contains a symlink (`/var` -> `/private/var` on macOS, a symlinked `/srv`): `qd_realpath` resolved only an existing parent folder. It now resolves the nearest existing ancestor.

## qa-docs [0.1.0] - 2026-10-12

### Added
- New plugin `qa-docs`: domain documentation for QA on a shared server. `/qa-docs:document` runs `domain-scope`, `domain-sources`, `domain-research`, `domain-write`, `domain-verify` and writes `qa-docs/domains/<slug>/`: `00-scope`, `01-sources` (Jira/Confluence claims `D*`), `02-code` (facts `F*` with `repo/path:line` and a verdict per claim), `domain.md` (the document), `03-verification`, `history.md`, `meta.json` (status, commits, Confluence page). Also `/qa-docs:export`, `/qa-docs:refresh`, `/qa-docs:verify`, `/qa-docs:map`, `/qa-docs:check`, `/qa-docs:help`, `/qa-docs:onboarding`.
- Agents: `flow-tracer` (one sub-flow across repositories, facts with references), `source-reader` (Jira/Confluence claims verbatim), `fact-checker` (tries to refute each statement).
- Hooks: sensitive files by name plus `.qa-docs/sensitive.txt`; reads only inside the workspace; writes only documents in `qa-docs/`; per-domain and map locks, released at session end or after `QA_DOCS_LOCK_MINUTES`; read-only Bash with the plugin's own `scripts/` allowed; MCP read-only except Confluence create/update limited to the configured space, parent and pages qa-docs exported; Stop check (meta, placeholders, mermaid, sources, `check-refs.sh`, a history entry, sources moved mid-session). Session start reports stale or failed sources, domains whose code changed, locks, and the export target.
- `server/update-sources.sh` (cron: mirrors `main`/`master`, writes `.qa-docs/sources.tsv`), `server/README.md` (accounts, permissions, cron, settings), `templates/settings.json`, `templates/server/*`. `install.sh` accepts `PLUGIN=qa-docs`.
- `test-fixtures/qa-docs/test-guards.sh`: 46 acceptance cases for the hooks and scripts.

## Unreleased - ported from the `mbp-claude-plugins` fork

### Changed
- `java-team` is replaced by `java-developer` (see the 0.8.0 entry) and the `java-analyst` plugin is added, together with the improvements made in the fork: workspace and module awareness, Confluence reading in research, spec as a live checklist, attribution stripping, onboarding and help commands, `install.sh`, the features cheat sheet.
- Everything specific to the project the fork was built for is removed or made configurable: no default main project (`JAVA_TEAM_MAIN_PROJECT` / `JAVA_ANALYST_MAIN_PROJECT` must be set), `reference/modules.md` and `reference/team-workflow.md` are templates, no Java-line/branch-per-line rules, no demo-branch rules, no revert block, no hardcoded hosts or code style scheme, protected branches are `main`, `master` plus `JAVA_TEAM_PROTECTED_BRANCHES`.

## java-analyst [0.4.0] - 2026-10-07

### Changed
- The write guard is relaxed from "only `.claude/analysis/`" to "no code": inside the project, documentation (`.md .mdx .txt .rst .adoc .puml .mmd .drawio`), `CLAUDE.md`, `.gitignore`, `.mcp.json` and anything under `.claude/` can be written, so the built-in `/init` and settings work. Source code, tests, build files (`pom.xml`, `package.json`), application configs and anything outside the project are still refused. The error message now lists what is allowed.
- The Bash allowlist accepts the usual read-only tools that were refused before: `sed` without `-i`/`w`/`e`, `awk` without output or `system()`, `xargs` with a read-only command, `npm|pnpm|yarn ls|list|view|outdated|explain|why`, and a bare `--version` of `node`, `python`, `java`, and similar. Options that write or run programs stay blocked (`sort -o`, `uniq in out`, `tree -o`, `rg --pre`, `git -c`, `git grep -O`).

### Added
- Onboarding like in `java-developer`: `/java-analyst:onboarding` (3-minute tour) and a first-run hint at session start.
- `/java-analyst:setup`: checks the environment and the project (`scripts/check-env.sh`), shows which settings are missing (marketplace and `enabledPlugins`, allow/deny rules, `additionalDirectories` for sibling repositories), adds them to `.claude/settings.json` after confirmation, and lists the manual steps (Jira login via `/mcp`, DB variables, `/init`). Template: `templates/settings.json`.

## java-analyst [0.3.0] - 2026-10-06

### Added
- Read-only DB server (`.mcp.json`, `scripts/db-mcp.sh`) driven by the same variables as `java-developer`: `JAVA_TEAM_DB_URL`, `JAVA_TEAM_DB_USER`, `JAVA_TEAM_DB_PASSWORD`. `guard-mcp.sh` lets its query tool through only for a single `SELECT`/`SHOW`/`DESCRIBE`/`EXPLAIN` (no `;`, `INTO OUTFILE`, `FOR UPDATE`); an unreadable statement is refused.
- `install.sh` with `PLUGIN=java-analyst` now also checks the DB variables (it skips `JAVA_TEAM_VAULT`, which only `session-summary` in `java-developer` uses).

## [0.8.0] - 2026-10-06

### Added
- Conflict warning: `java-developer` (0.8.0) and `java-analyst` (0.2.1) check `enabledPlugins` (user, project, local settings) at session start; if the other one is enabled too, the agent tells the developer once to disable one. Running both is unsupported: the read-only guards of `java-analyst` block the implementation flow.

### Changed
- The plugin `java-team` is renamed `java-developer`, so the pair reads clearly: `java-analyst` analyses, `java-developer` takes a task through to code. Folder `plugins/java-developer/`, commands `/java-developer:*`, hook message prefix and marketplace entry follow. This is breaking for installed copies: run `claude plugin uninstall java-team@team-plugins` and `claude plugin install java-developer@team-plugins` (or `./install.sh`), and re-run `project-init` (update mode) in projects, which replaces `java-team@team-plugins` in `.claude/settings.json`.
- Kept on purpose: the `<!-- java-team:generated:start/end -->` markers in generated `CLAUDE.md` files (update mode finds sections by them) and the `JAVA_TEAM_*` environment variables (already set on developer machines). Entries below keep the old name.

## [0.7.0] and java-analyst [0.2.0] - 2026-10-06

### Fixed
- Research on big epics read hundreds of tickets but not the Confluence pages attached to them, which hold the main requirements. `task-research` (java-team) and `analysis-research` (java-analyst) now require collecting Confluence references from the epic and every child (remote issue links, URLs in descriptions and comments, a CQL search by key), reading each page in full with its child pages and comments, flagging contradictions and unreadable pages as open questions, and reporting the sources read.
- java-analyst: `01-research.md` has "Requirements and constraints from Confluence" and "Sources" sections; `verify-analysis.sh` blocks finishing when "Sources" is missing.

## java-analyst [0.1.0] - 2026-10-06

### Added
- New plugin `java-analyst`: analysis without implementation. `/java-analyst:analyze` runs `analysis-research`, `analysis-interview`, `analysis-report` and writes `00-README`, `01-research`, `02-interview`, `03-flows`, `04-findings`, `05-proposals`, `06-implementation-guide` to `.claude/analysis/<task>/`. `/java-analyst:help` is the cheat sheet.
- Hooks: read-only guards for files, Bash and MCP; session context with the workspace and module map; Jira-key reminder; Stop check for a complete analysis.
- `install.sh` accepts `PLUGIN=java-analyst`.

## [0.6.0] - 2026-10-06

### Added
- The task spec is a live checklist. `task-spec` has an "Execution" section: after each step run its tests, tick only verified criteria (`[x]`), fill the step's new `Result:` line (`templates/spec.md`), do not start the next step with open criteria, and update the spec when scope changes. `templates/CLAUDE.md` workflow step 4 says the same.
- `session-start.sh` prints the spec progress on start and resume: `N of M steps done. Next: Step K (x criteria open)`, or a hand-off to self-check and review when all steps are done (`jt_spec_progress` in `lib.sh`).
- `verify.sh`: if code changed in the session and no spec criterion was ticked since the session start, it blocks once with a reminder to tick the verified criteria and fill `Result:`. The baseline is stored by `session-start.sh`; the flag keeps it to one reminder per session.

## [0.5.1] - 2026-10-06

### Fixed
- `verify.sh` blocked finishing when a repository's build failed because of the machine, not the code: a repo targeting an older Java built with a newer JDK fails with Lombok `IllegalAccessError ... does not export`. Environment failures (Lombok/JDK mismatch, unsupported class file version, invalid release, `JAVA_HOME`) are now a stderr warning and the repo is listed as "tests not run"; real test failures still block. Multi-repo verification (0.4.0) made this show up in sibling repos whose files were touched by a branch checkout.

## [0.5.0] - 2026-10-05

### Added
- "Main project" knowledge: an optional repository with the core business logic. `reference/modules.md` describes it; `session-start.sh` tells the agent in every other repository when `JAVA_TEAM_MAIN_PROJECT` is set; `project-init` writes a "Related repositories" section (new `{{RELATED_SECTION}}` in `templates/CLAUDE.md`) into each project's `CLAUDE.md`.

## [0.4.0] - 2026-10-05

### Added
- Workspace awareness: repositories sit next to each other in one folder (the parent of the project; override with `JAVA_TEAM_WORKSPACE`). `session-start.sh` prints the workspace, the module map path and a live scan (`scripts/scan-modules.sh`: branch, artifactId, which scanned artifacts each repo mentions in its `pom.xml`).
- `reference/modules.md`: module map template (main project, how repositories connect, list of repositories). A developer can override it with `<workspace>/modules.md` or `$JAVA_TEAM_MODULES_FILE`.
- `project-init` step 6a: writes `permissions.additionalDirectories` with the sibling repositories from the map that exist locally (never the whole workspace folder).

### Changed
- `format.sh`, `verify.sh`: module and `mvnw` are resolved from the repository of the changed file, and `verify.sh` runs tests in every workspace repository with changes made in the session (before: only the repo Claude started in).
- `snapshot.sh` also lists other repositories with uncommitted changes.
- `guard-bash.sh` applies its git rules to the repository a command targets (hook `cwd`, `cd <dir>` segments, `git -C <dir>`), not only to the project repo; `git -C <dir> commit/push/merge` is now matched too (before, `-C` hid the subcommand from the rules).
- `task-research` and `code-explorer` search the sibling repositories without asking for their locations.

## [0.3.5] - 2026-09-30

### Fixed
- Commits carried `Co-Authored-By: Claude ...` because the harness injects an attribution instruction that bypassed the `commit` skill rule. `guard-bash.sh` now blocks `git commit` whose message (inline or from `-F`/`--file`/`-t`) has Claude attribution (`Co-Authored-By: Claude`, `Claude-Session:`, "Generated with ... Claude", `noreply@anthropic.com`). New PostToolUse hook `strip-attribution.sh` removes such lines from an unpushed HEAD commit and reports if the commit is already on a remote.
- `templates/settings.json` sets `attribution.commit` and `attribution.pr` to empty, so projects created by `project-init` do not get the harness attribution. `templates/CLAUDE.md` and `reference/team-workflow.md` state the rule.

## [0.3.4] - 2026-09-30

### Fixed
- `task-interview` dumped its questions as plain text and asked for permission to start. It now asks through `AskUserQuestion` (1-4 questions per call, recommended default first) and starts immediately. `task-research` hands over to it without stopping.

## [0.3.3] - 2026-09-30

### Fixed
- `mark-onboarded.sh` wrote the flag to a temp dir when `CLAUDE_PLUGIN_DATA` was not set in the Bash tool, so the onboarding hint never stopped. It now finds the plugin data dir itself.

## [0.3.2] - 2026-09-30

### Added
- `mark-onboarded.sh --reset` and a demo section in `docs/install.md`.

## [0.3.1] - 2026-09-30

### Fixed
- Marketplace URL is SSH (`git@github.com:...`).
- `install.sh` stops with an explanation when the marketplace or plugin step fails, and falls back to the local clone.

## [0.3.0] - 2026-09-29

### Added
- `install.sh`: one-command setup (tool check, marketplace, plugin, environment hints).
- Skill `team-onboarding` and command `/java-team:onboarding`: guided tour for new developers.
- Command `/java-team:help`: cheat sheet.
- `SessionStart` hint pointing to onboarding (first 3 sessions until the tour is finished); `scripts/check-env.sh` and `scripts/mark-onboarded.sh`.

### Changed
- `docs/install.md` and `README.md` start with the quick start.

## [0.2.0] - 2026-09-29

### Added
- Network hosts in the sandbox allowlist are placeholders that `permissions-setup` fills in.
- Code style section of the `CLAUDE.md` template is filled by `project-init` (`{{STYLE_SECTION}}`).
- `reference/team-workflow.md` (branches, commits, PRs, DoD, database changes) used by `project-init`, `task-spec` and `java-reviewer`; `templates/pr-description.md`.
- `guard-bash.sh` now blocks commits on and pushes to protected branches (`main`, `master` and the ones listed in `JAVA_TEAM_PROTECTED_BRANCHES`).
- Review checklist items: Java level, code style, obsolete tests, database migrations, cross-repo order, commit naming.
- `spec.md` has a Delivery section (Java line, branch, database changes, merge order).

### Changed
- Settings template: `mvn -o` allowed; `changelog/` edits go through `ask`.

## [0.1.0] - 2026-09-29

### Added
- Skeleton of the `team-plugins` marketplace and the `java-team` plugin.
- Skills: `project-init`, `permissions-setup`, `task-research`, `task-interview`, `task-spec`, `session-summary` (ported from the owner's command together with `scripts/save_session.sh`).
- Subagents: `java-reviewer`, `code-explorer`, `test-writer`.
- Commands: `/java-team:review`, `/java-team:update-claude-md`.
- Hooks: `session-start`, `prompt-submit`, `guard-bash`, `guard-files`, `format`, `verify`, `snapshot`.
- MCP: Jira (Atlassian remote server) and DB (MySQL, read-only).
- Templates: `CLAUDE.md`, `spec.md`, `review-checklist.md`, `settings.json`.
- Test project `test-fixtures/sample-maven-project`.

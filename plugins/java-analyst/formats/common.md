# Rules for every output

The same file in all four plugins (D-50). They apply to every report file, every Jira comment or text to paste that the user asks for, and the answers in chat. The format files (`<format>.md` next to this one) add the reader, the template and their own checks. `report-checker` checks a report against this file and the format file.

## Result first

1. **The first line is the result**: the answer, the verdict, what changed, what to do. A reader who stops after it knows the outcome.
2. **No intro.** No restating the task, the question or the problem ("The ticket says...", "The issue was that...", "This document describes..."). No background section. Nobody reads that part.
3. **No outro.** No closing summary or recap, no "hope this helps", no "let me know".
4. **No navigation or metadata**: no sources, related links, reading order, table of contents, date, author or status lines, unless the format's template has that field.

## Content

5. **Every section earns its place.** Drop a section that has nothing to say. Never write "none", "n/a" or "-" just to fill it in. Never leave `{{...}}` or instructions from a template in the text.
6. **No repetition.** Each fact appears once, across sections and across the files of one report. Point to the other file instead of copying from it.
7. **Evidence sits next to its claim.** A query, a command, an endpoint call or a log line goes right under the statement it proves, followed by one line on what the result shows. There is no separate list of evidence or sources.
8. **Facts are real.** Every file, class, method, table, endpoint, ticket and number comes from this session: code read, queries run, logs read, pages opened. Every number has the query or command that produced it. An assumption is marked as one, together with how to confirm it.
9. **Diagrams only where they help.** Add a mermaid diagram when a flow, a sequence or states cannot be followed in text. This applies to any format, even with `visual` off. No decorative diagrams.
10. **Mask** personal data and secrets: emails, phones, names, tokens, card data.

## Form

11. **English**, headings and text. The one exception is qa-docs, which writes in its configured document language (`QA_DOCS_LANGUAGE`). Identifiers stay verbatim.
12. **Short.** Bullets and tables before paragraphs. One idea per bullet. Stay within the format's length limit.
13. **The reader's words.** Product words (screens, statuses, partners, fields) for QA, BA and PM. Code words for developers. The format file names the reader.

## Chat answers and texts to paste

The same rules, on a smaller scale. Lead with the answer, give only what was asked, and skip the restated question and the recap. A Jira comment the user asks for is the result plus the next step, ready to paste. It never opens with a description of the problem.

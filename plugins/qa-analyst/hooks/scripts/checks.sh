#!/usr/bin/env bash
# Shared report checks (D-50), sourced by the Stop hooks. The same file in all four plugins.
# Each function prints one problem per line and nothing when the files are fine.

# Sections that formats/common.md forbids: intro, outro, navigation. A format that needs one of these words
# as a heading names it in its own template; none does today.
ck_banned_headings() {
  local f h
  for f in "$@"; do
    [ -f "$f" ] || continue
    while IFS= read -r h; do
      [ -n "$h" ] && printf '%s: section "%s" - formats/common.md has no intro, outro or navigation sections; cut it or fold the content into the result\n' "${f##*/}" "$h"
    done < <(grep -iE '^#{1,4} *(background|introduction|overview|context|sources|references|related( links| pages)?|reading order|table of contents|summary of (the )?problem|problem( statement)?|conclusion|wrap[- ]?up|recap)[[:space:]]*$' "$f" | sed -E 's/^#+ *//')
  done
}

# Template instructions or placeholders left in the text.
ck_leftovers() {
  local f
  for f in "$@"; do
    [ -f "$f" ] || continue
    grep -q '{{' "$f" && printf '%s still has {{placeholders}}\n' "${f##*/}"
    grep -qiE '^(this document|in this document|code in this document|ready to paste\. keep)' "$f" && printf '%s opens a paragraph with a note about the document itself; start with the result\n' "${f##*/}"
  done
  return 0
}

# report-checker must have checked the report after its last edit: <dir>/.check.md exists, has a RESULT line,
# and is newer than every report file.
ck_checked() {
  local dir="$1" f; shift
  if [ ! -f "$dir/.check.md" ]; then
    printf '%s/.check.md is missing: run the report-checker subagent on the report and save its output there\n' "${dir##*/}"
    return 0
  fi
  grep -qE '^RESULT: *(pass|fail)' "$dir/.check.md" || printf '%s/.check.md has no "RESULT: pass|fail" line: save the report-checker output verbatim\n' "${dir##*/}"
  for f in "$@"; do
    [ -f "$f" ] && [ "$f" -nt "$dir/.check.md" ] && printf '%s changed after the last check: run report-checker again\n' "${f#"${dir%/*}"/}"
  done
  return 0
}


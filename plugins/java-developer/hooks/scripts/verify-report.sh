#!/usr/bin/env bash
# Stop: a report written in this session (.claude/reports/<KEY>/.formats, written by task-report when it starts)
# must have every file of its formats, filled. Only the formats of that report are checked (D-48).
# Blocks once; with stop_hook_active it only warns, so there is no loop.
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"
# shellcheck source=glossary.sh
. "$(dirname "$0")/glossary.sh"
# shellcheck source=checks.sh
. "$(dirname "$0")/checks.sh"
jt_require_jq

input="$(cat)"
sid="$(jq -r '.session_id // "unknown"' <<<"$input")"
active="$(jq -r '.stop_hook_active // false' <<<"$input")"
marker="$(jt_data_dir)/start.$sid"
out="$(jt_reports_dir)"
[ -d "$out" ] && [ -f "$marker" ] || exit 0

problems=""
add() { problems="$problems
- $1"; }
for f in "$out"/*/.formats; do
  [ -f "$f" ] && [ "$f" -nt "$marker" ] || continue
  dir="$(dirname "$f")"; d="${dir##*/}"
  files=()
  for fmt in $(jt_format_order "$(cat "$f")"); do
    file="$(jt_format_file "$fmt")"
    [ -n "$file" ] || continue
    if [ ! -f "$dir/$file" ]; then add "$d/$file is missing: the $fmt format is in this report"; continue; fi
    files+=("$dir/$file")
    first="$(grep -m1 -vE '^[[:space:]]*$' "$dir/$file")"
    case "$fmt" in
      pr) printf '%s' "$first" | grep -qE '^[A-Z][A-Z0-9]+-[0-9]+ ' || add "$d/pr.md must start with the PR title '<TICKET> <summary>' (no heading mark)"
          grep -q '^## How it was tested' "$dir/$file" || add "$d/pr.md has no '## How it was tested' section" ;;
      qa) kind="$(tr -d "[:space:]" 2>/dev/null < "$dir/.qa-kind")"
          case "$kind" in
            change) grep -qE '^\| *[0-9]+ *\|' "$dir/$file" || add "$d/qa.md (change) has no steps table" ;;
            investigation)
              grep -qE '^[[:space:]]*```' "$dir/$file" || add "$d/qa.md (investigation) shows no query, call or command QA can run"
              grep -qi '^What QA should do:' "$dir/$file" || add "$d/qa.md (investigation) has no 'What QA should do:' line" ;;
            *) add "$d/.qa-kind must say change or investigation (formats/qa.md)" ;;
          esac
          printf '%s' "$first" | grep -q '^\*\*' || add "$d/qa.md must open with the bold answer line, not with an intro" ;;
      review) printf '%s' "$first" | grep -q '^## Verdict' || add "$d/review.md must open with '## Verdict'" ;;
    esac
  done
  while IFS= read -r t; do [ -n "$t" ] && add "$d/$t"; done < <(ck_leftovers ${files[@]+"${files[@]}"}; ck_banned_headings ${files[@]+"${files[@]}"})
  [ ${#files[@]} -gt 0 ] && while IFS= read -r t; do [ -n "$t" ] && add "$t"; done < <(ck_checked "$dir" "${files[@]}")
  # Team terms (D-49): no translation from the glossary's "avoid" column in the files of this report.
  while IFS= read -r t; do
    [ -n "$t" ] && add "${t#"$out"/} (glossary)"
  done < <(gl_check ${files[@]+"${files[@]}"} -- "${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "$0")/../.." && pwd)}" "$(jt_workspace_dir)" "$(jt_project_dir)/.claude/glossary.md")
done

[ -n "$problems" ] || exit 0
msg="The report is not finished (only the formats of this report are checked):$problems
Do not fill gaps just to pass this check; if something cannot be done now, tell the developer what is missing and why, then stop. A failed report-checker result is not blocked: list its open items to the developer."
if [ "$active" = true ]; then echo "java-developer: $msg" >&2; exit 0; fi
jq -n --arg r "$msg" '{decision: "block", reason: $r}'
exit 0

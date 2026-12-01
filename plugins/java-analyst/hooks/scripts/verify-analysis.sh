#!/usr/bin/env bash
# Stop: checks the report written in this session, and only the formats that report was asked for.
# A conversation (answers in chat, notes.md, 01-research.md, 02-interview.md) is never checked.
# Which formats a report has: .claude/analysis/<task>/.formats, written by analysis-report when it starts
# (the selected formats or the flags of the run). Without it (a single format through /java-analyst:present),
# the formats whose files were written in this session.
# Blocks once; with stop_hook_active it only warns, so there is no loop.
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"
# shellcheck source=glossary.sh
. "$(dirname "$0")/glossary.sh"
# shellcheck source=checks.sh
. "$(dirname "$0")/checks.sh"
ja_require_jq
ja_off && exit 0

input="$(cat)"
sid="$(jq -r '.session_id // "unknown"' <<<"$input")"
active="$(jq -r '.stop_hook_active // false' <<<"$input")"
out="$(ja_out_root)"
marker="$(ja_data_dir)/start.$sid"
[ -d "$out" ] && [ -f "$marker" ] || exit 0

problems=""
add() { problems="$problems
- $1"; }

for dir in "$out"/*/; do
  dir="${dir%/}"; d="${dir##*/}"
  [ -d "$dir" ] || continue
  if [ -f "$dir/.formats" ] && [ "$dir/.formats" -nt "$marker" ]; then
    fmts="$(ja_format_order "$(cat "$dir/.formats")")"
  else
    fmts="$(find "$dir" -maxdepth 1 -type f -newer "$marker" 2>/dev/null | while IFS= read -r f; do ja_file_format "${f##*/}"; done)"
    fmts="$(ja_format_order "$(printf '%s ' $fmts)")"
  fi
  [ -n "$fmts" ] || continue

  files=()
  for fmt in $fmts; do
    for file in $(ja_format_files "$fmt"); do
      if [ ! -f "$dir/$file" ]; then
        add "$d/$file is missing: the $fmt format is in this report; $(case "$fmt" in summary) printf 'write it (analysis-report, formats/summary.md)' ;; dev) printf 'run the present-dev-guide skill' ;; *) printf 'run the present-%s skill' "$fmt" ;; esac)"
        continue
      fi
      case "$file" in *.html) ;; *) files+=("$dir/$file") ;; esac
    done
    case "$fmt" in
      summary)
        a="$dir/analysis.md"
        [ -f "$a" ] || continue
        grep -m1 -vE '^[[:space:]]*$' "$a" | grep -qE '^# +[^#]' || add "$d/analysis.md must open with '# <KEY>: <recommended solution>'"
        grep -m1 -A3 -E '^# ' "$a" | tail -n +2 | grep -qE '^#' && add "$d/analysis.md must give effort and risk right under the title, before any section"
        grep -qE '\bR[0-9]+\b' "$a" || add "$d/analysis.md does not refer to any requirement R*"
        grep -qE '^[[:space:]]*- \[ \]' "$a" || add "$d/analysis.md has no plan steps with '- [ ]' criteria" ;;
      dev)
        g="$dir/dev-guide.md"
        [ -f "$g" ] || continue
        grep -qE '^[[:space:]]*(classDiagram|sequenceDiagram)' "$g" || add "$d/dev-guide.md has no classDiagram or sequenceDiagram of the design"
        grep -qE '^[[:space:]]*```(java|kotlin|groovy|xml|sql|yaml)' "$g" || add "$d/dev-guide.md has no reference code or templates"
        grep -qE '\bR[0-9]+\b' "$g" || add "$d/dev-guide.md does not refer to any requirement R*" ;;
    esac
  done
  while IFS= read -r t; do [ -n "$t" ] && add "$d/$t"; done < <(ck_leftovers ${files[@]+"${files[@]}"}; ck_banned_headings ${files[@]+"${files[@]}"})
  [ ${#files[@]} -gt 0 ] && while IFS= read -r t; do [ -n "$t" ] && add "$t"; done < <(ck_checked "$dir" "${files[@]}")
  # Team terms (D-49): no translation from the glossary's "avoid" column in the files of this report.
  while IFS= read -r t; do
    [ -n "$t" ] && add "${t#"$out"/} (glossary)"
  done < <(gl_check ${files[@]+"${files[@]}"} -- "${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "$0")/../.." && pwd)}" "$(ja_workspace_dir)" "$(ja_project_dir)/.claude/glossary.md")
done

[ -n "$problems" ] || exit 0
msg="The report is not finished (only the formats of this report are checked):$problems
Do not fill gaps just to pass this check. If something needs more research, do it; if it cannot be done now, tell the developer what is missing and why, then stop. A failed report-checker result is not blocked: list its open items to the developer."
if [ "$active" = true ]; then
  echo "java-analyst: $msg" >&2
  exit 0
fi
jq -n --arg r "$msg" '{decision: "block", reason: $r}'
exit 0

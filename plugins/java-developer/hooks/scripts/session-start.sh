#!/usr/bin/env bash
# SessionStart: stdout goes into the agent's context.
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"
jt_require_jq

sid="$(jq -r '.session_id // "unknown"' <<<"$(cat)")"
root="$(jt_project_dir)"
data="$(jt_data_dir)"
cd "$root" 2>/dev/null || exit 0

: > "$data/start.$sid"   # session start marker for verify.sh

# First-run hint (shown in the first 3 sessions until onboarding is done).
if [ ! -f "$data/onboarded" ]; then
  n="$(cat "$data/hint.count" 2>/dev/null || echo 0)"
  if [ "$n" -lt 3 ] 2>/dev/null; then
    echo "$((n + 1))" > "$data/hint.count"
    echo "java-developer: this developer has not done onboarding yet. Mention once, in one line, at the start of your first reply: type /java-developer:onboarding for a 5-minute tour, or /java-developer:help for a cheat sheet."
  fi
fi

if jt_plugin_enabled java-analyst; then
  echo "java-developer: CONFLICT: java-analyst is also enabled here. The two plugins must not run together: the read-only guards of java-analyst block the implementation flow (specs, code, tests, commits) and a bare ticket key could start either one. Tell the developer in your first reply, once, to disable one of them (/plugin, or enabledPlugins in .claude/settings.json)."
fi

fmts="$(jt_formats | tr '\n' ' ')"; fmts="${fmts% }"
echo "java-developer: REPORT on request only (D-48): when the developer presses the REPORT button in the formats row, runs /java-developer:report, or asks for the PR description, a message to QA or the report in words, run the task-report skill. It writes only the selected formats (now: ${fmts:-none}; names: pr, qa, review, summary) to .claude/reports/<KEY>/, in English, and has report-checker check them. Never write a report unasked."
echo "java-developer: OUTPUT RULES (D-50): ${CLAUDE_PLUGIN_ROOT}/formats/common.md. Answers in chat, Jira comments and texts to paste lead with the result: no intro, no restating the task or the problem, no closing summary, no sources section. Read the file before writing any text the developer will paste."
root_git="$(jt_project_dir)/.git"
if [ -d "$root_git" ]; then
  mkdir -p "$root_git/info" 2>/dev/null
  grep -qxF '.claude/reports/' "$root_git/info/exclude" 2>/dev/null || printf '.claude/reports/\n' >> "$root_git/info/exclude" 2>/dev/null
fi

command -v git >/dev/null 2>&1 || exit 0
branch="$(jt_branch)"
key="$(jt_jira_key "$branch")"
echo "java-developer: branch ${branch:-detached}"
[ -n "$key" ] && echo "java-developer: Jira key from the branch name: $key"
if [ -n "$key" ] && [ -f ".claude/specs/$key.md" ]; then
  echo "java-developer: task spec: .claude/specs/$key.md - read it and continue from it."
  spec=".claude/specs/$key.md"
  jt_spec_ticks "$spec" > "$data/specticks.$sid"
  prog="$(jt_spec_progress "$spec")"
  nums="${prog%%|*}"; nxt="${prog#*|}"
  set -- $nums
  if [ "${2:-0}" -gt 0 ] 2>/dev/null; then
    if [ -n "$nxt" ]; then
      echo "java-developer: spec progress: $1 of $2 steps done. Next: $nxt ($3 criteria open). Continue from it; tick criteria in the spec as you verify them."
    else
      echo "java-developer: spec progress: all $2 steps done. Next: self-check against the criteria, then /java-developer:review, then the report if the developer wants it (REPORT button or /java-developer:report)."
    fi
  fi
elif [ -n "$key" ]; then
  echo "java-developer: no spec for $key yet - start with task-research."
fi

# Workspace map: sibling repositories, curated notes, live scan of poms.
ws="$(jt_workspace_dir)"
# Team terms (D-49): the rule and the glossary.
. "$(dirname "$0")/glossary.sh"
gl_context java-developer "$root/.claude/glossary.md" "${CLAUDE_PLUGIN_ROOT}" "$ws" "$root/.claude/glossary.md"
echo "java-developer: workspace $ws (all repositories are siblings of this project)."
main="${JAVA_TEAM_MAIN_PROJECT:-}"
if [ -n "$main" ] && [ "$(basename "$root")" != "$main" ] && [ -d "$ws/$main" ]; then
  echo "java-developer: $main (../$main) is the main project: the core business logic lives there. Before changing a public method, event or contract in this repository, check how $main uses it."
fi
curated="${JAVA_TEAM_MODULES_FILE:-$ws/modules.md}"
[ -f "$curated" ] || curated="${CLAUDE_PLUGIN_ROOT}/reference/modules.md"
[ -f "$curated" ] && echo "java-developer: module map with notes: $curated - read it before researching a task that may span repositories."
if [ -x "${CLAUDE_PLUGIN_ROOT}/scripts/scan-modules.sh" ]; then
  scan="$("${CLAUDE_PLUGIN_ROOT}/scripts/scan-modules.sh" 2>/dev/null | head -n 40)"
  if [ -n "$scan" ]; then
    echo "java-developer: Maven repositories next to this project (branch, artifact, which others they mention in pom.xml):"
    printf '%s\n' "$scan" | sed 's/^/  /'
  fi
fi

id="$(printf '%s' "$root" | cksum | cut -d' ' -f1)"
if [ -f "$data/snapshot.$id.txt" ]; then
  echo "java-developer: latest state snapshot:"
  sed 's/^/  /' "$data/snapshot.$id.txt"
fi
exit 0

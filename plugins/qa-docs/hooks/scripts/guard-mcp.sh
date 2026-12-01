#!/usr/bin/env bash
# PreToolUse mcp__*: read-style tools only, with one exception: the plugin's own Atlassian server may
# create a page in the configured Confluence space under the configured parent, update pages that
# qa-docs exported before, and add a footer comment (the link to the updated version) on the old page
# a mirror document was made from. Nothing else is created, edited, commented or transitioned.
# Publishing itself is approved by the user: the settings template keeps these tools off the
# allow list, so Claude Code asks every time.
#
# The Atlassian server (v2) names its page writes createConfluenceContent / updateConfluenceContent
# (earlier: createConfluencePage / updateConfluencePage) and runs operations that are not tools of
# their own through executeRead / executeWrite / executeDestructive { name, cloudId, inputs }.
# Both forms get the same checks. Input fields are looked up under every spelling the server has
# used; a write whose space, parent or page id cannot be found is refused.
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"
qd_require_jq

input="$(cat)"
name="$(jq -r '.tool_name // empty' <<<"$input")"
op="${name##*__}"
own=0
case "$name" in mcp__plugin_qa-docs_*) own=1 ;; esac

# $op is the operation, $args the path to its inputs, $tier the execute-family tool if one was used.
tier=""; args=".tool_input"
case "$op" in
  executeRead|executeWrite|executeDestructive)
    tier="$op"; op="$(jq -r '.tool_input.name // empty' <<<"$input")"; args=".tool_input.inputs" ;;
esac

# First non-empty input among the given field names.
arg() {
  jq -r --args "[\$ARGS.positional[] as \$k | ($args // {})[\$k] // empty | tostring | select(. != \"\")] | first // empty" "$@" <<<"$input"
}

block() { echo "qa-docs: $1" >&2; exit 2; }

# Page ids qa-docs exported, from qa-docs/domains/*/meta.json (confluence.pageId and confluence.pages).
exported_ids() {
  local f
  for f in "$(qd_domains)"/*/meta.json; do
    [ -f "$f" ] && jq -r '.confluence.pageId // empty, (.confluence.pages // {} | .[]? | .pageId? // empty)' "$f" 2>/dev/null
  done | grep -v '^$'
}

# Old pages that mirror documents were made from (source.pageId of layout "mirror").
source_ids() {
  local f
  for f in "$(qd_domains)"/*/meta.json; do
    [ -f "$f" ] && jq -r 'select(.layout == "mirror") | .source.pageId // empty' "$f" 2>/dev/null
  done | grep -v '^$'
}

is_exported() { [ -n "$1" ] && exported_ids | grep -qxF "$1"; }

space="$(qd_conf QA_DOCS_CONFLUENCE_SPACE)"
space_id="$(qd_conf QA_DOCS_CONFLUENCE_SPACE_ID)"
parent="$(qd_conf QA_DOCS_CONFLUENCE_PARENT)"

in_space() { [ "$1" = "$space" ] || { [ -n "$space_id" ] && [ "$1" = "$space_id" ]; }; }

# Content type: only pages. Empty means the server default (a page).
page_only() {
  local t
  t="$(arg type contentType content_type)"
  case "$t" in ""|page) ;; *) block "only pages are created or updated, not '$t'." ;; esac
}

check_create() {
  [ -n "$space" ] && [ -n "$parent" ] || block "export is not configured: the admin must set QA_DOCS_CONFLUENCE_SPACE and QA_DOCS_CONFLUENCE_PARENT in .qa-docs/config.env."
  page_only
  local s p
  s="$(arg spaceId space_id spaceKey spaceIdOrKey space)"
  in_space "$s" || block "pages are created only in space '$space' (got '${s:-none}')."
  p="$(arg parentId parent_id parentContentId)"
  [ "$p" = "$parent" ] || is_exported "$p" || \
    block "pages are created only under the qa-docs parent page $parent or under a page qa-docs exported before (got '${p:-none}')."
  exit 0
}

check_update() {
  page_only
  local p mv_parent mv_space
  p="$(arg contentId content_id pageId page_id id)"
  is_exported "$p" || \
    block "page '${p:-none}' was not exported by qa-docs (no domains/*/meta.json has it as confluence.pageId). Only pages qa-docs created are updated; others are read-only."
  mv_parent="$(arg parentId parent_id parentContentId)"
  mv_space="$(arg spaceId space_id spaceKey spaceIdOrKey space)"
  { [ -z "$mv_parent" ] || [ "$mv_parent" = "$parent" ] || is_exported "$mv_parent"; } || block "moving a page out of the qa-docs tree is not allowed."
  { [ -z "$mv_space" ] || in_space "$mv_space"; } || block "moving a page to another space is not allowed."
  exit 0
}

check_footer_comment() {
  local p
  p="$(arg pageId page_id contentId content_id)"
  [ -n "$p" ] && source_ids | grep -qxF "$p" || \
    block "comments are added only on an old page a mirror document was made from (source.pageId in domains/*/meta.json with layout mirror); got '${p:-none}'."
  [ -z "$(arg parentCommentId parent_comment_id)" ] || block "only a top-level link comment is added, not a reply."
  exit 0
}

# Writes: only through the plugin's own server, as a named tool or through executeWrite.
if [ "$own" = 1 ] && { [ -z "$tier" ] || [ "$tier" = executeWrite ]; }; then
  case "$op" in
    createConfluencePage|createConfluenceContent) check_create ;;
    updateConfluencePage|updateConfluenceContent) check_update ;;
    createConfluenceFooterComment) check_footer_comment ;;
  esac
fi

# Reads: read-style operations, named or through executeRead; discover only lists operations.
case "$tier" in
  ""|executeRead)
    case "$op" in
      get*|search*|list*|read*|fetch|find*|lookup*|discover|atlassianUserInfo|authenticate|complete_authentication) exit 0 ;;
    esac ;;
esac
block "MCP tool '${tier:+$tier }$op' is blocked. Jira and Confluence are read-only for qa-docs; the only writes are Confluence pages, and a link comment on the page a mirror was made from, through /qa-docs:export."

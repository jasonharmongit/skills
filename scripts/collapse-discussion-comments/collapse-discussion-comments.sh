#!/usr/bin/env bash
# Collapse PR issue discussion comments (not inline review comments). First non-empty,
# non-HTML-comment line stays visible; the rest goes in one <details> block. Skips
# comments that already contain CDC_MARKER. Install as `cdc`: see README.md.

set -euo pipefail

export GH_PAGER=cat

CDC_MARKER='<!-- cdc:v1 -->'
LEGACY_CBC_MARKER='<!-- cbc:v1 -->'

usage() {
  echo "Usage: $0 [NUMBER]" >&2
  exit 1
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -h | --help)
      usage
      ;;
    *)
      break
      ;;
  esac
done

_pr=""
if [[ $# -gt 1 ]]; then
  usage
fi
if [[ $# -eq 1 ]]; then
  if [[ "$1" =~ ^[0-9]+$ ]]; then
    _pr=$1
  else
    usage
  fi
fi

_repo=$(gh repo view --json nameWithOwner -q .nameWithOwner)

if [[ -z "$_pr" ]]; then
  _pr=$(gh pr view --json number -q .number 2>/dev/null) || {
    echo "No PR linked to the current branch (gh pr view failed). Pass NUMBER." >&2
    exit 1
  }
fi

# Drop our marker so it is not kept as a visible line or folded into <details>.
strip_cdc_marker() {
  local _text=$1
  _text=${_text//${CDC_MARKER}/}
  _text=${_text//${LEGACY_CBC_MARKER}/}
  printf '%s' "$_text"
}

# Remove leading blank lines and HTML comments (e.g. greptile_summary, linear-linkback).
peel_leading_noise() {
  local _text=$1
  local _first

  while true; do
  if [[ -z "$_text" ]]; then
    printf '%s' "$_text"
    return 0
  fi
  _first=$(printf '%s\n' "$_text" | head -n 1)
  if [[ -z "${_first//[[:space:]]/}" ]]; then
    _text=$(printf '%s\n' "$_text" | tail -n +2)
    continue
  fi
  if [[ "$_first" =~ ^\<!--.*--\>$ ]]; then
    _text=$(printf '%s\n' "$_text" | tail -n +2)
    continue
  fi
  break
  done
  printf '%s' "$_text"
}

# Bots often wrap the whole comment in <details>; peel one outer shell for first-line pick.
unwrap_outer_details() {
  local _text=$1
  local _first

  _first=$(printf '%s\n' "$_text" | head -n 1)
  if [[ "$_first" != "<details>" ]]; then
    printf '%s' "$_text"
    return 0
  fi

  _text=$(printf '%s\n' "$_text" | tail -n +2)
  _text=$(printf '%s' "$_text" | sed -e '${/^[[:space:]]*<\/details>[[:space:]]*$/d;}')
  printf '%s' "$_text"
}

prepare_body_for_collapse() {
  local _text=$1

  _text=$(strip_cdc_marker "$_text")
  _text=$(peel_leading_noise "$_text")
  _text=$(unwrap_outer_details "$_text")
  _text=$(peel_leading_noise "$_text")
  printf '%s' "$_text"
}

collapse_issue_comment() {
  local _comment_id=$1
  local _body=$2
  local _work _first_line _rest _new_body

  if [[ "$_body" == *"$CDC_MARKER"* ]] || [[ "$_body" == *"$LEGACY_CBC_MARKER"* ]]; then
    return 0
  fi

  _work=$(prepare_body_for_collapse "$_body")

  _first_line=$(printf '%s\n' "$_work" | head -n 1)
  _rest=$(printf '%s\n' "$_work" | tail -n +2)
  _rest=$(printf '%s' "$_rest" | sed -e 's|<details>||g' -e 's|</details>||g')

  _new_body="${_first_line}

<details>

${_rest}

</details>
${CDC_MARKER}
"

  jq -n --arg body "$_new_body" '{body: $body}' \
    | gh api --method PATCH "repos/${_repo}/issues/comments/${_comment_id}" --input - \
      >/dev/null
}

while IFS= read -r _comment; do
  _comment_id=$(jq -r .id <<<"$_comment")
  _body=$(jq -r .body <<<"$_comment")
  collapse_issue_comment "$_comment_id" "$_body"
done < <(
  gh api "repos/${_repo}/issues/${_pr}/comments" --paginate --slurp |
    jq -c 'flatten[]'
)

echo completed successfully
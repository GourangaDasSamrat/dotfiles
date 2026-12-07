#!/usr/bin/env bash
# Lists pull requests in the current repo for an author.
# Usage: prs.sh [username] [extra gh pr list flags...]
#   (no username | me | @me) -> your own PRs
#   <username>               -> that user's PRs
set -euo pipefail

TEMPLATE='{{tablerow "NUMBER" "TITLE" "STATE" "CREATED" "UPDATED"}}{{range .}}{{$c := "red"}}{{if eq .state "OPEN"}}{{$c = "green"}}{{else if eq .state "MERGED"}}{{$c = "magenta"}}{{end}}{{tablerow (printf "#%v" .number) .title (.state | autocolor $c) (timeago .createdAt) (timeago .updatedAt)}}{{end}}'

resolve_author() {
  case "${1:-}" in
    "" | me | @me) echo "@me" ;;
    *) echo "${1#@}" ;;
  esac
}

author="$(resolve_author "${1:-}")"
[[ $# -gt 0 ]] && shift

gh pr list --author "$author" --state all --limit 500 \
  --json number,title,state,createdAt,updatedAt \
  --template "$TEMPLATE" "$@"

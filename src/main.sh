#!/usr/bin/env bash

source "$PR_SIZE_LABELER_HOME/src/ensure.sh"
source "$PR_SIZE_LABELER_HOME/src/github.sh"
source "$PR_SIZE_LABELER_HOME/src/github_actions.sh"
source "$PR_SIZE_LABELER_HOME/src/labeler.sh"
source "$PR_SIZE_LABELER_HOME/src/misc.sh"

main::usage() {
  grep "^##?" "$PR_SIZE_LABELER_HOME/src/main.sh" | cut -c 5-
}

# Assigns each --name=value flag to a variable called name. Only the flags
# listed in the usage are accepted, so a flag can never overwrite other variables.
main::parse_args() {
  local -r options="github_token xs_label xs_max_size s_label s_max_size m_label m_max_size l_label l_max_size xl_label fail_if_xl message_if_xl github_api_url files_to_ignore ignore_line_deletions ignore_file_deletions"
  local arg name option

  for option in $options; do
    printf -v "$option" '%s' ""
  done

  for arg in "$@"; do
    name="${arg%%=*}"
    name="${name#--}"
    if [[ "$arg" != --*=* ]] || [[ " $options " != *" $name "* ]]; then
      echoerr "Unknown flag: '$arg'"
      main::usage >&2
      return 1
    fi
    printf -v "$name" '%s' "${arg#*=}"
  done
}

##? Adds a size label to a GitHub Pull Request
##?
##? Usage:
##?   main.sh --github_token=<token> --xs_label=<label> --xs_max_size=<size> --s_label=<label> --s_max_size=<size> --m_label=<label> --m_max_size=<size> --l_label=<label> --l_max_size=<size> --xl_label=<label> --fail_if_xl=<false> --message_if_xl=<message> --github_api_url=<url> --files_to_ignore=<files> --ignore_line_deletions=<false> --ignore_file_deletions=<false>
main() {
  main::parse_args "$@" || exit 1

  ensure::env_variable_exist "GITHUB_REPOSITORY"
  ensure::env_variable_exist "GITHUB_EVENT_PATH"

  export GITHUB_TOKEN="$github_token"
  export GITHUB_API_URL="$github_api_url"

  labeler::label \
    "$xs_label" \
    "$xs_max_size" \
    "$s_label" \
    "$s_max_size" \
    "$m_label" \
    "$m_max_size" \
    "$l_label" \
    "$l_max_size" \
    "$xl_label" \
    "$fail_if_xl" \
    "$message_if_xl" \
    "$files_to_ignore" \
    "$ignore_line_deletions" \
    "$ignore_file_deletions"

  exit $?
}

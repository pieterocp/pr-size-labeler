#!/bin/bash

function set_up() {
  export PR_SIZE_LABELER_HOME="$PWD"
  export GITHUB_REPOSITORY="acme/widgets"
  export GITHUB_EVENT_PATH="/dev/null"
  source ./src/main.sh
}

function all_flags() {
  echo --github_token=abc --github_api_url=https://api.example.com \
    --xs_label=size/xs --xs_max_size=10 --s_label=size/s --s_max_size=100 \
    --m_label=size/m --m_max_size=500 --l_label=size/l --l_max_size=1000 \
    --xl_label=size/xl --fail_if_xl=false --ignore_line_deletions=false \
    --ignore_file_deletions=false --files_to_ignore=
}

function test_should_pass_flag_values_to_the_labeler() {
  labeler::label() { printf '%s|' "$@"; }

  # shellcheck disable=SC2046
  local output
  output=$(main $(all_flags) "--message_if_xl=it's =a b" 2>&1)

  assert_same "size/xs|10|size/s|100|size/m|500|size/l|1000|size/xl|false|it's =a b||false|false|" "$output"
}

function test_should_export_github_settings() {
  labeler::label() { echo "$GITHUB_TOKEN $GITHUB_API_URL"; }

  # shellcheck disable=SC2046
  assert_same "abc https://api.example.com" "$(main $(all_flags) --message_if_xl=m 2>&1)"
}

function test_should_reject_unknown_flags() {
  labeler::label() { echo "labeled"; }

  # shellcheck disable=SC2046
  local output
  output=$(main $(all_flags) --message_if_xl=m --bogus=1 2>&1)
  local status=$?

  assert_same 1 "$status"
  assert_contains "Usage:" "$output"
  assert_not_contains "labeled" "$output"
}

function test_should_reject_missing_flags() {
  labeler::label() { echo "labeled"; }

  local output
  output=$(main --github_token=abc 2>&1)

  assert_same 1 "$?"
  assert_not_contains "labeled" "$output"
}

function test_should_parse_flags_under_the_entrypoints_strict_mode() {
  local output
  # shellcheck disable=SC2046
  output=$(bash -euo pipefail -c '
    export PR_SIZE_LABELER_HOME="$PWD" GITHUB_REPOSITORY=a/b GITHUB_EVENT_PATH=/dev/null
    source ./src/main.sh
    labeler::label() { echo "labeled $1 ${14}"; }
    main "$@"
  ' _ $(all_flags) --message_if_xl=m 2>&1)

  assert_same "labeled size/xs false" "$output"
}

function test_should_reject_flag_abbreviations() {
  labeler::label() { echo "labeled"; }

  # shellcheck disable=SC2046
  local output
  output=$(main --github_t=abc $(all_flags | sed 's/--github_token=abc//') --message_if_xl=m 2>&1)
  local status=$?

  assert_same 1 "$status"
  assert_contains "Unknown flag: '--github_t'" "$output"
  assert_not_contains "labeled" "$output"
}

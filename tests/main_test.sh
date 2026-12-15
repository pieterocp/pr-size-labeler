#!/bin/bash

function set_up() {
  export PR_SIZE_LABELER_HOME="$PWD"
  source ./src/misc.sh
  source ./src/main.sh
}

function test_should_assign_flags_to_variables() {
  main::parse_args --github_token=abc --xs_label="size/xs" --message_if_xl="it's =a b" --files_to_ignore=

  assert_same "abc" "$github_token"
  assert_same "size/xs" "$xs_label"
  assert_same "it's =a b" "$message_if_xl"
  assert_same "" "$files_to_ignore"
}

function test_should_reject_unknown_flags() {
  assert_general_error "$(main::parse_args --bogus=1 2>/dev/null)"
}

function test_should_not_overwrite_other_variables() {
  PATH_BEFORE="$PATH"
  main::parse_args --PATH=/nowhere 2>/dev/null || true

  assert_same "$PATH_BEFORE" "$PATH"
}

function test_should_reject_arguments_that_are_not_flags() {
  main::parse_args positional 2>/dev/null
  assert_same 1 "$?"
}

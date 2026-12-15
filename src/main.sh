#!/usr/bin/env bash

source "$PR_SIZE_LABELER_HOME/src/ensure.sh"
source "$PR_SIZE_LABELER_HOME/src/github.sh"
source "$PR_SIZE_LABELER_HOME/src/github_actions.sh"
source "$PR_SIZE_LABELER_HOME/src/labeler.sh"
source "$PR_SIZE_LABELER_HOME/src/misc.sh"

# The parser below is generated from DOC by docopt.sh (https://github.com/andsens/docopt.sh).
# After changing DOC, refresh it with: pip install docopt-sh && docopt.sh src/main.sh
DOC="Adds a size label to a GitHub Pull Request

Usage:
  main.sh --github_token=<token> --xs_label=<label> --xs_max_size=<size> --s_label=<label> --s_max_size=<size> --m_label=<label> --m_max_size=<size> --l_label=<label> --l_max_size=<size> --xl_label=<label> --fail_if_xl=<false> --message_if_xl=<message> --github_api_url=<url> --files_to_ignore=<files> --ignore_line_deletions=<false> --ignore_file_deletions=<false>

Options:
  --github_token=<token>
  --xs_label=<label>
  --xs_max_size=<size>
  --s_label=<label>
  --s_max_size=<size>
  --m_label=<label>
  --m_max_size=<size>
  --l_label=<label>
  --l_max_size=<size>
  --xl_label=<label>
  --fail_if_xl=<false>
  --message_if_xl=<message>
  --github_api_url=<url>
  --files_to_ignore=<files>
  --ignore_line_deletions=<false>
  --ignore_file_deletions=<false>
"
# docopt parser below, refresh this parser with `docopt.sh src/main.sh`
# shellcheck disable=2016,2086,2329,1075
docopt() { parse() { if ${DOCOPT_DOC_CHECK:-true}; then local doc_hash;if \
doc_hash=$(printf "%s" "$DOC" | (sha256sum 2>/dev/null || shasum -a 256)); then
if [[ ${doc_hash:0:5} != "$digest" ]]; then stderr "The current usage doc \
(${doc_hash:0:5}) does not match what the parser was generated with (${digest})
Run \`docopt.sh\` to refresh the parser.";_return 70;fi;fi;fi;local root_idx=$1
shift;params=();testdepth=0;local argv=("$@") arg i o;while [[ ${#argv[@]} -gt \
0 ]]; do if [[ ${argv[0]} = "--" ]]; then for arg in "${argv[@]}"; do
params+=("a:$arg");done;break;elif [[ ${argv[0]} = --* ]]; then local \
long=${argv[0]%%=*};if ${DOCOPT_ADD_HELP:-true} && [[ $long = "--help" ]]; then
stdout "$trimmed_doc";_return 0;elif [[ ${DOCOPT_PROGRAM_VERSION:-false} != 'f'\
'alse' && $long = "--version" ]]; then stdout "$DOCOPT_PROGRAM_VERSION"
_return 0;fi;local similar=() match=false;i=0;for o in "${options[@]}"; do if \
[[ $o = *" $long "? ]]; then similar+=("$long");match=$i;break;fi;: $((i++))
done;if [[ $match = false ]]; then i=0;for o in "${options[@]}"; do if [[ $o = \
*" $long"*? ]]; then local long_match=${o#* };similar+=("${long_match% *}")
match=$i;fi;: $((i++));done;fi;if [[ ${#similar[@]} -gt 1 ]]; then error \
"${long} is not a unique prefix: ${similar[*]}?";elif [[ ${#similar[@]} -lt 1 \
]]; then error;else if [[ ${options[$match]} = *0 ]]; then if [[ ${argv[0]} = \
*=* ]]; then local long_match=${o#* };error "${long_match% *} must not have an \
argument";else params+=("$match:true");argv=("${argv[@]:1}");fi;else if [[ \
${argv[0]} = *=* ]]; then params+=("$match:${argv[0]#*=}");argv=("${argv[@]:1}")
else if [[ ${#argv[@]} -le 1 || ${argv[1]} = '--' ]]; then error "${long} \
requires argument";fi;params+=("$match:${argv[1]}");argv=("${argv[@]:2}");fi;fi
fi;elif [[ ${argv[0]} = -* && ${argv[0]} != "-" ]]; then local \
remaining=${argv[0]#-};while [[ -n $remaining ]]; do local \
short="-${remaining:0:1}";if ${DOCOPT_ADD_HELP:-true} && [[ $short = "-h" ]]; \
then stdout "$trimmed_doc";_return 0;fi;local matched=false
remaining="${remaining:1}";i=0;for o in "${options[@]}"; do if [[ $o = "$short \
"* ]]; then if [[ $o = *1 ]]; then if [[ $remaining = '' ]]; then if [[ \
${#argv[@]} -le 1 || ${argv[1]} = '--' ]]; then error "${short} requires \
argument";fi;params+=("$i:${argv[1]}");argv=("${argv[@]:1}");break 2;else
params+=("$i:$remaining");break 2;fi;else params+=("$i:true");matched=true;break
fi;fi;: $((i++));done;$matched || error;done;argv=("${argv[@]:1}");elif \
${DOCOPT_OPTIONS_FIRST:-false}; then for arg in "${argv[@]}"; do
params+=("a:$arg");done;break;else params+=("a:${argv[0]}")
argv=("${argv[@]:1}");fi;done;if ! "node_$root_idx" || [ ${#params[@]} -gt 0 \
]; then error;fi;return 0;};sequence() { local initial_params=("${params[@]}") \
node_idx;: $((testdepth++));for node_idx in "$@"; do if ! "node_$node_idx"; then
params=("${initial_params[@]}");: $((testdepth--));return 1;fi;done;if [[ \
$((--testdepth)) -eq 0 ]]; then params=("${initial_params[@]}");for node_idx \
in "$@"; do "node_$node_idx";done;fi;return 0;};value() { local i param;for i \
in "${!params[@]}"; do local param=${params[$i]};if [[ $param = "$2":* ]]; then
params=("${params[@]:0:$i}" "${params[@]:((i+1))}");[[ $testdepth -gt 0 ]] && \
return 0;if [[ $3 = true ]]; then eval "var_$1+="'("${param#*:}")';else eval \
"var_$1="'${param#*:}';fi;return 0;fi;done;return 1;};stdout() { printf -- \
"cat <<'EOM'\n%s\nEOM\n" "$1";};stderr() { printf -- "cat <<'EOM' \
>&2\n%s\nEOM\n" "$1";};error() { [[ -n $1 ]] && stderr "$1";stderr "$usage"
_return 1;};_return() { printf -- "exit %d\n" "$1";exit "$1";};set -e
trimmed_doc=${DOC:0:814};usage=${DOC:44:372};digest=ee176;options=(' --github_'\
'token 1' ' --xs_label 1' ' --xs_max_size 1' ' --s_label 1' ' --s_max_size 1' \
' --m_label 1' ' --m_max_size 1' ' --l_label 1' ' --l_max_size 1' ' --xl_label'\
' 1' ' --fail_if_xl 1' ' --message_if_xl 1' ' --github_api_url 1' ' --files_to'\
'_ignore 1' ' --ignore_line_deletions 1' ' --ignore_file_deletions 1');node_0(){
value __github_token 0;};node_1(){ value __xs_label 1;};node_2(){ value \
__xs_max_size 2;};node_3(){ value __s_label 3;};node_4(){ value __s_max_size 4;}
node_5(){ value __m_label 5;};node_6(){ value __m_max_size 6;};node_7(){ value \
__l_label 7;};node_8(){ value __l_max_size 8;};node_9(){ value __xl_label 9;}
node_10(){ value __fail_if_xl 10;};node_11(){ value __message_if_xl 11;}
node_12(){ value __github_api_url 12;};node_13(){ value __files_to_ignore 13;}
node_14(){ value __ignore_line_deletions 14;};node_15(){ value \
__ignore_file_deletions 15;};node_16(){ sequence 0 1 2 3 4 5 6 7 8 9 10 11 12 \
13 14 15;};cat <<<' docopt_exit() { [[ -n $1 ]] && printf "%s\n" "$1" >&2
printf "%s\n" "${DOC:44:372}" >&2;exit 1;}';local varnames=(__github_token \
__xs_label __xs_max_size __s_label __s_max_size __m_label __m_max_size \
__l_label __l_max_size __xl_label __fail_if_xl __message_if_xl \
__github_api_url __files_to_ignore __ignore_line_deletions \
__ignore_file_deletions) varname;for varname in "${varnames[@]}"; do unset \
"var_$varname";done;parse 16 "$@";local p=${DOCOPT_PREFIX:-''};for varname in \
"${varnames[@]}"; do unset "$p$varname";done;eval $p'__github_token=${var___gi'\
'thub_token:-};'$p'__xs_label=${var___xs_label:-};'$p'__xs_max_size=${var___xs'\
'_max_size:-};'$p'__s_label=${var___s_label:-};'$p'__s_max_size=${var___s_max_'\
'size:-};'$p'__m_label=${var___m_label:-};'$p'__m_max_size=${var___m_max_size:'\
'-};'$p'__l_label=${var___l_label:-};'$p'__l_max_size=${var___l_max_size:-};'\
$p'__xl_label=${var___xl_label:-};'$p'__fail_if_xl=${var___fail_if_xl:-};'$p'_'\
'_message_if_xl=${var___message_if_xl:-};'$p'__github_api_url=${var___github_a'\
'pi_url:-};'$p'__files_to_ignore=${var___files_to_ignore:-};'$p'__ignore_line_'\
'deletions=${var___ignore_line_deletions:-};'$p'__ignore_file_deletions=${var_'\
'__ignore_file_deletions:-};';local docopt_i=1;[[ $BASH_VERSION =~ ^4.3 ]] && \
docopt_i=2;for ((;docopt_i>0;docopt_i--)); do for varname in "${varnames[@]}"; \
do declare -p "$p$varname";done;done;}
# docopt parser above, complete command for generating this parser is `docopt.sh src/main.sh`

# docopt.sh accepts unambiguous abbreviations of long flags (--github_t for --github_token).
# Only the full flag names listed in DOC are accepted, so that invalid usage is still rejected.
main::reject_flag_abbreviations() {
  local arg name
  for arg in "$@"; do
    name="${arg%%=*}"
    if [[ $name == --* && $name != --help && $DOC != *$'\n'"  $name="* ]]; then
      echo "Unknown flag: '$name'" >&2
      printf '%s\n' "$DOC" | sed -n '/^Usage:/,/^$/p' >&2
      exit 1
    fi
  done
}

main() {
  main::reject_flag_abbreviations "$@"

  # The generated parser reads unset positional parameters, so it can't run under `set -u`.
  local nounset=false
  if [[ $- == *u* ]]; then nounset=true; fi
  set +u
  eval "$(docopt "$@")"
  if $nounset; then set -u; fi

  ensure::env_variable_exist "GITHUB_REPOSITORY"
  ensure::env_variable_exist "GITHUB_EVENT_PATH"

  export GITHUB_TOKEN="$__github_token"
  export GITHUB_API_URL="$__github_api_url"

  labeler::label \
    "$__xs_label" \
    "$__xs_max_size" \
    "$__s_label" \
    "$__s_max_size" \
    "$__m_label" \
    "$__m_max_size" \
    "$__l_label" \
    "$__l_max_size" \
    "$__xl_label" \
    "$__fail_if_xl" \
    "$__message_if_xl" \
    "$__files_to_ignore" \
    "$__ignore_line_deletions" \
    "$__ignore_file_deletions"

  exit $?
}

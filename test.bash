#!/usr/bin/env bash
set -eu
source "$(dirname -- "${BASH_SOURCE[0]}")/init.bash"
CONDA_DEFAULT_ENV=other
CONDA_SHLVL=1
conda() {
    case "$1" in
        activate) [[ $2 != missing ]] || return 7
            CONDA_DEFAULT_ENV=$2
            CONDA_SHLVL=$((CONDA_SHLVL+1)) ;;
        deactivate) CONDA_SHLVL=$((CONDA_SHLVL-1)) ;;
    esac
}
sage() { [[ $CONDA_DEFAULT_ENV == sage ]] && printf '<%s>' "$@"; }
jupyter-server() { :; }
jupyter-notebook() { :; }
jupyter-lab() { :; }
jupyter() { sage "$@"; }
python() { sage "$@"; }
sage-once --cli -q >/dev/null
[[ $CONDA_DEFAULT_ENV == other ]]
[[ $(sage-once) == '<notebook><--no-browser>' ]]
[[ $(sage-once -cli -q) == '<-q>' ]]
[[ $(sage-once -n --port=9000) == '<notebook><--no-browser><--port=9000>' ]]
[[ $(sage-once --lab) == '<lab><--no-browser>' ]]
[[ $(sage-once -- -n jupyter) == '<-n><jupyter>' ]]
[[ $(sage-once 'a b.sage') == '<a b.sage>' ]]
[[ $(sage-calc '2^10') == '<-c><print((2^10))>' ]]
[[ $(sage-list) == '<server><list>' ]]
[[ $(sage-stop 8888) == '<server><stop><8888>' ]]
for p in 0 -1 65536 abc ''; do
    if sage-stop "$p" 2>/dev/null; then exit 1; fi
done
sage-info >/dev/null
conda-once sage sage >/dev/null
[[ $CONDA_DEFAULT_ENV == other ]]
if conda-once missing true 2>/dev/null; then exit 1; else [[ $? == 7 ]]; fi
activate-sage
activate-sage
[[ $CONDA_SHLVL == 2 ]]
exit-conda
[[ $CONDA_SHLVL == 0 ]]
CONDA_SHLVL=1
conda() { :; }
if exit-conda 2>/dev/null; then exit 1; fi
previous_path=$PATH
source "$(dirname -- "${BASH_SOURCE[0]}")/init.bash"
[[ $PATH == "$previous_path" ]]
for cmd in system-info network-info port-check; do
    "$cmd" --help >/dev/null
done
for port in 0 65536 08 '80 or 90'; do
    if port-check "$port" 2>/dev/null; then exit 1; else [[ $? == 2 ]]; fi
done
[[ $(sage-once -n jupyterlab) == '<lab><--no-browser>' ]]
(
    unset -f conda
    unset CONDA_DEFAULT_ENV
    # shellcheck disable=SC2123 # Simulate a minimal installation.
    PATH=/nonexistent
    expect_missing() {
        local msg
        if msg=$("$@" 2>&1); then exit 1; else [[ $? == 127 ]]; fi
        [[ $msg == shell-utils:* && $msg != *$'\n'* ]]
    }
    expect_missing go-sage
    expect_missing conda-status
    CONDA_DEFAULT_ENV=sage
    unset -f jupyter-lab
    expect_missing go-sage --lab
    [[ $(go-sage -cli -q) == '<-q>' ]]
    unset -f sage
    expect_missing sage-calc '2^10'
)
[[ ${#_shell_utils_names[@]} == 22 ]]
for cmd in "${_shell_utils_names[@]}"; do
    [[ $(shell-utils-help "$cmd") == "Usage: $cmd"* ]]
    for flag in -h --help; do
        [[ $("$cmd" "$flag") == "Usage: $cmd"* ]]
    done
done
(
    conda() { echo "Unexpected conda invocation" >&2; exit 1; }
    exit-conda --help >/dev/null
    go-sage -h >/dev/null
    [[ $CONDA_SHLVL == 1 ]]
    CONDA_DEFAULT_ENV=sage
    [[ $(go-sage -- --help) == '<--help>' ]]
    [[ $(shell-utils-doctor) == *'[OK]      SageMath'* ]]
    unset -f conda
    [[ $(shell-utils-doctor) == *'[SKIPPED]'* ]]
)
COMP_CWORD=1
COMP_WORDS=(shell-utils-help sage-ca)
_shell_utils_complete
[[ ${COMPREPLY[*]} == sage-calc ]]
COMP_WORDS=(go-sage --l)
_shell_utils_complete
[[ ${COMPREPLY[*]} == --lab ]]
echo PASS

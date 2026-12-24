# shellcheck disable=SC2154 # Registry populated in help.bash.
_shell_utils_complete() {
    local cur=${COMP_WORDS[COMP_CWORD]-} options=(-h --help) word
    COMPREPLY=()
    if (( COMP_CWORD == 1 )); then
        case ${COMP_WORDS[0]} in
            shell-utils-help) options+=("${_shell_utils_names[@]}") ;;
            shell-utils-update) options+=(--check) ;;
            shell-utils-uninstall) options+=(--apply) ;;
            top-processes) options+=(cpu memory) ;;
            go-sage|sage-once) options+=(-cli --cli -n --notebook --lab --) ;;
        esac
    elif (( COMP_CWORD == 2 )) && [[ ${COMP_WORDS[0]} == go-sage || ${COMP_WORDS[0]} == sage-once ]] &&
        [[ ${COMP_WORDS[1]} == -n || ${COMP_WORDS[1]} == --notebook ]]; then
        options=(jupyter jupyterlab)
    else
        return 0
    fi
    for word in "${options[@]}"; do
        if [[ $word == "$cur"* ]]; then COMPREPLY+=("$word"); fi
    done
}
if [[ $- == *i* ]] && shopt -q progcomp; then
    complete -o default -F _shell_utils_complete "${_shell_utils_names[@]}"
fi

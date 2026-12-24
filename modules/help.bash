# Each module registers its commands when sourced.
_shell_utils_entries=()
_shell_utils_names=()
_shell_utils_register() {
    _shell_utils_entries+=("$1|$2|$3|$4")
    _shell_utils_names+=("$2")
}

_shell_utils_is_help() { [[ ${1-} == -h || ${1-} == --help ]]; }

shell-utils-help() {
    local target=${1-} row group name usage description previous=
    if (( $# > 1 )); then echo 'Usage: shell-utils-help [COMMAND]' >&2; return 2; fi
    if _shell_utils_is_help "$target"; then target=shell-utils-help; fi
    for row in "${_shell_utils_entries[@]}"; do
        IFS='|' read -r group name usage description <<< "$row"
        if [[ -n $target ]]; then
            if [[ $target == "$name" ]]; then
                printf 'Usage: %s\n%s\n' "$usage" "$description"
                return 0
            fi
        else
            if [[ $previous != "$group" ]]; then
                printf '\n[%s]\n' "$group"
                previous=$group
            fi
            printf '  %-22s %s\n' "$name" "$description"
        fi
    done
    if [[ -n $target ]]; then
        printf 'Unknown command: %s\n' "$target" >&2
        return 2
    fi
    printf '\nRun shell-utils-help COMMAND for usage.\n'
}

_shell_utils_register General shell-utils-help 'shell-utils-help [COMMAND]' 'List commands or show usage for one command.'

_shell_utils_require() {
    local cmd missing=()
    for cmd in "$@"; do
        command -v -- "$cmd" >/dev/null 2>&1 || missing+=("$cmd")
    done
    if (( ${#missing[@]} )); then
        printf 'shell-utils: Missing required commands: %s. Check your installation and PATH.\n' "${missing[*]}" >&2
        return 127
    fi
}

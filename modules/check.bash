_shell_utils_require() {
    local cmd missing=()
    for cmd in "$@"; do
        command -v -- "$cmd" >/dev/null 2>&1 || missing+=("$cmd")
    done
    if (( ${#missing[@]} )); then
        printf 'shell-utils: %s が見つからないため、この機能は使えません。インストール状況と PATH を確認してください。\n' "${missing[*]}" >&2
        return 127
    fi
}

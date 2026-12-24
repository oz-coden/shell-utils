mkcd() {
    if _shell_utils_is_help "$@"; then shell-utils-help mkcd; return; fi
    if (( $# != 1 )) || [[ -z $1 ]]; then echo 'Usage: mkcd DIRECTORY' >&2; return 2; fi
    _shell_utils_require mkdir || return
    local dir=$1
    [[ $dir == /* ]] || dir=./$dir
    mkdir -p -- "$dir" || return
    CDPATH='' builtin cd -- "$dir" || return
}

shell-utils-uninstall() {
    if _shell_utils_is_help "$@"; then shell-utils-help shell-utils-uninstall; return; fi
    _shell_utils_require python3 || return
    python3 -I "${BASH_SOURCE[0]%/modules/files.bash}/lib/uninstall.py" "$@"
}
_shell_utils_register Files mkcd 'mkcd DIRECTORY' 'Create a directory and enter it in this shell.'
_shell_utils_register Files shell-utils-uninstall 'shell-utils-uninstall [--apply]' 'Preview removal of the standard Bash startup block. Keep the checkout.'

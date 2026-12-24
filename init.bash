# Source after conda init.
_shell_utils_load() {
    local root
    root=${BASH_SOURCE[0]}
    if [[ $root == */* ]]; then root=${root%/*}; else root=.; fi
    root=$(CDPATH='' cd -- "${root:-/}" && pwd -P) || return
    source "$root/modules/check.bash" || return
    source "$root/modules/help.bash" || return
    source "$root/modules/diagnostics.bash" || return
    source "$root/modules/update.bash" || return
    source "$root/modules/conda.bash" || return
    source "$root/modules/sage.bash" || return
    source "$root/modules/system.bash" || return
    source "$root/modules/files.bash" || return
    source "$root/modules/completion.bash" || return
    case ":${PATH:-}:" in
        *":$root/bin:"*) ;;
        *) export PATH="${PATH:+$PATH:}$root/bin" ;;
    esac
}
_shell_utils_load || { unset -f _shell_utils_load; return 1; }
unset -f _shell_utils_load

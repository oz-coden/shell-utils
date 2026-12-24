# Source after conda init.
_shell_utils_load() {
    local root
    root=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P) || return
    source "$root/modules/conda.bash" || return
    source "$root/modules/sage.bash" || return
    case ":${PATH:-}:" in
        *":$root/bin:"*) ;;
        *) export PATH="${PATH:+$PATH:}$root/bin" ;;
    esac
}
_shell_utils_load || { unset -f _shell_utils_load; return 1; }
unset -f _shell_utils_load

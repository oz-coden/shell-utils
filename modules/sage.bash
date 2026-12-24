_shell_utils_jupyter() {
    _shell_utils_require jupyter "jupyter-$1" || return
    jupyter "$@"
}

# shellcheck disable=SC2120 # Public function accepts --help.
activate-sage() {
    if _shell_utils_is_help "$@"; then shell-utils-help activate-sage; return; fi
    if (( $# )); then echo "Usage: activate-sage" >&2; return 2; fi
    [[ ${CONDA_DEFAULT_ENV:-} == sage ]] || _shell_utils_activate sage
}

go-sage() {
    if _shell_utils_is_help "$@"; then shell-utils-help go-sage; return; fi
    activate-sage || return
    if (( $# == 0 )); then
        _shell_utils_jupyter notebook --no-browser
        return
    fi
    case "$1" in
        -cli|--cli) shift ;;
        -n|--notebook)
            shift
            case ${1-} in
                jupyter) shift ;;
                jupyterlab) shift; _shell_utils_jupyter lab --no-browser "$@"; return ;;
            esac
            _shell_utils_jupyter notebook --no-browser "$@"
            return ;;
        --lab)
            shift
            _shell_utils_jupyter lab --no-browser "$@"
            return ;;
        --) shift ;;
    esac
    _shell_utils_require sage || return
    sage "$@"
}

sage-once() (
    if _shell_utils_is_help "$@"; then shell-utils-help sage-once; return; fi
    go-sage "$@"
)

sage-list() (
    if _shell_utils_is_help "$@"; then shell-utils-help sage-list; return; fi
    if (( $# )); then echo "Usage: sage-list" >&2; return 2; fi
    activate-sage && _shell_utils_jupyter server list
)

sage-stop() (
    if _shell_utils_is_help "$@"; then shell-utils-help sage-stop; return; fi
    if (( $# != 1 )) || [[ ! $1 =~ ^[1-9][0-9]{0,4}$ ]] || (( $1 > 65535 )); then
        echo 'Usage: sage-stop PORT (1-65535)' >&2
        return 2
    fi
    activate-sage && _shell_utils_jupyter server stop "$1"
)

sage-info() (
    if _shell_utils_is_help "$@"; then shell-utils-help sage-info; return; fi
    if (( $# )); then echo "Usage: sage-info" >&2; return 2; fi
    activate-sage || return
    _shell_utils_require sage python jupyter || return
    conda-status
    sage --version && python --version && jupyter --version
)

sage-calc() {
    if _shell_utils_is_help "$@"; then shell-utils-help sage-calc; return; fi
    if (( $# != 1 )); then
        echo "Usage: sage-calc 'EXPRESSION'" >&2
        return 2
    fi
    sage-once -c "print(($1))"
}
_shell_utils_register SageMath activate-sage 'activate-sage' 'Activate the sage environment in this shell.'
_shell_utils_register SageMath go-sage 'go-sage [-cli, --cli, -n, --notebook, --lab, --] [ARGS...]' 'Start Notebook by default. Use --cli for Sage, --lab for Lab or -- to pass arguments directly to Sage.'
_shell_utils_register SageMath sage-once 'sage-once [GO-SAGE OPTIONS] [ARGS...]' 'Run go-sage in a subshell. See shell-utils-help go-sage.'
_shell_utils_register SageMath sage-list 'sage-list' 'List Jupyter servers. Output may contain tokens.'
_shell_utils_register SageMath sage-stop 'sage-stop PORT' 'Stop a Jupyter server on the specified port (1-65535).'
_shell_utils_register SageMath sage-info 'sage-info' 'Show environment and Sage, Python and Jupyter versions.'
_shell_utils_register SageMath sage-calc 'sage-calc EXPRESSION' 'Evaluate one quoted, trusted Sage expression.'

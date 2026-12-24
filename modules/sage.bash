_shell_utils_jupyter() {
    _shell_utils_require jupyter "jupyter-$1" || return
    jupyter "$@"
}

activate-sage() {
    [[ ${CONDA_DEFAULT_ENV:-} == sage ]] || _shell_utils_activate sage
}

go-sage() {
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

sage-once() ( go-sage "$@" )

sage-list() ( activate-sage && _shell_utils_jupyter server list )

sage-stop() (
    if (( $# != 1 )) || [[ ! $1 =~ ^[1-9][0-9]{0,4}$ ]] || (( $1 > 65535 )); then
        echo 'Usage: sage-stop PORT (1-65535)' >&2
        return 2
    fi
    activate-sage && _shell_utils_jupyter server stop "$1"
)

sage-info() (
    activate-sage || return
    _shell_utils_require sage python jupyter || return
    conda-status
    sage --version && python --version && jupyter --version
)

sage-calc() {
    if (( $# != 1 )); then
        echo "Usage: sage-calc 'EXPRESSION'" >&2
        return 2
    fi
    sage-once -c "print(($1))"
}

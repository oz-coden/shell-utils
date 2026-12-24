activate-sage() {
    [[ ${CONDA_DEFAULT_ENV:-} == sage ]] || conda activate sage
}

go-sage() {
    activate-sage || return
    if (( $# == 0 )); then
        jupyter notebook --no-browser
        return
    fi
    case "$1" in
        -cli|--cli) shift ;;
        -n|--notebook)
            shift
            case ${1-} in
                jupyter) shift ;;
                jupyterlab) shift; jupyter lab --no-browser "$@"; return ;;
            esac
            jupyter notebook --no-browser "$@"
            return ;;
        --lab)
            shift
            jupyter lab --no-browser "$@"
            return ;;
        --) shift ;;
    esac
    sage "$@"
}

sage-once() ( go-sage "$@" )

sage-list() ( activate-sage && jupyter server list )

sage-stop() (
    if (( $# != 1 )) || [[ ! $1 =~ ^[1-9][0-9]{0,4}$ ]] || (( $1 > 65535 )); then
        echo 'Usage: sage-stop PORT (1-65535)' >&2
        return 2
    fi
    activate-sage && jupyter server stop "$1"
)

sage-info() (
    activate-sage || return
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

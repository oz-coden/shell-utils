conda-status() {
    printf 'Environment: %s\nLevel: %s\nPrefix: %s\n' \
        "${CONDA_DEFAULT_ENV:-none}" "${CONDA_SHLVL:-0}" "${CONDA_PREFIX:--}"
}

conda-once() (
    if (( $# < 2 )) || [[ -z $1 ]]; then
        echo 'Usage: conda-once ENV COMMAND [ARGS...]' >&2
        return 2
    fi
    conda activate "$1" || return
    shift
    "$@"
)

exit-conda() {
    local level
    while (( ${CONDA_SHLVL:-0} > 0 )); do
        level=$CONDA_SHLVL
        conda deactivate || return
        if (( ${CONDA_SHLVL:-0} >= level )); then
            echo 'Conda level did not decrease. Aborting.' >&2
            return 1
        fi
    done
}

_shell_utils_conda() {
    _shell_utils_require conda || return
    if ! declare -F conda >/dev/null; then
        echo 'shell-utils: Conda is not initialized. Run "conda init bash" and restart Bash.' >&2
        return 1
    fi
}

_shell_utils_activate() {
    _shell_utils_conda || return
    local rc
    if conda activate "$1" 2>/dev/null; then
        return 0
    else
        rc=$?
        printf 'shell-utils: Could not activate Conda environment %q. Check "conda env list".\n' "$1" >&2
        return "$rc"
    fi
}

conda-status() {
    _shell_utils_require conda || return
    printf 'Environment: %s\nLevel: %s\nPrefix: %s\n' \
        "${CONDA_DEFAULT_ENV:-none}" "${CONDA_SHLVL:-0}" "${CONDA_PREFIX:--}"
}

conda-once() (
    if (( $# < 2 )) || [[ -z $1 ]]; then
        echo 'Usage: conda-once ENV COMMAND [ARGS...]' >&2
        return 2
    fi
    _shell_utils_activate "$1" || return
    shift
    _shell_utils_require "$1" || return
    "$@"
)

exit-conda() {
    _shell_utils_conda || return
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

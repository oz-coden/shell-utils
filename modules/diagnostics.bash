shell-utils-version() {
    if _shell_utils_is_help "$@"; then shell-utils-help shell-utils-version; return; fi
    if (( $# )); then echo 'Usage: shell-utils-version' >&2; return 2; fi
    local repo=${BASH_SOURCE[0]%/modules/diagnostics.bash} branch commit
    _shell_utils_require git || return
    if [[ ! -e $repo/.git ]] || ! commit=$(git -C "$repo" rev-parse --short HEAD 2>/dev/null); then
        echo 'shell-utils: Git checkout unavailable.' >&2
        return 1
    fi
    branch=$(git -C "$repo" symbolic-ref -q --short HEAD) || branch=DETACHED
    printf 'shell-utils\nCommit: %s\nBranch: %s\n' "$commit" "$branch"
}

_shell_utils_probe() {
    local label=$1 missing=() cmd
    shift
    for cmd in "$@"; do
        command -v "$cmd" >/dev/null 2>&1 || missing+=("$cmd")
    done
    if (( ${#missing[@]} )); then
        printf '[MISSING] %s (%s)\n' "$label" "${missing[*]}"
    else
        printf '[OK]      %s\n' "$label"
    fi
}

shell-utils-doctor() (
    if _shell_utils_is_help "$@"; then shell-utils-help shell-utils-doctor; return; fi
    if (( $# )); then echo 'Usage: shell-utils-doctor' >&2; return 2; fi
    printf '[OK]      Bash %s\n' "$BASH_VERSION"
    _shell_utils_probe Git git
    _shell_utils_probe extract python3
    _shell_utils_probe disk-usage du sort numfmt
    _shell_utils_probe top-processes ps awk
    _shell_utils_probe mkcd mkdir
    _shell_utils_probe system-info uname awk nproc free df
    _shell_utils_probe network-info ip awk
    _shell_utils_probe port-check ss
    _shell_utils_probe Conda conda
    if ! declare -F conda >/dev/null; then
        echo '[SKIPPED] Sage environment checks require initialized Conda.'
        return 0
    fi
    if ! activate-sage >/dev/null 2>&1; then
        echo '[FAILED]  Could not activate the sage environment.'
        return 0
    fi
    echo '[OK]      Conda environment: sage'
    _shell_utils_probe SageMath sage
    _shell_utils_probe Python python
    _shell_utils_probe 'Jupyter Notebook' jupyter jupyter-notebook
    _shell_utils_probe JupyterLab jupyter jupyter-lab
    _shell_utils_probe 'Jupyter Server' jupyter jupyter-server
)
_shell_utils_register General shell-utils-doctor shell-utils-doctor 'Check command availability and the sage environment.'
_shell_utils_register General shell-utils-version shell-utils-version 'Show the installed Git commit and branch.'

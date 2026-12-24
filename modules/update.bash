shell-utils-update() {
    if _shell_utils_is_help "$@"; then shell-utils-help shell-utils-update; return; fi
    if (( $# > 1 )) || { (( $# == 1 )) && [[ $1 != --check ]]; }; then
        echo 'Usage: shell-utils-update [--check]' >&2
        return 2
    fi
    _shell_utils_require git || return
    local repo=${BASH_SOURCE[0]%/modules/update.bash} changes
    if [[ ! -e $repo/.git || $(git -C "$repo" rev-parse --show-toplevel 2>/dev/null) != "$repo" ]]; then
        echo 'shell-utils: Expected a Git checkout at the installation path.' >&2
        return 1
    fi
    if [[ $(git -C "$repo" symbolic-ref -q HEAD) != refs/heads/main ]]; then
        echo 'shell-utils: Switch to main before updating.' >&2
        return 1
    fi
    if [[ ${1-} == --check ]]; then
        local remote head
        remote=$(git -C "$repo" ls-remote --exit-code origin refs/heads/main) || return
        remote=${remote%%[[:space:]]*}
        head=$(git -C "$repo" rev-parse HEAD) || return
        if [[ $head == "$remote" ]]; then
            echo 'Already up to date.'
        elif git -C "$repo" merge-base --is-ancestor "$remote" HEAD 2>/dev/null; then
            echo 'Local main is ahead of origin/main.'
        else
            printf 'Remote main differs (%s). Run shell-utils-update to try a fast-forward.\n' "${remote:0:12}"
        fi
        return 0
    fi
    changes=$(git -C "$repo" status --porcelain) || return
    if [[ -n $changes ]]; then
        echo 'shell-utils: Working tree is not clean. Check git status before updating.' >&2
        return 1
    fi
    git -C "$repo" fetch origin main || return
    if ! git -C "$repo" merge-base --is-ancestor HEAD FETCH_HEAD; then
        echo 'shell-utils: Local commits are not on origin/main. Update manually.' >&2
        return 1
    fi
    git -C "$repo" merge --ff-only --no-overwrite-ignore FETCH_HEAD || return
    source "$repo/init.bash" || return
    echo 'shell-utils: Reloaded in this shell.'
}
_shell_utils_register General shell-utils-update 'shell-utils-update [--check]' 'Fast-forward main from origin and reload this shell.'

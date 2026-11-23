#!/bin/bash
# Unified fd search for lf.
#
#   fd_search.sh                 files fd lists by default (ignore files respected)
#   fd_search.sh --hidden        ... plus hidden dotfiles
#   fd_search.sh --no-ignore     ... ignoring .gitignore/.ignore
#   fd_search.sh --invisible     only what the default search hides:
#                                hidden files ∪ git-ignored files (no reload,
#                                the list is computed once and fzf filters it)
#
# Any other argument is forwarded to fd verbatim.

preview="bat --color=always --style=numbers {}"

# Files the default `fd` search leaves out: everything under hidden paths plus
# every file git ignores. `.git` itself stays out of both halves.
invisible_files() {
    comm -13 \
        <(fd --type f --exclude .git 2>/dev/null | sort) \
        <(fd --type f --hidden --exclude .git 2>/dev/null | sort)
    if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        git ls-files --others --ignored --exclude-standard -z 2>/dev/null |
            while IFS= read -r -d '' path; do
                [ -f "$path" ] && printf '%s\n' "$path"
            done
    fi
}

if [ "${1:-}" = "--invisible" ]; then
    res="$(
        invisible_files | sort -u |
            fzf --with-shell 'bash -c' --ansi --layout=reverse \
                --header 'Hidden and git-ignored files' \
                --preview "$preview"
    )"
else
    res="$(
        FD_PREFIX="fd --color=always \
            --type f \
            --exclude '.git' \
            --ignore-case \
            $*"
        FZF_DEFAULT_COMMAND="$FD_PREFIX ''" \
            fzf --with-shell 'bash -c' \
            --bind "change:reload:$FD_PREFIX {q} || true" \
            --ansi --header 'Search in files' \
            --preview "$preview"
    )"
fi

[ -n "$res" ] && lf -remote "send $id select \"${res//\"/\\\"}\""

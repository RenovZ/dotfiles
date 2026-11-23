#!/bin/bash
# Keybinding cheat sheet for lf.
#
# Each `map` in lfrc is documented by a `## description` line directly above
# it. This script lists those (key, description) pairs in fzf and replays the
# chosen key sequence through `push`, so picking an entry does exactly what
# pressing the keys would do.

lfrc="${LF_KEYHELP_CONFIG:-$HOME/.config/lf/lfrc}"

rows="$(
    awk '
        /^## / { desc = substr($0, 4); next }
        /^#/ || /^[[:space:]]*$/ { desc = ""; next }
        /^map[[:space:]]/ {
            if (desc == "") next
            rest = substr($0, 5)
            sub(/^[[:space:]]+/, "", rest)
            key = rest
            sub(/[[:space:]].*$/, "", key)
            cmd = rest
            sub(/^[^[:space:]]+[[:space:]]*/, "", cmd)
            if (key == "" || cmd == "") next
            printf "%-4s %s\t%s\n", key, desc, key
            desc = ""
        }
    ' "$lfrc" 2>/dev/null
)"

[ -n "$rows" ] || exit 0

# fzf echoes the original line; the key sequence is the field after the tab.
sel="$(
    printf '%s\n' "$rows" |
        fzf --no-sort --layout=reverse --delimiter='\t' --with-nth=1 \
            --prompt='key> ' \
            --header='lf keybindings  (enter: run, esc: close)'
)"

keys="${sel##*$'\t'}"
[ -n "$keys" ] && lf -remote "send $id push $keys"

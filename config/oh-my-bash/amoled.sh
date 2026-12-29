#! bash oh-my-bash.module
# onefetch can't change the colors of its language bar and activity graph, so turn them grey here.
onefetch() {
    [[ -t 1 ]] || { command onefetch "$@"; return; }
    (
        set -o pipefail
        command onefetch "$@" | sed -E '
            s/\x1b\[(37;)?([34])1m/\x1b[\28;2;255;255;255m/g
            s/\x1b\[(37;)?([34])2m/\x1b[\28;2;176;176;176m/g
            s/\x1b\[(37;)?([34])3m/\x1b[\28;2;122;122;122m/g
            s/\x1b\[(37;)?([34])4m/\x1b[\28;2;90;90;90m/g
            s/\x1b\[(37;)?([34])5m/\x1b[\28;2;64;64;64m/g
            s/\x1b\[(37;)?([34])6m/\x1b[\28;2;44;44;44m/g'
    )
}

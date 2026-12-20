# Shared by the install scripts
CONF=${XDG_CONFIG_HOME:-$HOME/.config}
STATE=${XDG_STATE_HOME:-$HOME/.local/state}/amoled-i3
say() { printf '\033[1m%s\033[0m\n' "$*"; }
die() { printf '%s\n' "$*" >&2; exit 1; }

# Remember a path before changing it: the original is kept once, so running the
# installer again never overwrites your backup.
track() {
    mkdir -p "$STATE"
    grep -qxF "$1" "$STATE/files" 2>/dev/null && return
    if [ -e "$1" ] || [ -L "$1" ]; then
        mkdir -p "$STATE/backup$(dirname "$1")"
        cp -a "$1" "$STATE/backup$1"
    fi
    printf '%s\n' "$1" >> "$STATE/files"
}
put() { # put <source> <destination>
    track "$2"
    mkdir -p "$(dirname "$2")"
    rm -rf "$2"
    cp -r "$1" "$2"
}
find_i3_config() {
    for I3 in "$CONF/i3/config" "$HOME/.i3/config"; do [ -f "$I3" ] && return; done
    die "No i3 config found. Run i3-config-wizard first."
}

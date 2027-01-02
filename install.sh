#!/usr/bin/env bash
# ./install.sh [--no-packages]
# Your own files are backed up first; ./uninstall.sh puts them back.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
. scripts/lib.sh
[ "$(id -u)" -ne 0 ] || die "Run this as your normal user, not root."

PACKAGES="i3-wm quickshell picom rofi alacritty btop fastfetch ttf-input-nerd jq python iproute2 xorg-xrandr adwaita-icon-theme qt6ct libpulse"
if [ "${1:-}" != --no-packages ]; then
    if command -v pacman >/dev/null; then
        say "Installing packages"
        # shellcheck disable=SC2086
        sudo pacman -S --needed $PACKAGES
    else
        echo "Not Arch: install these yourself: $PACKAGES"
    fi
fi
command -v i3 >/dev/null || die "i3 is not installed."
command -v quickshell >/dev/null || die "Quickshell is not installed: https://quickshell.org"
command -v python3 >/dev/null || die "Python 3 is not installed."
find_i3_config

say "Copying configs"
put config/quickshell "$CONF/quickshell"
for f in rofi/config.rasi rofi/themes/amoled.rasi alacritty/alacritty.toml btop/themes/amoled.theme \
         fastfetch/config.jsonc onefetch/config.jsonc gtk-3.0/gtk.css gtk-3.0/settings.ini gtk-4.0/gtk.css gtk-4.0/settings.ini \
         qt6ct/colors/amoled.conf; do
    put "config/$f" "$CONF/$f"
done
put config/picom/picom.conf "$CONF/picom.conf"
put config/picom/i3-drag.glsl "$CONF/picom/i3-drag.glsl"
DATA=${XDG_DATA_HOME:-$HOME/.local/share}
put config/share/gtksourceview-4/styles/amoled.xml "$DATA/gtksourceview-4/styles/amoled.xml"

track "$DATA/icons/Amoled"
python3 scripts/make-icons.py || true

track "$CONF/btop/btop.conf"
touch "$CONF/btop/btop.conf"
sed -i '/^color_theme *=/d' "$CONF/btop/btop.conf"
echo 'color_theme = "amoled"' >> "$CONF/btop/btop.conf"

track "$CONF/qt6ct/qt6ct.conf"
printf '[Appearance]\ncolor_scheme_path=%s/qt6ct/colors/amoled.conf\ncustom_palette=true\nstyle=Fusion\n' "$CONF" > "$CONF/qt6ct/qt6ct.conf"

if command -v fooyin >/dev/null; then
    track "$CONF/fooyin/fooyin.conf"
    track "$CONF/fooyin/layouts/Amoled.fyl"
    track "${XDG_STATE_HOME:-$HOME/.local/state}/fooyin/fooyin.state"
    python3 scripts/fooyin.py || true
fi

SUNBIRD="$DATA/discord-phoenix/sunbird"
if [ -d "$SUNBIRD" ]; then
    put config/discord-phoenix/amoled.theme.css "$SUNBIRD/themes/amoled.theme.css"
fi

OSH_DIR=${OSH:-$HOME/.oh-my-bash}
if [ -d "$OSH_DIR" ] && [ -f "$HOME/.bashrc" ]; then
    put config/oh-my-bash/amoled.theme.sh "${OSH_CUSTOM:-$OSH_DIR/custom}/themes/amoled/amoled.theme.sh"
    put config/oh-my-bash/amoled.sh "${OSH_CUSTOM:-$OSH_DIR/custom}/amoled.sh"
    track "$HOME/.bashrc"
    sed -i 's/^OSH_THEME=.*/OSH_THEME="amoled"/' "$HOME/.bashrc"
    # The update prompt blocks login on a tty until answered, so i3 never starts
    sed -i 's/^# *DISABLE_AUTO_UPDATE=.*/DISABLE_AUTO_UPDATE="true"/' "$HOME/.bashrc"
    grep -q '^DISABLE_AUTO_UPDATE=' "$HOME/.bashrc" ||
        sed -i '0,/^source .*oh-my-bash\.sh/s//DISABLE_AUTO_UPDATE="true"\n&/' "$HOME/.bashrc"
fi

if gsettings list-schemas 2>/dev/null | grep -q '^org.xfce.mousepad.preferences.view$'; then
    gsettings set org.xfce.mousepad.preferences.view color-scheme amoled
fi
primary=$(xrandr --query 2>/dev/null | awk '/ connected primary/{print $1; exit}' || true)
if [ -n "$primary" ]; then
    sed -i "s/property string monitor: \"\"/property string monitor: \"$primary\"/" "$CONF/quickshell/Theme.qml"
fi

say "Updating i3"
track "$I3"
track "$(dirname "$I3")/amoled.conf"
python3 scripts/i3-include.py "$I3" config/i3/amoled.conf
if [ -f "$(dirname "$I3")/amoled-voice.conf" ]; then   # keep dictation when updating
    python3 scripts/i3-include.py "$I3" config/i3/amoled-voice.conf
fi
i3 -C -c "$I3" || die "i3 doesn't accept the new config. Run ./uninstall.sh to undo."

if [ -n "${DISPLAY:-}" ] && i3-msg -q reload 2>/dev/null; then
    i3-msg -q 'exec --no-startup-id picom'
    i3-msg -q "exec --no-startup-id $CONF/quickshell/scripts/launch.sh"
fi
say "Done. If you use polybar or dunst, remove them from your i3 config: this replaces both."

#!/usr/bin/env bash
# Restores every file the installers changed. Installed packages stay.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
. scripts/lib.sh
[ -f "$STATE/files" ] || die "Nothing to undo."
systemctl --user disable --now voxtype 2>/dev/null || true
while IFS= read -r f; do
    rm -rf "$f"
    if [ -e "$STATE/backup$f" ] || [ -L "$STATE/backup$f" ]; then cp -a "$STATE/backup$f" "$f"; fi
done < "$STATE/files"
rm -rf "$STATE"
systemctl --user daemon-reload 2>/dev/null || true
if gsettings list-schemas 2>/dev/null | grep -q '^org.xfce.mousepad.preferences.view$'; then
    gsettings reset org.xfce.mousepad.preferences.view color-scheme
fi
[ -n "${DISPLAY:-}" ] && i3-msg -q reload 2>/dev/null || true
say "Restored. Log out and back in to finish."

#!/bin/sh
# after-tray.sh <command...>: start an app once the tray exists (max 10 s wait).
# Qt apps such as OpenRGB and OBS pick their tray type at startup, so if they
# start before Quickshell their icon never shows up.
i=0
while [ $i -lt 50 ]; do
    busctl --user status org.kde.StatusNotifierWatcher >/dev/null 2>&1 && break
    i=$((i + 1)); sleep 0.2
done
exec "$@"

#!/bin/sh
# Started by i3. Keeps the shell running; a second copy exits at once.
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/quickshell-launch.lock"
flock -n 9 || exit 0
while true; do
    quickshell 9>&-
    sleep 2
done

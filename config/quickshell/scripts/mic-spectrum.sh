#!/bin/sh
# mic-spectrum.sh <pipewire source name> <bars>: one line of "n;n;n;" (0-100) per frame
conf=$(mktemp "${XDG_RUNTIME_DIR:-/tmp}/cava-mic.XXXXXX") || exit 1
trap 'kill $pid 2>/dev/null; rm -f "$conf"' EXIT
trap 'exit 0' TERM INT HUP
cat > "$conf" <<CONF
[general]
bars = $2
framerate = 60
autosens = 1
lower_cutoff_freq = 120
higher_cutoff_freq = 7000
[input]
method = pipewire
source = $1
channels = 1
[output]
method = raw
raw_target = /dev/stdout
data_format = ascii
ascii_max_range = 100
channels = mono
[smoothing]
noise_reduction = 60
CONF
cava -p "$conf" & pid=$!
wait $pid

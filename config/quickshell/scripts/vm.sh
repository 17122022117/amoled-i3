#!/bin/sh
# Windows VM button: vm.sh open|stop|stuck <vm name>
# open: start the VM if needed, then show Looking Glass. stop: press its power button.
vm=${2:-win11}
PATH=$HOME/.local/bin:$PATH
export LC_ALL=C LIBVIRT_DEFAULT_URI=qemu:///system
fail() { notify-send -u critical -a "Windows VM" "$1" "$2"; exit 1; }
case $1 in
open)
    if [ "$(virsh domstate $vm 2>/dev/null)" != running ]; then
        # Can take a while if libvirt hooks prepare the GPU
        out=$(virsh start $vm 2>&1) || fail "Windows didn't start" "$(echo "$out" | grep . | tail -n 3)"
    fi
    if pgrep -x -u "$(id -u)" looking-glass-c >/dev/null; then
        i3-msg '[class="looking-glass-client"] focus' >/dev/null
    else
        command -v looking-glass-client >/dev/null || fail "Windows is running" "looking-glass-client is not installed"
        setsid -f looking-glass-client >"${XDG_RUNTIME_DIR:-/tmp}/looking-glass-client.log" 2>&1
    fi ;;
stop)
    # ACPI, not the guest agent: the agent forces apps closed and loses unsaved work
    out=$(virsh shutdown $vm --mode acpi 2>&1) || fail "Couldn't shut down Windows" "$out" ;;
stuck)
    notify-send -a "Windows VM" "Windows is still running" "An app may be waiting for you to save your work." ;;
esac

#!/usr/bin/env bash
# Refresh rate and power profile follow the charger:
#   plugged in: 240 Hz, performance    on battery: 60 Hz, power-saver
# The profile is only set at login and when the charger state changes, so a
# profile picked by hand stays until the next plug/unplug.
# No polling: sleeps until the kernel reports a charger event, then asks Hyprland
# to re-sync. Unlocking (Quickshell Lock.qml) also re-syncs, which covers changes
# made during suspend/hibernate. Rates live in monitors.lua.
AC_FILE=${AC_FILE:-/sys/class/power_supply/ADP0/online}
sock="$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket.sock"

# One watcher per Hyprland session.
exec 9>"$XDG_RUNTIME_DIR/power-refresh-$HYPRLAND_INSTANCE_SIGNATURE.lock"
flock -n 9 || exit 0

coproc EVENTS { exec 9>&-; exec stdbuf -oL ${EVENT_CMD:-udevadm monitor --udev --subsystem-match=power_supply}; }
events_pid=$EVENTS_PID
events_fd=${EVENTS[0]}
trap 'kill "$events_pid" 2>/dev/null' EXIT
trap 'exit 0' TERM INT HUP

last=""
last_profile=""
while [[ -S $sock ]]; do            # stop once this Hyprland session is gone
    now=$(<"$AC_FILE")
    if [[ $now != "$last" ]]; then
        # Only "ok" counts as done; anything else is retried on the next event.
        [[ $(hyprctl eval 'DisplayMode.syncPower()' 2>&1 9>&-) == ok ]] && last=$now
    fi
    if [[ $now != "$last_profile" ]]; then
        [[ $now == 0 ]] && profile=power-saver || profile=performance
        powerprofilesctl set "$profile" 9>&- && last_profile=$now
    fi
    read -r -u "$events_fd" _ || exit 1     # blocks, using no CPU, until an event
done

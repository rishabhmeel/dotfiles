#!/bin/sh
# Screen-off helper for hypridle.
# If the session is locked (Quickshell lock active) and an external monitor is
# connected, turn off only the laptop panel (eDP-1) so the external monitor
# stays on. Otherwise fall back to turning every screen off, as before.

if [ "$(qs ipc call lock isLocked 2>/dev/null)" = true ]; then
    # External monitor present AND enabled?
    if hyprctl monitors -j | jq -e '.[] | select(.name == "HDMI-A-1" and .disabled == false)' >/dev/null 2>&1; then
        hyprctl dispatch 'hl.dsp.dpms({ action = "off", monitor = "eDP-1" })'
        exit 0
    fi
fi

hyprctl dispatch 'hl.dsp.dpms({ action = "off" })'

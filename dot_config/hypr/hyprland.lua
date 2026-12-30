-- ~/.config/hypr/hyprland.lua
-- Docs: https://wiki.hypr.land/Configuring/Start/

---- MY PROGRAMS ----

mainMod    = "SUPER"
terminal   = "kitty"
fileManager = "kitty yazi"   -- mine (43PR default: thunar)
browser    = "brave"

-- Overrides written by Quickshell (Settings > Configs): mainMod, browser.
-- Must load before keybinds.lua, which reads these globals when binding.
do
    local f = os.getenv("HOME") .. "/.config/quickshell/state/prefs.lua"
    local fh = io.open(f, "r")
    if fh then
        fh:close()
        local ok, err = pcall(dofile, f)
        if not ok then print("state/prefs.lua failed: " .. tostring(err)) end
    end
end

---- AUTOSTART ----

hl.on("hyprland.start", function()
    -- hl.exec_cmd("dunst") replaced with quickshell
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("nm-applet")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd("~/.config/hypr/scripts/wallpaper-restore.sh")
    hl.exec_cmd("~/.config/hypr/scripts/live-wallpaper-pause.sh")
    hl.exec_cmd("QS_ICON_THEME=Papirus qs")
    hl.exec_cmd("sleep 3 && ~/.config/quickshell/modules/wallpapers/reactive.sh auto")
    -- mine, on top of 43PR:
    hl.exec_cmd("blueman-applet")
    -- One Waybar per monitor (Waybar is the bar; the Quickshell bar is hidden),
    -- so Super+B can hide each screen's bar on its own.
    hl.exec_cmd("waybar -c ~/.config/waybar/config-eDP-1.jsonc")
    hl.exec_cmd("waybar -c ~/.config/waybar/config-HDMI-A-1.jsonc")
    -- Idle: lock with the Quickshell lock screen, OLED screen-off (hypridle.conf).
    hl.exec_cmd("hypridle")
    -- Laptop panel: 240 Hz plugged in, 60 Hz on battery.
    hl.exec_cmd("~/.config/hypr/scripts/power-refresh.sh")
end)

---- ENVIRONMENT VARIABLES ----

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
-- mine: hybrid GPU. Intel iGPU (card1) renders and drives the laptop panel,
-- Nvidia dGPU (card0) only drives HDMI. See /etc/udev/rules.d/99-gpu-symlinks.rules.
hl.env("AQ_DRM_DEVICES", "/dev/dri/card1:/dev/dri/card0")
-- Cursor theme/size saved by Quickshell (Settings > Input > Cursor).
do
    local f = os.getenv("HOME") .. "/.config/quickshell/state/cursor.lua"
    local fh = io.open(f, "r")
    if fh then
        fh:close()
        pcall(dofile, f)
    end
end
hl.env("QT_QPA_PLATFORM", "wayland")
hl.env("MOZ_ENABLE_WAYLAND", "1")

---- INPUT ----

hl.config({
    input = {
        kb_layout = "us",
        follow_mouse = 1,
        sensitivity = 0,          -- mine (43PR: 0.5)
        touchpad = {
            natural_scroll = true,  -- mine
            scroll_factor = 0.3,    -- mine
            tap_to_click = true,
        },
    },
})

-- mine: 3-finger horizontal swipe switches workspaces
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

-- LAYOUT
hl.config({
    dwindle = { preserve_split = true },
})
hl.config({
    master = { new_status = "master" },
})

-- MISC
hl.config({
    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        allow_session_lock_restore = true
    },
})

local f = os.getenv("HOME") .. "/.config/quickshell/state/devices.lua"
if io.open(f, "r") then dofile(f) end

---- SPLIT-OUT FILES ----

require("monitors")
require("keybinds")
require("look")
do
    local f = os.getenv("HOME") .. "/.config/quickshell/state/look.lua"
    local fh = io.open(f, "r")
    if fh then
        fh:close()
        local ok, err = pcall(dofile, f)
        if not ok then print("state/look.lua failed: " .. tostring(err)) end
    end
end
require("rules")

-- Let applications follow the same XDG choice as Super+B.
hl.env("BROWSER", "python3 " .. os.getenv("HOME") .. "/.config/hypr/scripts/default-browser.py")

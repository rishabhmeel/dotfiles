-- ~/.config/hypr/keybinds.lua
-- Docs: https://wiki.hypr.land/Configuring/Basics/Binds/
--       https://wiki.hypr.land/Configuring/Basics/Dispatchers/

-- Defaults. Overrides come from state/binds.lua as kb_* (never reuse
-- terminal/browser — those globals are the program names from hyprland.lua).
local terminal_key      = "T"
local launcher_key      = "R"
local sidepanel_key     = "N"
local files_key         = "E"
local browser_key       = "B"
local close_key         = "Q"
local lock_key          = "L"
local power_key         = "GRAVE"
local settings_key      = "I"
local wallpapers_key    = "SHIFT + W"
local colorpicker_key   = "SHIFT + C"
local fullscreen_key    = "F"
local opacity_key       = "O"
local theme_key         = "period"
local todo_key          = "SHIFT + N"
local bar_key           = "SHIFT + W"
local clipboard_key     = "SHIFT + V"
local layout_key        = "X"
local float_key         = "Space"
local record_key        = "SHIFT + R"
local shot_key          = "Delete"
local shot_area_key     = "SHIFT + Print"
local ocr_key           = "SUPER + Print"
local mic_key           = "M"

do
    local f = os.getenv("HOME") .. "/.config/quickshell/state/binds.lua"
    local fh = io.open(f, "r")
    if fh then
        fh:close()
        local ok, err = pcall(dofile, f)
        if not ok then
            print("state/binds.lua failed: " .. tostring(err))
        else
            if kb_terminal      then terminal_key      = kb_terminal end
            if kb_launcher      then launcher_key      = kb_launcher end
            if kb_sidepanel     then sidepanel_key     = kb_sidepanel end
            if kb_files         then files_key         = kb_files end
            if kb_browser       then browser_key       = kb_browser end
            if kb_close         then close_key         = kb_close end
            if kb_lock          then lock_key          = kb_lock end
            if kb_power         then power_key         = kb_power end
            if kb_settings      then settings_key      = kb_settings end
            if kb_wallpapers    then wallpapers_key    = kb_wallpapers end
            if kb_colorpicker   then colorpicker_key   = kb_colorpicker end
            if kb_fullscreen    then fullscreen_key    = kb_fullscreen end
            if kb_opacity       then opacity_key       = kb_opacity end
            if kb_theme         then theme_key         = kb_theme end
            if kb_todo          then todo_key          = kb_todo end
            if kb_bar           then bar_key           = kb_bar end
            if kb_clipboard     then clipboard_key     = kb_clipboard end
            if kb_layout        then layout_key        = kb_layout end
            if kb_float         then float_key         = kb_float end
            if kb_record        then record_key        = kb_record end
            if kb_shot          then shot_key          = kb_shot end
            if kb_shot_area     then shot_area_key     = kb_shot_area end
            if kb_ocr           then ocr_key           = kb_ocr end
            if kb_mic           then mic_key           = kb_mic end
        end
    end
end

-- Symbols are not valid Hyprland key names, so map them to their xkb keysym
-- names. The settings GUI can emit them (e.g. "." for the theme bind), and an
-- unparsable key string otherwise aborts the rest of this file.
local keysym_names = {
    ["."] = "period",
    [","] = "comma",
    ["/"] = "slash",
    ["-"] = "minus",
    ["="] = "equal",
    [";"] = "semicolon",
    ["'"] = "apostrophe",
    ["`"] = "GRAVE",
    ["["] = "bracketleft",
    ["]"] = "bracketright",
    ["\\"] = "backslash",
}

local function normalize_key(value)
    local text = tostring(value or "")
    local whole = text:match("^%s*(.-)%s*$")
    if keysym_names[whole] then
        return keysym_names[whole]
    end

    local parts = {}
    for token in text:gmatch("[^+]+") do
        local trimmed = token:match("^%s*(.-)%s*$")
        if trimmed ~= "" then
            parts[#parts + 1] = keysym_names[trimmed] or trimmed
        end
    end
    if #parts == 0 then
        return whole
    end
    return table.concat(parts, " + ")
end

terminal_key      = normalize_key(terminal_key)
launcher_key      = normalize_key(launcher_key)
sidepanel_key     = normalize_key(sidepanel_key)
files_key         = normalize_key(files_key)
browser_key       = normalize_key(browser_key)
close_key         = normalize_key(close_key)
lock_key          = normalize_key(lock_key)
power_key         = normalize_key(power_key)
settings_key      = normalize_key(settings_key)
wallpapers_key    = normalize_key(wallpapers_key)
colorpicker_key   = normalize_key(colorpicker_key)
fullscreen_key    = normalize_key(fullscreen_key)
opacity_key       = normalize_key(opacity_key)
theme_key         = normalize_key(theme_key)
todo_key          = normalize_key(todo_key)
bar_key           = normalize_key(bar_key)
clipboard_key     = normalize_key(clipboard_key)
layout_key        = normalize_key(layout_key)
float_key         = normalize_key(float_key)
record_key        = normalize_key(record_key)
shot_key          = normalize_key(shot_key)
shot_area_key     = normalize_key(shot_area_key)
ocr_key           = normalize_key(ocr_key)
mic_key           = normalize_key(mic_key)

-- A single bad key string must not take the rest of the config down with it.
local function bind(keys, ...)
    local ok, err = pcall(hl.bind, keys, ...)
    if not ok then
        print("keybinds.lua: skipped bind '" .. tostring(keys) .. "': " .. tostring(err))
    end
end

local home = os.getenv("HOME")

bind(mainMod .. " + " .. launcher_key,      hl.dsp.exec_cmd("qs ipc call launcher apps"))
bind(mainMod .. " + " .. sidepanel_key,         hl.dsp.exec_cmd("qs ipc call sidepanel toggle"))
bind(mainMod .. " + " .. lock_key,          hl.dsp.exec_cmd("qs ipc call lock lock"))
bind(mainMod .. " + " .. power_key,         hl.dsp.exec_cmd("qs ipc call powermenu toggle"))
bind(mainMod .. " + " .. settings_key,      hl.dsp.exec_cmd("qs ipc call settings toggle"))
bind(mainMod .. " + " .. wallpapers_key,    hl.dsp.exec_cmd("qs -n -p ~/.config/quickshell/modules/wallpapers"))
bind(mainMod .. " + " .. colorpicker_key, hl.dsp.exec_cmd("qs ipc call colorpicker toggle"))
bind(mainMod .. " + " .. opacity_key,       hl.dsp.exec_cmd("qs ipc call launcher opacity"))
bind(mainMod .. " + " .. theme_key,         hl.dsp.exec_cmd("python3 " .. home .. "/.config/43pr/bin/theme.py toggle"))
bind(mainMod .. " + " .. todo_key,          hl.dsp.exec_cmd("qs ipc call todo toggle"))


bind(mainMod .. " + " .. clipboard_key, hl.dsp.exec_cmd("qs ipc call launcher clipboard"))

bind(shot_area_key, hl.dsp.exec_cmd(home .. "/.config/hypr/scripts/screenshot-area.sh"))

bind(ocr_key, hl.dsp.exec_cmd(home .. "/.config/hypr/scripts/ocr-area.sh"))

-- Custom binds created in Settings > Keybinds (state/custom_binds.lua).
-- Keys are stored as full chords (SUPER only if it was held), so mainMod is not prepended.
do
    local f = home .. "/.config/quickshell/state/custom_binds.lua"
    local fh = io.open(f, "r")
    if fh then
        fh:close()
        local ok, custom = pcall(dofile, f)
        if not ok then
            print("state/custom_binds.lua failed: " .. tostring(custom))
        elseif type(custom) == "table" then
            for _, b in ipairs(custom) do
                if b.key and b.cmd then
                    bind(normalize_key(b.key), hl.dsp.exec_cmd(b.cmd))
                end
            end
        end
    end
end

bind(mainMod .. " + " .. layout_key, hl.dsp.exec_cmd("hyprctl switchxkblayout current next"))

bind(mainMod .. " + " .. float_key, function()
    hl.dispatch(hl.dsp.window.float({ action = "toggle" }))
    local w = hl.get_active_window()
    if w ~= nil and w.floating then
        local mon = hl.get_active_monitor()
        if mon ~= nil then
            local target_w = math.floor(mon.width * 0.7)
            local target_h = math.floor(mon.height * 0.7)
            hl.dispatch(hl.dsp.window.resize({ x = target_w, y = target_h, relative = false }))
            local mon_x = mon.x or 0
            local mon_y = mon.y or 0
            local target_x = mon_x + math.floor((mon.width - target_w) / 2)
            local target_y = mon_y + math.floor((mon.height - target_h) / 2)
            hl.dispatch(hl.dsp.window.move({ x = target_x, y = target_y, relative = false }))
        end
    end
end)

bind(mainMod .. " + " .. record_key, hl.dsp.exec_cmd([==[bash -c '
PIDFILE="${XDG_RUNTIME_DIR:-/tmp}/gsr.pid"
if [ -f "$PIDFILE" ] && kill -0 "$(cat "$PIDFILE")" 2>/dev/null; then
    kill -INT "$(cat "$PIDFILE")"
    rm -f "$PIDFILE"
else
    DIR="$(xdg-user-dir VIDEOS 2>/dev/null || echo "$HOME/Videos")/Recordings"
    mkdir -p "$DIR"
    MON="$(hyprctl monitors | awk "/^Monitor/{n=\$2} /focused: yes/{print n}")"
    gpu-screen-recorder -w "${MON:-screen}" -f 60 -a default_output -o "$DIR/$(date +%Y-%m-%d_%H-%M-%S).mp4" &
    echo $! > "$PIDFILE"
fi
']==]))

local function zoomfunction(value)
    local zoomvalue = hl.get_config("cursor:zoom_factor")
    if (zoomvalue + value) > 1.5 then
        hl.config({ cursor = { zoom_factor = 1.5 } })
    elseif (zoomvalue + value) < 1.0 then
        hl.config({ cursor = { zoom_factor = 1.0 } })
    else
        hl.config({ cursor = { zoom_factor = zoomvalue + value } })
    end
end
bind(mainMod .. " + code:82", function() zoomfunction(-0.3) end, { repeating = true })
bind(mainMod .. " + code:86", function() zoomfunction(0.3) end, { repeating = true })


-- Workspace binds use keycodes (physical keys) so they work on any layout
-- (AZERTY, QWERTY, ...) and regardless of Num Lock.
-- Index 1..10 = keys 1..9, 0.
local numrow_codes = { 10, 11, 12, 13, 14, 15, 16, 17, 18, 19 }
local numpad_codes = { 87, 88, 89, 83, 84, 85, 79, 80, 81, 90 }

for i = 1, 10 do
    for _, code in ipairs({ numpad_codes[i] }) do   -- number row: my binds below
        bind(mainMod .. " + code:" .. code, hl.dsp.focus({ workspace = i }))
        bind(mainMod .. " + SHIFT + code:" .. code, hl.dsp.window.move({ workspace = i }))
    end
end

bind(mainMod .. " + SHIFT + E", hl.dsp.exit())

bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }))
bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }))

bind(mainMod .. " + SHIFT + H", hl.dsp.window.move({ direction = "left" }))
bind(mainMod .. " + SHIFT + J", hl.dsp.window.move({ direction = "down" }))
bind(mainMod .. " + SHIFT + K", hl.dsp.window.move({ direction = "up" }))
bind(mainMod .. " + SHIFT + L", hl.dsp.window.move({ direction = "right" }))

bind(mainMod .. " + CTRL + H", hl.dsp.window.resize({ x = -40, y = 0, relative = true }), { repeating = true })
bind(mainMod .. " + CTRL + L", hl.dsp.window.resize({ x = 40, y = 0, relative = true }), { repeating = true })
bind(mainMod .. " + CTRL + K", hl.dsp.window.resize({ x = 0, y = -40, relative = true }), { repeating = true })
bind(mainMod .. " + CTRL + J", hl.dsp.window.resize({ x = 0, y = 40, relative = true }), { repeating = true })


local mic_toggle_cmd = [==[sh -c '
wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle
if wpctl get-volume @DEFAULT_AUDIO_SOURCE@ | grep -q MUTED; then m=true; else m=false; fi
qs ipc call mic state "$m"
']==]

--------------------------------------------------------------------------
---- MY KEYBINDS (laptop "arch") — layered on top of the 43PR binds ----
--------------------------------------------------------------------------
-- These win every conflict: the 43PR binds above were moved off these keys.

hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
local closeWindowBind = hl.bind(mainMod .. " + C", hl.dsp.window.close())
-- closeWindowBind:set_enabled(false)
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + G", hl.dsp.exec_cmd('google-chrome-stable --profile-directory="Default"'))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd("spotify-launcher"))
-- Super+L: Quickshell lock screen (lock_key in the 43PR section above)
-- Super+R: Quickshell app launcher (launcher_key in the 43PR section above)
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))    -- dwindle only
hl.bind("Print", hl.dsp.exec_cmd("flameshot gui"))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))

-- Cycle display mode (Super + D forward, Super + Shift + D backward):
--   Laptop only -> Duplicate -> Extend -> Second screen only. Native Lua
--   functions, see the "DISPLAY TOGGLE" section in monitors.lua.
if DisplayMode then                                   -- defined in monitors.lua (laptop only)
    hl.bind(mainMod .. " + D", DisplayMode.next)
    hl.bind(mainMod .. " + SHIFT + D", DisplayMode.prev)
    hl.bind(mainMod .. " + ALT + H", DisplayMode.toggleHdr)    -- laptop panel HDR on/off
end

------------------------------------------
---- WAYBAR PER-WORKSPACE TOGGLE ---------
------------------------------------------
-- Super + B hides/shows Waybar for the FOCUSED workspace only (OLED burn-in:
-- keeps a static bar off the top of the panel). Each monitor runs its own
-- Waybar (config-<output>.jsonc), and each bar follows the workspace that is
-- visible on ITS monitor, so hiding on one screen never touches the other.
--
-- Waybar's SIGUSR1 is a blind toggle, so instead of tracking state we read
-- the real one: a hidden Waybar drops its layer surface to "bottom" (1),
-- a visible one sits on "top" (2). Robust against Waybar reloads/restarts.
-- Hidden-workspace list lives in Lua memory: a config reload clears it.
local waybarHiddenOn = {}   -- [workspace name] = true
local waybarBusy = {}       -- [pid] = true while a SIGUSR1 is in flight
local waybarTimers = {}

local function syncWaybar()
    for _, l in ipairs(hl.get_layers({ namespace = "waybar" })) do
        local ws = l.monitor and l.monitor.active_workspace
        if ws and not waybarBusy[l.pid] then
            local want  = not (ws.name and waybarHiddenOn[ws.name])
            local shown = l.layer >= 2
            if shown ~= want then
                local pid = l.pid
                waybarBusy[pid] = true
                hl.exec_cmd("kill -USR1 " .. pid)
                -- Give Waybar a moment to apply, then re-check (fast switching).
                waybarTimers[pid] = hl.timer(function()
                    waybarBusy[pid] = nil
                    syncWaybar()
                end, { timeout = 250, type = "oneshot" })
            end
        end
    end
end

local function toggleWaybarHere()
    local ws = hl.get_active_workspace()
    if not ws or not ws.name then return end
    waybarHiddenOn[ws.name] = (not waybarHiddenOn[ws.name]) or nil
    syncWaybar()
end

hl.on("workspace.active", syncWaybar)
hl.on("monitor.focused", syncWaybar)
hl.on("layer.opened", syncWaybar)   -- Waybar (re)started after a reload
syncWaybar()                        -- config (re)load: show bars that should be visible
hl.bind(mainMod .. " + B", toggleWaybarHere)



hl.bind(mainMod .. " + T", hl.dsp.exec_cmd("claude-desktop --password-store=gnome-libsecret"))
hl.bind(mainMod .. " + SHIFT + T", hl.dsp.exec_cmd('google-chrome-stable --profile-directory="Default" --app=https://claude.ai/new'))

--Chrome keybinds
hl.bind(mainMod .. " + ALT + 1", hl.dsp.exec_cmd('google-chrome-stable --profile-directory="Profile 1" --app=https://claude.ai'))
hl.bind(mainMod .. " + ALT + 2", hl.dsp.exec_cmd('google-chrome-stable --profile-directory="Profile 2" --app=https://claude.ai'))
hl.bind(mainMod .. " + ALT + 3", hl.dsp.exec_cmd('google-chrome-stable --profile-directory="Profile 10" --app=https://claude.ai'))
hl.bind(mainMod .. " + ALT + 4", hl.dsp.exec_cmd('google-chrome-stable --profile-directory="Profile 8" --app=https://claude.ai'))
hl.bind(mainMod .. " + ALT + 5", hl.dsp.exec_cmd('google-chrome-stable --profile-directory="Profile 7" --app=https://claude.ai'))
--hl.bind(mainMod .. " + ALT + 6", hl.dsp.exec_cmd('google-chrome-stable --profile-directory="Profile 6" --app=https://claude.ai'))

--cbackup
--hl.bind(mainMod .. " + ALT + 7", hl.dsp.exec_cmd('google-chrome-stable --profile-directory="Profile " --app=https://claude.ai'))
hl.bind(mainMod .. " + ALT + 8", hl.dsp.exec_cmd('google-chrome-stable --profile-directory="Profile 9" --app=https://claude.ai')) --x
hl.bind(mainMod .. " + ALT + 9", hl.dsp.exec_cmd('google-chrome-stable --profile-directory="Profile 11" --app=https://claude.ai'))
hl.bind(mainMod .. " + ALT + 0", hl.dsp.exec_cmd('google-chrome-stable --profile-directory="Profile 4" --app=https://claude.ai')) --w

hl.bind(mainMod .. " + A", hl.dsp.exec_cmd("hyprlauncher"))   -- Super+R is the Quickshell launcher


-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,             hl.dsp.focus({ workspace = i}))
    hl.bind(mainMod .. " + SHIFT + " .. key,     hl.dsp.window.move({ workspace = i }))
end

-- Example special workspace (scratchpad)
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Move the active window to the next/previous workspace with mainMod + SHIFT + scroll.
-- Works anywhere, including while the pointer is over Waybar (Hyprland handles the bind first).
hl.bind(mainMod .. " + SHIFT + mouse_down", hl.dsp.window.move({ workspace = "e+1" }))
hl.bind(mainMod .. " + SHIFT + mouse_up",   hl.dsp.window.move({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd("brightnessctl -d intel_backlight set 5%+"),                  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd("brightnessctl -d intel_backlight set 5%-"),                  { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })

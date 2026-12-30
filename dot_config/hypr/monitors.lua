-- ~/.config/hypr/monitors.lua  (rendered by chezmoi; replaces 43PR's universal monitors.lua)
-- MY monitor setup, layered on top of the 43PR base.
-- Laptop "arch": eDP-1 + HDMI-A-1 profiles and the Super+D display-mode cycle.
-- Lab box: plain monitors from [data.lab] in chezmoi.toml.

------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
-- Monitor profiles. These tables are the ONE source of truth: they are
-- applied at startup below and re-applied at runtime by the Super+D
-- display toggle and the hotplug safety handlers.
-- NOTE: `disabled = false` must be explicit. At runtime, re-applying a
-- profile to an output that was previously disabled only re-enables it if
-- the field is present; omitting it leaves the output disabled.
-- Laptop refresh rate follows the charger: 240 Hz plugged in, 60 Hz on battery.
-- scripts/power-refresh.sh calls DisplayMode.syncPower() when that changes.
local function laptopMode(online)
    if online == nil then
        local f = io.open("/sys/class/power_supply/ADP0/online", "r")
        if f then
            online = f:read("*l") ~= "0"
            f:close()
        else
            online = true
        end
    end
    return online and "2560x1600@240" or "2560x1600@60"
end

local laptopProfile = {
    output   = "eDP-1",
    mode     = laptopMode(),
    position = "0x0",
    scale    = "1.6",
    disabled = false,
    -- SDR by default; toggleHdr() below switches these (Super+Alt+H).
    cm       = "srgb",
    bitdepth = 8,
    sdr_max_luminance = 80,
}

-- External ViewSonic on HDMI (wired to the Nvidia dGPU), placed right of the laptop.
-- If it is unplugged this rule is simply ignored and the laptop works as normal.
local externalProfile = {
    output   = "HDMI-A-1",
    mode     = "1920x1080@100",
    position = "1600x0",
    scale    = "1",
    mirror   = "",      -- explicit: clears Duplicate mode (omitting it keeps the mirror)
    disabled = false,
}

-- Same screen, parked at 0x0 for the "external only" mode so there is no
-- dead space (and no mouse void) where the laptop panel used to be.
local externalOnlyProfile = {
    output   = "HDMI-A-1",
    mode     = "1920x1080@100",
    position = "0x0",
    scale    = "1",
    mirror   = "",
    disabled = false,
}

-- "Duplicate" mode: HDMI shows a copy of the laptop panel.
local duplicateProfile = {
    output   = "HDMI-A-1",
    mode     = "1920x1080@100",
    position = "auto",
    scale    = "1",
    mirror   = "eDP-1",
    disabled = false,
}

hl.monitor(laptopProfile)
hl.monitor(externalProfile)

-- Fallback for any other monitor you plug in (e.g. a different port or a projector).
-- This does NOT re-enable eDP-1 while it is disabled by the toggle (verified),
-- so it is safe to keep as-is.
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})

-- Workspace placement:
-- Laptop (eDP-1): 1, 5, 7, 9.  External (HDMI-A-1): 2, 3, 4, 6, 8, 10, 11, 12, 13, 14, 15.
-- Laptop-only mode uses 1..10 on eDP-1; any mode with the external monitor uses 1..15.
-- The rules are NOT static: they are (re)issued by applyWorkspaceRules() below
-- every time the monitor layout changes (startup, Super+D toggle, hotplug), so
-- all workspaces follow the active screen. See the "WORKSPACE RULES (DYNAMIC)"
-- section inside the display toggle block for the implementation.


------------------------------
---- DISPLAY TOGGLE (D) ------
------------------------------

-- Super+D cycles display modes like Windows' Win+P list:
--   Laptop only -> Duplicate -> Extend -> Second screen only -> Laptop only ...
-- Super+Shift+D cycles the other way. With no external monitor connected it
-- just makes sure the laptop panel is on.
-- The current mode is detected from the REAL monitor list (hl.get_monitors),
-- never from a state file. Disabled and mirrored outputs are absent from the
-- default list; hl.get_monitors({ all = true }) still shows them.
--
-- NOTE: never call `hyprctl` synchronously from these callbacks (io.popen /
-- os.execute deadlock waiting for Hyprland's own IPC). Everything here uses
-- the native hl API; hl.exec_cmd spawns processes asynchronously.

local function findActiveMonitor(name)
    for _, m in ipairs(hl.get_monitors()) do
        if m.name == name then
            return m
        end
    end
    return nil
end

-- Derive the display mode from the REAL monitor list (hl.get_monitors).
-- Defined before applyWorkspaceRules / cycleDisplays so Lua ordering is valid.
-- Like findActiveMonitor, but also sees disabled / mirrored (still connected) outputs.
local function findConnectedMonitor(name)
    for _, m in ipairs(hl.get_monitors({ all = true })) do
        if m.name == name then
            return m
        end
    end
    return nil
end

local function currentDisplayMode()
    local laptop   = findActiveMonitor("eDP-1")
    local external = findActiveMonitor("HDMI-A-1")
    if laptop and external then return "extended" end
    if external then return "external_only" end
    local hdmi = findConnectedMonitor("HDMI-A-1")
    if laptop and hdmi and hdmi.enabled and hdmi.is_mirror then return "duplicate" end
    return "laptop_only"
end

------------------------------------------
---- WORKSPACE RULES (DYNAMIC) -----------
------------------------------------------
-- (Re)issue workspace rules 1..10 or 1..15 depending on mode for the given mode and
-- relocate any already-existing workspaces that ended up on the wrong monitor.
--   mode: "extended" | "external_only" | "laptop_only"
--
-- persistent = true keeps empty workspaces alive on their monitor, which is
-- what makes Waybar show all 10 or 15 depending on mode buttons on the right bar (Waybar 0.16 honors
-- Hyprland's persistent workspace rules via the workspacerules IPC).
--
-- Verified against Hyprland 0.57.2: hl.workspace_rule accepts `persistent`,
-- re-calling it at runtime overrides the earlier monitor binding, and
-- hl.dsp.workspace.move({ workspace, monitor }) relocates a workspace with
-- all of its windows (nothing is closed or lost).

-- Workspace counts: 10 on the laptop alone, 15 whenever the external monitor is present.
local LAPTOP_WS_COUNT   = 10
local EXTERNAL_WS_COUNT = 15

local function workspaceCountForMode(mode)
    if mode == "laptop_only" then
        return LAPTOP_WS_COUNT
    end
    return EXTERNAL_WS_COUNT
end

local EXTENDED_LAPTOP_WS  = { [1] = true, [5] = true, [7] = true, [9] = true }

local function targetMonitorForWorkspace(i, mode)
    if mode == "external_only" then
        return "HDMI-A-1"
    elseif mode == "laptop_only" then
        return "eDP-1"
    end
    -- extended: today's split.
    return EXTENDED_LAPTOP_WS[i] and "eDP-1" or "HDMI-A-1"
end

local function applyWorkspaceRules(mode)
    -- Duplicate: HDMI only mirrors, so every workspace lives on the laptop.
    if mode == "duplicate" then mode = "laptop_only" end
    local count = workspaceCountForMode(mode)

    -- Active workspaces for this mode: persistent, bound to their target monitor.
    for i = 1, count do
        local mon = targetMonitorForWorkspace(i, mode)
        local isDefault
        if mode == "extended" then
            isDefault = (i == 1 and mon == "eDP-1") or (i == 2 and mon == "HDMI-A-1")
        else
            isDefault = (i == 1)
        end
        hl.workspace_rule({
            workspace  = tostring(i),
            monitor    = mon,
            default    = isDefault,
            persistent = true,
        })
    end

    -- Workspaces beyond this mode's count (11..15 in laptop_only): stop keeping
    -- them alive. Bind them to the laptop panel so that if they still hold
    -- windows, those windows live on the laptop and the workspace disappears
    -- from Waybar once it is empty.
    for i = count + 1, EXTERNAL_WS_COUNT do
        hl.workspace_rule({
            workspace  = tostring(i),
            monitor    = "eDP-1",
            default    = false,
            persistent = false,
        })
    end

    -- Relocate already-existing workspaces (now 1..15, was 1..10) that are on the
    -- wrong monitor. Special workspaces have id nil / negative, so skip them.
    for _, ws in ipairs(hl.get_workspaces()) do
        if ws.id and ws.id >= 1 and ws.id <= EXTERNAL_WS_COUNT then
            local want = targetMonitorForWorkspace(ws.id, mode)
            if ws.monitor and ws.monitor.name ~= want then
                hl.dispatch(hl.dsp.workspace.move({ workspace = tostring(ws.id), monitor = want }))
            end
        end
    end
end

local function notifyDisplay(msg)
    -- Delayed on purpose: dunst crashes ("pool size is invalid") if it draws
    -- while outputs are still being reconfigured. Spawned asynchronously.
    hl.exec_cmd("sleep 1.2; notify-send -t 2500 'Display' '" .. msg .. "'")
end

-- Windows Win+P order.
local DISPLAY_MODES = { "laptop_only", "duplicate", "extended", "external_only" }
local DISPLAY_LABELS = {
    laptop_only   = "Laptop screen only",
    duplicate     = "Duplicate",
    extended      = "Extend",
    external_only = "Second screen only",
}

-- The mode Super+D last asked for. Hotplug events only ever push the screens
-- TOWARD this mode, never away from it. (The old monitor.added handler forced
-- the extended profile back on mid-switch, which undid "Laptop only".)
-- A config reload re-applies the extended profiles at the top of this file,
-- so it starts as "extended".
local wantedMode = "extended"

-- While a switch is settling, monitor events are ignored; a timer finishes up.
local displaySwitching = false
local displayTimer = nil
local displayRemirrorTimer = nil

-- Every branch turns the target screen ON before turning the other one
-- off, so no step can leave zero screens.
local function applyMonitorsFor(mode)
    -- Leaving Duplicate: un-mirroring in place leaves HDMI invisible to apps
    -- (no wl_output: no wallpaper/Waybar, grim/flameshot can't find it).
    -- Turn it fully off first, then bring it up fresh a moment later.
    local hdmi = findConnectedMonitor("HDMI-A-1")
    if hdmi and hdmi.is_mirror and (mode == "extended" or mode == "external_only") then
        hl.monitor({ output = "HDMI-A-1", disabled = true })
        displayRemirrorTimer = hl.timer(function()
            if mode == "extended" then
                hl.monitor(laptopProfile)
                hl.monitor(externalProfile)
            else
                hl.monitor(externalOnlyProfile)
                hl.monitor({ output = "eDP-1", disabled = true })
            end
        end, { timeout = 800, type = "oneshot" })
        return
    end

    if mode == "laptop_only" then
        hl.monitor(laptopProfile)
        hl.monitor({ output = "HDMI-A-1", disabled = true })
    elseif mode == "duplicate" then
        hl.monitor(laptopProfile)
        hl.monitor(duplicateProfile)
    elseif mode == "extended" then
        hl.monitor(laptopProfile)
        hl.monitor(externalProfile)
    elseif mode == "external_only" then
        hl.monitor(externalOnlyProfile)
        hl.monitor({ output = "eDP-1", disabled = true })
    end
end

-- Runs once the screens have settled: whatever they ended up as is the truth
-- (so a mode the hardware refuses can never cause a retry loop).
local function finishDisplayChange()
    local mode = currentDisplayMode()
    if findConnectedMonitor("HDMI-A-1") then
        wantedMode = mode
    end
    applyWorkspaceRules(mode)
    -- Nudge Waybar to re-read its config/rules after the layout change
    -- (SIGUSR2 = full reload; asynchronous, never blocks the compositor).
    hl.exec_cmd("pkill -SIGUSR2 waybar")
    -- Re-draw the awww wallpaper on screens that were just (re)enabled.
    hl.exec_cmd("~/.config/hypr/scripts/wallpaper-restore.sh")
end

local function settleDisplays()
    displaySwitching = true
    displayTimer = hl.timer(function()
        displaySwitching = false
        finishDisplayChange()
    end, { timeout = 2500, type = "oneshot" })  -- > the 800 ms un-mirror step
end

local function setDisplayMode(mode)
    wantedMode = mode
    applyMonitorsFor(mode)
    applyWorkspaceRules(mode)        -- move workspaces right away...
    notifyDisplay(DISPLAY_LABELS[mode])
    settleDisplays()                 -- ...and tidy up once screens settle
end

local function cycleDisplays(step)
    if displaySwitching then return end   -- ignore key repeat mid-switch
    if not findConnectedMonitor("HDMI-A-1") then
        -- Nothing to switch to: make sure the laptop panel is on.
        hl.monitor(laptopProfile)
        applyWorkspaceRules("laptop_only")
        notifyDisplay("External monitor not connected - laptop only")
        return
    end
    local current = currentDisplayMode()
    local idx = 1
    for i, m in ipairs(DISPLAY_MODES) do
        if m == current then idx = i end
    end
    local nextIdx = ((idx - 1 + step) % #DISPLAY_MODES) + 1
    setDisplayMode(DISPLAY_MODES[nextIdx])
end

local function nextDisplayMode() cycleDisplays(1) end
local function prevDisplayMode() cycleDisplays(-1) end

-- Hotplug (cable in / out). Our own Super+D switches are ignored here while
-- they settle; this only handles changes that came from the hardware.
local function onMonitorChange()
    if displaySwitching then return end

    if not findConnectedMonitor("HDMI-A-1") then
        -- External unplugged: the laptop panel must be on, 10 workspaces.
        local laptopWasOff = not findActiveMonitor("eDP-1")
        if laptopWasOff then
            hl.monitor(laptopProfile)
        end
        -- "Second screen only" can't survive an unplug: extend when it returns.
        if wantedMode == "external_only" then
            wantedMode = "extended"
        end
        applyWorkspaceRules("laptop_only")
        hl.exec_cmd("pkill -SIGUSR2 waybar")
        if laptopWasOff then
            notifyDisplay("External monitor unplugged - laptop screen restored")
        end
        return
    end

    -- External present: steer the screens to the wanted mode if they differ
    -- (e.g. replugged after "Second screen only" left it parked at 0x0).
    if currentDisplayMode() ~= wantedMode then
        applyMonitorsFor(wantedMode)
        settleDisplays()
    else
        applyWorkspaceRules(wantedMode)
        hl.exec_cmd("pkill -SIGUSR2 waybar")
        hl.exec_cmd("~/.config/hypr/scripts/wallpaper-restore.sh")
    end
end

hl.on("monitor.removed", onMonitorChange)
hl.on("monitor.added", onMonitorChange)

-- Startup: apply the workspace rule set that matches the CURRENT reality
-- (e.g. the session may come back up in external-only mode). applyWorkspaceRules
-- and currentDisplayMode are defined above, so ordering is valid in Lua.
applyWorkspaceRules(currentDisplayMode())

-- Re-read the charger state and update the laptop's refresh rate. The shared
-- profile is updated too, so Super+D and hotplug keep the right rate. If the
-- panel is off (or being turned off), it stays off and gets the rate later.
-- `online` (true/false) overrides the charger state, for testing.
local function syncPower(online)
    laptopProfile.mode = laptopMode(online)
    if displaySwitching and wantedMode == "external_only" then return end
    -- Already at the right rate: do nothing, so an unlock never blinks the screen.
    local laptop = findActiveMonitor("eDP-1")
    local want = tonumber(laptopProfile.mode:match("@(%d+)"))
    if laptop and math.abs((laptop.refresh_rate or 0) - want) > 1 then
        hl.monitor(laptopProfile)
    end
end

-- Laptop panel HDR on/off. Always starts off (also after a config reload).
-- The shared profile is updated, so Super+D and charger changes keep the choice.
local function toggleHdr()
    if displaySwitching then return end
    if not findActiveMonitor("eDP-1") then
        notifyDisplay("Laptop screen is off - HDR not changed")
        return
    end
    local on = laptopProfile.cm ~= "hdr"
    laptopProfile.cm = on and "hdr" or "srgb"
    laptopProfile.bitdepth = on and 10 or 8
    laptopProfile.sdr_max_luminance = on and 200 or 80  -- normal content is dim in HDR at 80
    hl.monitor(laptopProfile)
    notifyDisplay(on and "HDR on" or "HDR off")
end

-- next/prev: keybinds.lua (Super+D / Super+Shift+D). syncPower: power-refresh.sh.
-- toggleHdr: keybinds.lua (Super+Alt+H).
DisplayMode = { next = nextDisplayMode, prev = prevDisplayMode, syncPower = syncPower, toggleHdr = toggleHdr }

-- ~/.config/hypr/look.lua
---- LOOK AND FEEL ----
local colors = { active = "rgba(FFFFFFFF)", inactive = "rgba(33333366)" }
local ok, c = pcall(dofile, os.getenv("HOME") .. "/.config/hypr/colors.lua")
if ok and type(c) == "table" then colors = c end

-- Local change: re-read colors.lua and re-colour the borders live.
-- theme.py calls this (hyprctl eval "ThemeBorders()") after every theme switch.
function ThemeBorders()
    local okc, cc = pcall(dofile, os.getenv("HOME") .. "/.config/hypr/colors.lua")
    if not (okc and type(cc) == "table") then return end
    hl.config({ general = { col = { active_border = cc.active, inactive_border = cc.inactive } } })
end

hl.config({ render = { expand_undersized_textures = false}})
-- Local change: stop display modesets (black screen) when a video goes fullscreen.
-- cm_auto_hdr = 0 also means fullscreen HDR content no longer switches the panel to HDR.
hl.config({ render = { send_content_type = false, cm_auto_hdr = 0 } })
hl.config({
    general = {
        gaps_in = 4,
        gaps_out = {
            top = 11,
            right = 8,
            bottom = 11,
            left = 8,
        },
        border_size = 1,
        col = {
            active_border   = colors.active,
            inactive_border = colors.inactive,
        },
        resize_on_border = true,
        allow_tearing = false,
        layout = "dwindle",
    },
    decoration = {
        rounding = 8,
        blur = {
            enabled = true,
            size = 5,
            passes = 1,
            vibrancy = 0.2,
        },
        shadow = {
            enabled = true,
            range = 4,
            render_power = 3,
        },
    },
    animations = {
        enabled = true,
    },
})

-- Local change: my animations (sideways workspace slides) instead of 43PR's.
require("animations")


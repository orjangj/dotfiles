local s = require("conf.settings")
local mod = s.mod

-- Dispatchers by binding, written as scripts/keybindings.sh prints it
-- ("SUPER+SHIFT+B"). The script runs the chosen bind with
--   hyprctl dispatch 'require("conf.keybindings").dispatchers["SUPER+SHIFT+B"]'
-- Mouse binds (drag, resize) are left out: they need a held button.
local dispatchers = {}

local function binding_name(keys)
    local mods, key = {}, nil
    for part in keys:gmatch("[^+%s]+") do
        part = part:upper()
        if part == "SUPER" or part == "SHIFT" or part == "CTRL" or part == "ALT" then
            mods[part] = true
        else
            key = part
        end
    end
    local name = ""
    for _, modifier in ipairs({ "SUPER", "SHIFT", "CTRL", "ALT" }) do
        if mods[modifier] then
            name = name .. modifier .. "+"
        end
    end
    return name .. key
end

local function bind(keys, dispatcher, description, opts)
    opts = opts or {}
    opts.description = description
    hl.bind(keys, dispatcher, opts)
    if not opts.mouse then
        dispatchers[binding_name(keys)] = dispatcher
    end
end

local exec = hl.dsp.exec_cmd

bind(mod .. " + B", exec(s.browser), "Browser")
bind(mod .. " + D", exec(s.menu), "App launcher")
bind(mod .. " + E", exec(s.workspace), "Dev workspace (project picker)")
bind(mod .. " + F", exec(s.filemngr), "File manager")
bind(mod .. " + H", hl.dsp.layout("mfact -0.05"), "Shrink master area", { repeating = true })
bind(mod .. " + J", hl.dsp.window.cycle_next({ next = false }), "Focus previous window")
bind(mod .. " + K", hl.dsp.window.cycle_next(), "Focus next window")
bind(mod .. " + L", hl.dsp.layout("mfact +0.05"), "Grow master area", { repeating = true })
bind(mod .. " + M", hl.dsp.window.fullscreen({ mode = "maximized" }), "Maximize window")
bind(mod .. " + N", exec(s.notifications), "Notification panel")
bind(mod .. " + Q", exec(s.screenlock), "Lock screen")
bind(mod .. " + S", exec(s.keybindings), "Show keybindings")
bind(mod .. " + T", exec(s.tools_menu), "Tools menu")
bind(mod .. " + V", hl.dsp.window.float({ action = "toggle" }), "Toggle floating")
bind(mod .. " + RETURN", exec(s.terminal), "Terminal")
bind(mod .. " + TAB", hl.dsp.focus({ workspace = "previous" }), "Previous workspace")

bind(mod .. " + SHIFT + B", exec(s.statusbar_toggle), "Toggle status bar")
bind(mod .. " + SHIFT + C", hl.dsp.window.close(), "Close window")
bind(mod .. " + SHIFT + V", exec(s.clipboard), "Clipboard history")

bind("Print", exec(s.screenshot .. " output"), "Screenshot (monitor)")
bind("SHIFT + Print", exec(s.screenshot .. " region"), "Screenshot (region)")
bind("CTRL + Print", exec(s.screenshot .. " window"), "Screenshot (window)")
bind(mod .. " + SHIFT + Q", exec(s.power_menu), "Power menu")
bind(mod .. " + SHIFT + RETURN", hl.dsp.layout("swapwithmaster"), "Swap with master")

for i = 1, 10 do
    local key = i % 10 -- workspace 10 is on key 0
    bind(mod .. " + " .. key, hl.dsp.focus({ workspace = i }), "Workspace " .. i)
    bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }), "Move to workspace " .. i)
end

bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }), "Next workspace")
bind(mod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }), "Previous workspace")
bind(mod .. " + mouse:272", hl.dsp.window.drag(), "Move window", { mouse = true })
bind(mod .. " + mouse:273", hl.dsp.window.resize(), "Resize window", { mouse = true })

bind("XF86AudioRaiseVolume", exec("pactl set-sink-volume @DEFAULT_SINK@ +5%"), "Volume up", { repeating = true })
bind("XF86AudioLowerVolume", exec("pactl set-sink-volume @DEFAULT_SINK@ -5%"), "Volume down", { repeating = true })
bind(
    mod .. " + XF86AudioRaiseVolume",
    exec("pactl set-source-volume @DEFAULT_SOURCE@ +5%"),
    "Mic volume up",
    { repeating = true }
)
bind(
    mod .. " + XF86AudioLowerVolume",
    exec("pactl set-source-volume @DEFAULT_SOURCE@ -5%"),
    "Mic volume down",
    { repeating = true }
)
bind("XF86AudioMute", exec("pactl set-sink-mute @DEFAULT_SINK@ toggle"), "Mute")
bind("XF86AudioMicMute", exec("pactl set-source-mute @DEFAULT_SOURCE@ toggle"), "Mute mic")
bind(
    "XF86MonBrightnessDown",
    exec("~/.config/hypr/scripts/brightness.sh down"),
    "Brightness down",
    { repeating = true }
)
bind("XF86MonBrightnessUp", exec("~/.config/hypr/scripts/brightness.sh up"), "Brightness up", { repeating = true })

return { dispatchers = dispatchers }

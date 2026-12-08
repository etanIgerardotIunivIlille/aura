-- SPDX-FileCopyrightText: © 2026 Etan Gerardot
-- SPDX-License-Identifier: GPL-3.0-or-later

hl.config({
    decoration = {
        rounding = 14,

        blur = {
            enabled = true,

            size   = 6,
            passes = 2,

            new_optimizations = true,
            xray    = false,
            noise   = 0.015,
            contrast   = 1.15,
            brightness = 1.08,
            vibrancy   = 0.35,
            vibrancy_darkness = 0.15,
            popups  = true,
        },

        shadow = {
            enabled = true,
            range = 30,
            render_power = 3,
            color = "rgba(00000055)",
        },
    },
})

for _, ns in ipairs({ "bar", "dock", "launcher", "control", "fps" }) do
    pcall(function()
        hl.layer_rule({
            match = { namespace = "^(quickshell:" .. ns .. ")$" },
            blur = true,
            ignore_alpha = 0.2,
        })
    end)
end

hl.curve("pop",   { type = "bezier", points = { {0.34, 1.52}, {0.64, 1} } })
hl.curve("glide", { type = "bezier", points = { {0.22, 1.00}, {0.36, 1} } })
hl.curve("soft",  { type = "bezier", points = { {0.33, 0.00}, {0.20, 1} } })

hl.config({ animations = { enabled = true } })

hl.animation({ leaf = "windows",     enabled = true, speed = 4, bezier = "pop",   style = "popin 86%" })
hl.animation({ leaf = "windowsIn",   enabled = true, speed = 4, bezier = "pop",   style = "popin 86%" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 3, bezier = "soft",  style = "popin 94%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 4, bezier = "glide" })
hl.animation({ leaf = "border",      enabled = true, speed = 8, bezier = "glide" })
hl.animation({ leaf = "fade",        enabled = true, speed = 3, bezier = "soft" })
hl.animation({ leaf = "workspaces",  enabled = true, speed = 5, bezier = "glide", style = "slidefade 12%" })
hl.animation({ leaf = "layers",      enabled = true, speed = 3, bezier = "pop",   style = "popin 92%" })
hl.animation({ leaf = "layersOut",   enabled = true, speed = 3, bezier = "soft",  style = "popin 95%" })

hl.config({
    general = {
        gaps_in = 5,
        gaps_out = 12,
        border_size = 2,
    },

    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
    },

    debug = {
        vfr = true,
    },

    input = {
        kb_layout = "fr",
        follow_mouse = 1,
    },
})

local game_mode = false

hl.bind("SUPER + G", function()
    game_mode = not game_mode

    if game_mode then
        hl.config({
            animations = { enabled = false },
            decoration = {
                rounding = 4,
                blur   = { enabled = false },
                shadow = { enabled = false },
            },
            general = { gaps_in = 2, gaps_out = 4 },
        })
    else
        hl.dispatch(hl.dsp.reload_config())
    end
end)

pcall(function()
    hl.window_rule({ match = { fullscreen = true }, no_blur = true })
    hl.window_rule({ match = { fullscreen = true }, no_shadow = true })
end)

local AURA_PATH = os.getenv("HOME") .. "/.config/quickshell/aura-shell"
local AURA_START = AURA_PATH .. "/start.sh"

pcall(function()
    hl.dispatch(hl.dsp.exec_cmd(AURA_START))
end)

pcall(function()
    hl.bind("SUPER + R", hl.dsp.exec_cmd(AURA_START .. " --restart"))
end)

local function globalBind(keys, name)

    pcall(function() hl.unbind(keys) end)
    pcall(function() hl.bind(keys, hl.dsp.global("aura:" .. name)) end)
end

globalBind("SUPER + SPACE", "launcher")
globalBind("SUPER + space", "launcher")
globalBind("SUPER + C",     "control")
globalBind("SUPER + SHIFT + G", "game")
globalBind("SUPER + H",     "minimize")
globalBind("SUPER + D",     "desktop")
globalBind("SUPER + K",     "keys")
globalBind("SUPER + Tab",   "overview")
globalBind("SUPER + SHIFT + V", "clipboard")
globalBind("SUPER + W",     "network")
globalBind("SUPER + B",     "night")
globalBind("SUPER + M",     "mic")

globalBind("SUPER + Escape",        "power")
globalBind("SUPER + N",             "notes")
globalBind("SUPER + SHIFT + P",     "procs")
globalBind("SUPER + CTRL + E",      "emoji")
globalBind("SUPER + SHIFT + M",     "weather")
globalBind("SUPER + SHIFT + R",     "record")
globalBind("SUPER + SHIFT + K",     "colorpick")
globalBind("SUPER + O",             "opacityup")
globalBind("SUPER + SHIFT + O",     "opacitydown")
globalBind("SUPER + CTRL + T",      "ontop")
globalBind("SUPER + CTRL + P",      "present")
globalBind("SUPER + L",             "lock")

globalBind("SUPER + SHIFT + N",     "notifs")
globalBind("SUPER + CTRL + D",      "dnd")
globalBind("SUPER + A",             "audio")
globalBind("SUPER + ALT + left",    "snapleft")
globalBind("SUPER + ALT + right",   "snapright")
globalBind("SUPER + ALT + up",      "snaptop")
globalBind("SUPER + ALT + down",    "snapbottom")

globalBind("SUPER + SHIFT + D",     "delayshot")
globalBind("SUPER + CTRL + L",      "lite")
globalBind("SUPER + I",             "settings")

local TERM = "foot"

local function bind(keys, make)
    pcall(function() hl.bind(keys, make()) end)
end

bind("SUPER + Return",    function() return hl.dsp.exec_cmd(TERM) end)
bind("SUPER + T",         function() return hl.dsp.exec_cmd(TERM) end)
bind("SUPER + E",         function() return hl.dsp.exec_cmd("nautilus || thunar || nemo") end)
bind("SUPER + SHIFT + B", function() return hl.dsp.exec_cmd("firefox") end)
bind("SUPER + Q",         function() return hl.dsp.window.close() end)
bind("ALT + Tab",         function() return hl.dsp.window.cycle_next() end)
bind("SUPER + up",        function() return hl.dsp.window.fullscreen() end)
bind("SUPER + SHIFT + C", function() return hl.dsp.window.center() end)
bind("SUPER + P",         function() return hl.dsp.window.pin() end)

local function dispatchBind(keys, command)
    pcall(function()
        hl.bind(keys, hl.dsp.exec_cmd("hyprctl dispatch " .. command))
    end)
end

dispatchBind("SUPER + CTRL + right", "resizeactive 40 0")
dispatchBind("SUPER + CTRL + left",  "resizeactive -40 0")
dispatchBind("SUPER + CTRL + down",  "resizeactive 0 40")
dispatchBind("SUPER + CTRL + up",    "resizeactive 0 -40")
bind("SUPER + F",         function() return hl.dsp.window.fullscreen() end)
bind("SUPER + V",         function() return hl.dsp.window.float() end)

local SHOT = AURA_PATH .. "/screenshot.sh"
bind("SUPER + SHIFT + S", function() return hl.dsp.exec_cmd(SHOT .. " --zone")   end)
bind("SUPER + SHIFT + W", function() return hl.dsp.exec_cmd(SHOT .. " --window") end)
bind("Print",             function() return hl.dsp.exec_cmd(SHOT .. " --full")   end)

bind("SUPER + SHIFT + T", function() return hl.dsp.exec_cmd("foot -e btop") end)
bind("SUPER + SHIFT + E", function() return hl.dsp.exec_cmd("foot -e ranger || foot -e yazi") end)
bind("SUPER + SHIFT + A", function() return hl.dsp.exec_cmd("pavucontrol") end)
bind("SUPER + SHIFT + I", function() return hl.dsp.exec_cmd("nm-connection-editor") end)
bind("SUPER + COMMA",     function() return hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%-") end)
bind("SUPER + PERIOD",    function() return hl.dsp.exec_cmd("wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 2%+") end)
bind("SUPER + SHIFT + Z", function() return hl.dsp.window.pseudo() end)
bind("SUPER + SHIFT + X", function() return hl.dsp.window.swap({ direction = "right" }) end)
bind("SUPER + SHIFT + Y", function() return hl.dsp.window.bring_to_top() end)
bind("SUPER + SHIFT + Return", function()
    return hl.dsp.exec_cmd("foot") end)
bind("SUPER + CTRL + R",  function() return hl.dsp.reload_config() end)
bind("SUPER + SHIFT + Q", function() return hl.dsp.window.close() end)

bind("XF86AudioRaiseVolume",  function()
    return hl.dsp.exec_cmd("wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+") end)
bind("XF86AudioLowerVolume",  function()
    return hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-") end)
bind("XF86AudioMute",         function()
    return hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle") end)
bind("XF86AudioMicMute",      function()
    return hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle") end)
bind("XF86MonBrightnessUp",   function()
    return hl.dsp.exec_cmd("brightnessctl set 5%+") end)
bind("XF86MonBrightnessDown", function()
    return hl.dsp.exec_cmd("brightnessctl set 5%-") end)
bind("XF86AudioPlay",         function() return hl.dsp.exec_cmd("playerctl play-pause") end)
bind("XF86AudioNext",         function() return hl.dsp.exec_cmd("playerctl next") end)
bind("XF86AudioPrev",         function() return hl.dsp.exec_cmd("playerctl previous") end)

bind("SUPER + left",  function() return hl.dsp.focus({ direction = "l" }) end)
bind("SUPER + right", function() return hl.dsp.focus({ direction = "r" }) end)
bind("SUPER + down",  function() return hl.dsp.focus({ direction = "d" }) end)

bind("SUPER + SHIFT + left",  function() return hl.dsp.window.move({ direction = "left" }) end)
bind("SUPER + SHIFT + right", function() return hl.dsp.window.move({ direction = "right" }) end)
bind("SUPER + SHIFT + up",    function() return hl.dsp.window.move({ direction = "up" }) end)
bind("SUPER + SHIFT + down",  function() return hl.dsp.window.move({ direction = "down" }) end)

function AuraUnbind(keys)
    pcall(function() hl.unbind(keys) end)
end

function AuraBind(keys, dispatcher)
    AuraUnbind(keys)
    pcall(function() hl.bind(keys, dispatcher) end)
end

pcall(function() require("aura-perso") end)

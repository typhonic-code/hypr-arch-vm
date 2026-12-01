local active = {colors = {"rgba(90ceaaff)", "rgba(ecd3a0ff)"}, angle = 45}
local inactive = {colors = {"rgba(1e8b50d9)", "rgba(50b050d9)"}, angle = 45}

hl.config({
    general = {
        gaps_in = 3, gaps_out = 8, border_size = 2, resize_on_border = true,
        layout = "dwindle",
        col = {active_border = active, inactive_border = inactive},
    },
    group = {
        col = {
            border_active = active, border_inactive = inactive,
            border_locked_active = active, border_locked_inactive = inactive,
        },
    },
    decoration = {
        rounding = 3,
        shadow = {enabled = false},
        blur = {enabled = true, size = 4, passes = 2, ignore_opacity = true},
    },
})

-- nwg-displays saves these per machine, alongside this config.
local config_home = os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")
local hypr_dir = config_home .. "/hypr/"
for _, filename in ipairs({"monitors.lua", "workspaces.lua"}) do
    local path = hypr_dir .. filename
    local file = io.open(path, "r")
    if file then
        file:close()
        dofile(path)
    end
end

hl.layer_rule({name = "retro-waybar-blur", match = {namespace = "waybar"}, blur = true})

hl.on("hyprland.start", function()
    hl.exec_cmd("waybar")
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE && systemctl --user start hyprpolkitagent.service hypr-arch-wallpaper.service")
end)

local function bind(keys, action, description)
    hl.bind(keys, action, {description = description})
end

bind("SUPER + Q", hl.dsp.exec_cmd("kitty"), "Open terminal")
bind("SUPER + T", hl.dsp.exec_cmd("kitty"), "Open terminal")
bind("SUPER + SPACE", hl.dsp.exec_cmd("wofi --show drun"), "Open app launcher")
bind("SUPER + A", hl.dsp.exec_cmd("wofi --show drun"), "Open app launcher")
bind("SUPER + SHIFT + W", hl.dsp.exec_cmd([["${XDG_CONFIG_HOME:-$HOME/.config}/hypr/wallpaper.sh" pick]]), "Choose wallpaper")
bind("SUPER + L", hl.dsp.exec_cmd([["${XDG_CONFIG_HOME:-$HOME/.config}/hypr/wallpaper.sh" lock]]), "Lock screen")
bind("SUPER + SHIFT + Q", hl.dsp.window.close(), "Close focused window")
bind("SUPER + SHIFT + E", hl.dsp.exit(), "Exit session")

bind("SUPER + slash", hl.dsp.exec_cmd([["${XDG_CONFIG_HOME:-$HOME/.config}/hypr/shortcut-help.py"]]), "Show keyboard shortcuts")
bind("SUPER + SHIFT + D", hl.dsp.exec_cmd("nwg-displays"), "Open display settings")

-- Match HyDE's brightness keys, including repeat and use on the lock screen.
for key, direction in pairs({XF86MonBrightnessUp = "up", XF86MonBrightnessDown = "down"}) do
    local command = [["${XDG_CONFIG_HOME:-$HOME/.config}/hypr/brightness.sh" ]] .. direction
    hl.bind(key, hl.dsp.exec_cmd(command), {description = "Brightness " .. direction, repeating = true, locked = true})
end

-- HyDE's number-row shortcuts use 0 for workspace 10.
for workspace = 1, 10 do
    local key = tostring(workspace % 10)
    bind("SUPER + " .. key, hl.dsp.focus({workspace = workspace}), "Switch to workspace " .. workspace)
    bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({workspace = workspace}), "Move window to workspace " .. workspace)
    bind("SUPER + ALT + " .. key, hl.dsp.window.move({workspace = workspace, follow = false}), "Send window to workspace " .. workspace .. " without following")
end

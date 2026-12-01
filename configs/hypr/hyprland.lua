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

hl.layer_rule({name = "retro-waybar-blur", match = {namespace = "waybar"}, blur = true})

hl.on("hyprland.start", function()
    hl.exec_cmd("waybar")
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE && systemctl --user start hyprpolkitagent.service hypr-arch-wallpaper.service")
end)

hl.bind("SUPER + Q", hl.dsp.exec_cmd("kitty"))
hl.bind("SUPER + T", hl.dsp.exec_cmd("kitty"))
hl.bind("SUPER + SPACE", hl.dsp.exec_cmd("wofi --show drun"))
hl.bind("SUPER + A", hl.dsp.exec_cmd("wofi --show drun"))
hl.bind("SUPER + SHIFT + W", hl.dsp.exec_cmd([["${XDG_CONFIG_HOME:-$HOME/.config}/hypr/wallpaper.sh" pick]]))
hl.bind("SUPER + L", hl.dsp.exec_cmd([["${XDG_CONFIG_HOME:-$HOME/.config}/hypr/wallpaper.sh" lock]]))
hl.bind("SUPER + SHIFT + Q", hl.dsp.window.close())
hl.bind("SUPER + SHIFT + E", hl.dsp.exit())

-- HyDE's number-row shortcuts use 0 for workspace 10.
for workspace = 1, 10 do
    local key = tostring(workspace % 10)
    hl.bind("SUPER + " .. key, hl.dsp.focus({workspace = workspace}))
    hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({workspace = workspace}))
    hl.bind("SUPER + ALT + " .. key, hl.dsp.window.move({workspace = workspace, follow = false}))
end

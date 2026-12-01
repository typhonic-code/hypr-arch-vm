hl.on("hyprland.start", function()
    hl.exec_cmd("waybar")
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE && systemctl --user start hyprpolkitagent.service")
end)

hl.bind("SUPER + Q", hl.dsp.exec_cmd("kitty"))
hl.bind("SUPER + SPACE", hl.dsp.exec_cmd("wofi --show drun"))
hl.bind("SUPER + SHIFT + Q", hl.dsp.window.close())
hl.bind("SUPER + SHIFT + E", hl.dsp.exit())

-- HyDE's number-row shortcuts use 0 for workspace 10.
for workspace = 1, 10 do
    local key = tostring(workspace % 10)
    hl.bind("SUPER + " .. key, hl.dsp.focus({workspace = workspace}))
    hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({workspace = workspace}))
    hl.bind("SUPER + ALT + " .. key, hl.dsp.window.move({workspace = workspace, follow = false}))
end

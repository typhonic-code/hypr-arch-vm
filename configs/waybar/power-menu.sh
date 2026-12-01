#!/usr/bin/env bash
set -eu

rofi_dir=${XDG_CONFIG_HOME:-$HOME/.config}/rofi
actions=('Lock' 'Log out' 'Suspend' 'Shut down' 'Hibernate' 'Restart')
icons=(lock logout suspend shutdown hibernate reboot)
choice=$(
    for i in "${!actions[@]}"; do
        printf '%s\0icon\x1f%s\n' "${actions[i]}" "$rofi_dir/power-icons/${icons[i]}.png"
    done | rofi -dmenu -show-icons -no-custom -format i -p Power \
        -me-select-entry "" -me-accept-entry MousePrimary -theme "$rofi_dir/power.rasi"
) || exit 0
case $choice in
    0) exec "${XDG_CONFIG_HOME:-$HOME/.config}/hypr/wallpaper.sh" lock ;;
    1) exec hyprctl dispatch 'hl.dsp.exit()' ;;
    2) exec systemctl suspend ;;
    3) exec systemctl poweroff ;;
    4) exec systemctl hibernate ;;
    5) exec systemctl reboot ;;
esac

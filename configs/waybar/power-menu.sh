#!/usr/bin/env bash
set -eu

actions=('󰍁  Lock' '󰍃  Log out' '󰏦  Suspend' '󰚦  Shut down' '󰒲  Hibernate' '󰜉  Restart')
choice=$(printf '%s\n' "${actions[@]}" | rofi -dmenu -no-custom -format i -p Power \
    -theme-str 'window { width: 88%; } mainbox { children: [ listview ]; } listview { columns: 6; lines: 1; } element { padding: 2em 0; } element-text { horizontal-align: 0.5; }') || exit 0
case $choice in
    0) exec "${XDG_CONFIG_HOME:-$HOME/.config}/hypr/wallpaper.sh" lock ;;
    1) exec hyprctl dispatch 'hl.dsp.exit()' ;;
    2) exec systemctl suspend ;;
    3) exec systemctl poweroff ;;
    4) exec systemctl hibernate ;;
    5) exec systemctl reboot ;;
esac

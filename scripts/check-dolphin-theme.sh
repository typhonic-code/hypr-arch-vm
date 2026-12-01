#!/usr/bin/env bash
set -eu
set -o pipefail

report=$(mktemp --suffix=.txt -- "$HOME/dolphin-theme-report.XXXXXXXX")
check() {
    local label=$1 actual=$2 expected=$3
    if [[ $actual == "$expected" ]]; then
        printf 'OK     %s = %s\n' "$label" "$actual"
    else
        printf 'CHECK  %s = %s (expected %s)\n' "$label" "${actual:-<unset>}" "$expected"
    fi
}

{
    if command -v kreadconfig6 >/dev/null; then
        for role in View Window Button Selection; do
            case $role in
                View)      bg=40,40,40; fg=235,219,178 ;;
                Window)    bg=35,35,35; fg=235,219,178 ;;
                Button)    bg=46,46,46; fg=235,219,178 ;;
                Selection) bg=52,94,96; fg=251,241,199 ;;
            esac
            for key in BackgroundNormal ForegroundNormal; do
                expected=$fg
                [[ $key != BackgroundNormal ]] || expected=$bg
                value=$(kreadconfig6 --file kdeglobals --group "Colors:$role" --key "$key")
                check "$role/$key" "$value" "$expected"
            done
        done
        theme=$(kreadconfig6 --file Kvantum/kvantum.kvconfig --group General --key theme)
        check 'Kvantum theme' "$theme" GruvboxRetro
        config_dir=${XDG_CONFIG_HOME:-"$HOME/.config"}
        qt_setting() {
            kreadconfig6 --file "$config_dir/qt6ct/qt6ct.conf" --group Appearance --key "$1"
        }
        check 'Qt 6 style' "$(qt_setting style)" kvantum
        check 'Qt 6 custom palette' "$(qt_setting custom_palette)" true
        check 'Qt 6 palette file' "$(qt_setting color_scheme_path)" "$config_dir/qt6ct/colors/gruvbox-retro.conf"
    else
        echo 'CHECK  kreadconfig6 is missing. Unable to read the saved KDE palette.'
    fi

    if pid=$(pgrep -n -u "$UID" -x dolphin); then
        if vars=$(tr '\0' '\n' < "/proc/$pid/environ"); then
            style=$(sed -n 's/^QT_STYLE_OVERRIDE=//p' <<< "$vars")
            check 'Running Dolphin QT_STYLE_OVERRIDE' "$style" kvantum
            platform=$(sed -n 's/^QT_QPA_PLATFORMTHEME=//p' <<< "$vars")
            check 'Running Dolphin QT_QPA_PLATFORMTHEME' "$platform" qt6ct
            sed -n '/^QT_QUICK_CONTROLS_STYLE=/p'  <<< "$vars"
        else
            echo 'CHECK  Could not read the running Dolphin environment. Reopen Dolphin and retry.'
        fi
    else
        echo 'CHECK  Dolphin is closed. Open it and rerun to check its active settings.'
    fi
} | tee "$report"
printf '\nReport saved to %s\n' "$report"

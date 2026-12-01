#!/usr/bin/env bash
set -euo pipefail

if (( EUID == 0 )); then
    echo "Run ./setup.sh as your regular desktop user. It uses sudo when needed." >&2
    exit 1
fi

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
config_dir=${XDG_CONFIG_HOME:-"$HOME/.config"}
state_dir=${XDG_STATE_HOME:-"$HOME/.local/state"}/hypr-arch-vm
backup_dir=

step() {
    local heading=$1 detail=$2 color='' reset=''
    if [[ -t 1 && ${TERM:-dumb} != dumb && -z ${NO_COLOR:-} ]]; then
        color=$'\e[1;36m'
        reset=$'\e[0m'
    fi
    printf '\n%s%s%s\n  %s\n' "$color" "$heading" "$reset" "$detail"
    if [[ -t 1 ]]; then
        sleep 0.7
    fi
}

mapfile -t packages < "$repo_dir/desktop-packages.txt"
step "[1/3] Desktop packages" "Upgrading Arch and installing the desktop packages with pacman."
sudo pacman -Syu --needed "${packages[@]}"

step "[2/3] Desktop configuration" "Applying the Gruvbox Retro desktop settings in $config_dir."
for relative in hypr/hyprland.lua hypr/wallpaper.sh systemd/user/hypr-arch-wallpaper.service waybar/config.jsonc waybar/style.css \
    kitty/kitty.conf wofi/style.css dunst/dunstrc.d/50-gruvbox-retro.conf; do
    source_file=$repo_dir/configs/$relative
    target=$config_dir/$relative
    mkdir -p -- "$(dirname -- "$target")"
    if [[ $source_file -ef $target ]]; then
        continue
    fi
    if [[ -d $target ]]; then
        echo "Expected a config file at $target, found a directory." >&2
        exit 1
    fi
    if [[ -e $target || -L $target ]]; then
        if [[ -z $backup_dir ]]; then
            mkdir -p -- "$state_dir"
            backup_dir=$(mktemp -d "$state_dir/backup.XXXXXXXX")
            echo "Saving existing configs to $backup_dir"
        fi
        mkdir -p -- "$backup_dir/$(dirname -- "$relative")"
        cp -a -- "$target" "$backup_dir/$relative"
    fi
    ln -sfnT -- "$source_file" "$target"
done
old_wallpaper=$config_dir/hypr/gruvbox-retro.jpg
if [[ -L $old_wallpaper && $(readlink -- "$old_wallpaper") == "$repo_dir/configs/hypr/gruvbox-retro.jpg" ]]; then
    unlink -- "$old_wallpaper"
fi
systemctl --user daemon-reload

step "[3/3] Graphical login" "Enabling SDDM for the next boot."
sudo systemctl enable sddm.service
printf '\nSetup complete. Reboot and select Hyprland in SDDM.\n'

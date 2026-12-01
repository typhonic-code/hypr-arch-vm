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

mapfile -t packages < "$repo_dir/desktop-packages.txt"
sudo pacman -Syu --needed "${packages[@]}"

for relative in hypr/hyprland.lua waybar/config.jsonc; do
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

sudo systemctl enable sddm.service
echo "Setup complete. Reboot and select Hyprland in SDDM."

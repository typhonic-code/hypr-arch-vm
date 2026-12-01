#!/usr/bin/env bash
set -euo pipefail

with_nvidia=false
if (( $# == 1 )) && [[ $1 == --nvidia ]]; then
    with_nvidia=true
elif (( $# )); then
    echo "Usage: ./setup.sh [--nvidia]" >&2
    exit 2
fi

if (( EUID == 0 )); then
    echo "Run ./setup.sh as your regular desktop user. It uses sudo when needed." >&2
    exit 1
fi

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
config_dir=${XDG_CONFIG_HOME:-"$HOME/.config"}
state_dir=${XDG_STATE_HOME:-"$HOME/.local/state"}/hypr-arch-vm
backup_dir=
step_number=0
step_count=5
if [[ $with_nvidia == true ]]; then
    step_count=6
fi

step() {
    local heading=$1 detail=$2 color='' reset=''
    step_number=$((step_number + 1))
    if [[ -t 1 && ${TERM:-dumb} != dumb && -z ${NO_COLOR:-} ]]; then
        color=$'\e[1;36m'
        reset=$'\e[0m'
    fi
    printf '\n%s[%d/%d] %s%s\n  %s\n' "$color" "$step_number" "$step_count" "$heading" "$reset" "$detail"
    if [[ -t 1 ]]; then
        sleep 0.7
    fi
}

install_list() {
    local list=$1 package
    local -a packages=()
    shift
    while read -r package || [[ -n $package ]]; do
        [[ -z $package || $package == \#* ]] && continue
        packages+=("$package")
    done < "$repo_dir/$list"
    if (( ${#packages[@]} )); then
        "$@" --needed "${packages[@]}"
    fi
}

bootstrap_yay() (
    local build_dir
    build_dir=$(mktemp -d)
    trap 'rm -rf -- "$build_dir"' EXIT
    git clone --depth 1 https://aur.archlinux.org/yay-bin.git "$build_dir/yay-bin"
    cd -- "$build_dir/yay-bin"
    makepkg -si
)

step "Desktop packages" "Upgrading Arch and installing the desktop packages with pacman."
install_list desktop-packages.txt sudo pacman -Syu

step "Desktop configuration" "Applying the Gruvbox Retro desktop settings in $config_dir."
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

step "Graphical login" "Enabling SDDM for the next boot."
sudo systemctl enable sddm.service

step "Environment packages" "Installing personal applications and tools with pacman."
install_list environment-packages.txt sudo pacman -S

step "AUR packages" "Installing the environment's AUR packages with yay."
if ! command -v yay >/dev/null; then
    echo "Building yay-bin from the AUR with makepkg."
    bootstrap_yay
fi
install_list environment-aur-packages.txt yay -S

if [[ $with_nvidia == true ]]; then
    step "NVIDIA compute" "Installing CUDA, cuDNN, and the Ollama CUDA backend."
    install_list nvidia-packages.txt sudo pacman -S
fi
printf '\nSetup complete. Reboot and select Hyprland in SDDM.\n'

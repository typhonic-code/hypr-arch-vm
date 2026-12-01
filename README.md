# hypr-arch-vm

A personal Hyprland desktop for Arch Linux. Start with a minimal Arch install, then use this checkout to install and configure the desktop.

## Phase 0 — Install Arch

In `archinstall`, choose the **Minimal** profile, **NetworkManager** for networking, and **PipeWire** for audio. Create a regular user with sudo access. Enter these additional packages:

```text
git kitty nano base-devel ufw
```

After reboot, sign in at the console and run `nmcli device status`. Check that your network interface shows as connected. If you use SSH to access this machine, allow your SSH port before enabling the firewall (`sudo ufw allow OpenSSH` for the standard port).

```sh
sudo ufw enable
sudo systemctl enable ufw.service
sudo ufw status
```

## Phase 1 — Install the desktop and personal environment

From your regular user account:

```sh
mkdir -p ~/src
git clone https://github.com/typhonic-code/hypr-arch-vm.git ~/src/hypr-arch-vm
cd ~/src/hypr-arch-vm
./setup.sh
```

The default run has six numbered blocks. Run `./setup.sh --help` to see the install options.

1. Upgrade Arch and install the desktop packages.
2. Link the Gruvbox Retro configuration, backing up existing files when needed.
3. Enable SDDM for graphical login on the next boot.
4. Install your personal applications and tools.
5. Set Zsh as your login shell.
6. Install the packages in your AUR list.

Edit the package lists to choose what each section installs.

| Package list | Contents |
| --- | --- |
| `desktop-packages.txt` | Hyprland, Waybar, and the packages used by the desktop config |
| `environment-packages.txt` | Personal applications and tools from the official Arch repositories |
| `environment-aur-packages.txt` | Visual Studio Code from the AUR |
| `nvidia-packages.txt` | CUDA, cuDNN, and the Ollama CUDA backend |

For an NVIDIA machine, run `./setup.sh --nvidia` to include the compute packages. Select the graphics driver separately for that machine. Regular Ollama is part of the default environment.

Setup installs Zsh and sets it as the login shell for the account running the script. Sign out and back in, open Kitty, and run `echo "$SHELL"` to verify it.

Use one package name per line. Blank lines and lines starting with `#` are ignored. The installer uses `--needed` to skip installed, up-to-date packages. An empty AUR list skips the AUR install entirely. With entries in the list, setup uses your existing `yay` or builds `yay-bin` with `makepkg -si` as your regular user. Respond to the package review and installation prompts. If setup stops, it prints the block name and the command to rerun after resolving the error.

The installer links desktop settings from `configs/` into `~/.config/` (or `$XDG_CONFIG_HOME`). If it replaces an existing file, it prints the backup location under `~/.local/state/hypr-arch-vm/` (or `$XDG_STATE_HOME/hypr-arch-vm/`). Keep the checkout in place so the links continue to work.

Reboot with `systemctl reboot`, choose **Hyprland** in SDDM, and sign in. Look for Waybar at the top of the screen. Press **Super+A** or **Super+Space** to open Wofi, type **Kitty**, and press Enter. To open Kitty directly, press **Super+T** or **Super+Q**. **Super+Shift+Q** closes the focused window and **Super+Shift+E** exits the session.

### Gruvbox Retro

The desktop uses HyDE’s Gruvbox Retro window borders, spacing, Waybar colors, Kitty palette, and nine wallpapers. Wofi uses the upstream Rofi colors, and Dunst uses the same palette for notifications. [Upstream theme and assets](https://github.com/HyDE-Project/hyde-themes/tree/a00ab7d183c877152c997fdac5d877a38dea30f1)

Press **Super+Shift+W** to browse wallpaper previews in Wofi. Press **Enter** to apply your choice or **Esc** to cancel. The first session shows `wall.jpg`. Later sessions restore your last choice with `swaybg`.

### Waybar and screen lock

The fixed bar follows HyDE’s Hyprdots 16 layout. Workspaces and running apps sit on the left. The idle inhibitor, clock, and lock button sit in the center. The right group shows system status, including volume, network, and CPU usage. Scroll over the speaker to adjust volume or click it to mute. Battery and backlight indicators depend on the hardware exposed to the session. [Upstream layout 16](https://github.com/HyDE-Project/HyDE/blob/cc82455/Configs/.local/share/waybar/layouts/hyprdots/16.jsonc)

Press **Super+L** or click the padlock to lock the session immediately. Hyprlock displays a blurred version of the selected wallpaper. Type your account password and press **Enter** to unlock.

### Workspace shortcuts

These shortcuts use the top number row. Keys **1–9** select workspaces 1–9, and **0** selects workspace 10.

| Shortcut | Action |
| --- | --- |
| **Super+number** | Switch to that workspace |
| **Super+Shift+number** | Move the focused window there and follow it |
| **Super+Alt+number** | Send the focused window there and stay on the current workspace |

Try **Super+Q** to open Kitty, **Super+Shift+2** to take it to workspace 2, then **Super+1** to return. [HyDE’s upstream bindings](https://github.com/HyDE-Project/HyDE/blob/cc82455/Configs/.local/share/hypr/lua/key_binds.lua)

### Bluetooth on future machines

On a machine with a Bluetooth adapter, run the following and use `bluetoothctl list` to check that the controller appears. For a VM, skip this step unless you pass an adapter through to the guest.

```sh
sudo pacman -S --needed bluez bluez-utils
sudo systemctl enable --now bluetooth.service
```

### Update an existing checkout

```sh
cd ~/src/hypr-arch-vm
git pull --ff-only
./setup.sh
```

Sign out and back in to load the updated desktop configuration. Edits to the linked files are edits to the checkout and can be committed there.

# 💫 Hyprland Custom Rice - Multi-Theme
#### Based on JaKooLit's Hyprland dots

A highly customized Hyprland (Wayland) environment on Arch Linux with multi-theme support
(Catppuccin, Dracula, Gruvbox, Rose Pine, Tokyo Night, Nordic, Kanagawa) driven by a set
of one-click theme scripts that restyle the whole desktop — including GRUB, SDDM,
terminals, GTK/QT apps and Waybar — plus a quickshell desktop overview panel.

---

## 🧩 What's Inside

| Component | Description |
|---|---|
| 🪟 Hyprland | Main compositor with modular config (`hypr/`) — Lua configs, animation presets, wallust integration, monitor profiles |
| 📊 Waybar | Layouts & modules (`config`, `configs/`, `Modules/`, `ModulesCustom/`, `ModulesGroups/`, `ModulesVertical/`) switchable on the fly |
| ✨ Quickshell | Desktop overview panel (`qs`), autostarted (`config/quickshell/`) |
| 📋 SwayNC | Notification center with themed panels |
| 🔭 Rofi | Main launcher, theme picker, search scripts |
| 🎨 themesscript | Theme switcher (`Super + T`) — applies cursors/GTK/icons/wallpaper/waybar/rofi/swaync/kitty/sddm/grub/apps per theme |
| 🖼️ Wallpapers | pickers & helpers (`theme-wallpaper-picker.sh`, `hypr/UserScripts/Wallpaper*.sh`) |
| 🖥️ Kitty | Terminal (Dracula + Catppuccin variants, url hints, tabs) |
| ✢️ Neovim | Editor config (`config/nvim/`) |
| 🎵 Spicetify | Themed Spotify (`config/spicetify/`) |
| 🔮 Obsidian | Vault `.obsidian` config — plugins, themes, appearance (`obsidian/`) |
| 🎨 VS Code (Code - OSS) | `config/Code - OSS/User/` + `vscode-oss/` (argv.json + installed extensions) |
| 🐚 zsh | oh-my-zsh + **Powerlevel10k** (`~/.p10k.zsh`) + custom aliases |
| 🚀 fastfetch | Compact fetch (`config/fastfetch/`) + per-theme logos (`Pictures/fastfetch/`) |
| 📷 Others | cava, swappy, btop, gtk-3/4, qt5ct/qt6ct, Thunar, wlogout, xarchiver, yay |
| 📦 install.sh | One-shot deploy with dependency check and automatic backups |

---

## 📂 Repository Structure

```text
Dots/
├── install.sh        # deploy config/icons/themes/pictures + optional SDDM/GRUB
├── config/           # configs copied into ~/.config/
├── firefox/          # Firefox profile bits (chrome, user.js, extensions)
├── grub/             # GRUB themes (Catppuccin, Dracula, Gruvbox, Nord, RosePine, TokyoNight, tartarus...)
├── icons/            # cursor & icon themes (Dracula, Papirus, Catppuccin cursors...)
├── obsidian/         # vault .obsidian config (plugins, themes, appearance)
├── Pictures/         # wallpapers + fastfetch assets
├── sddm/             # SDDM theme (simple_sddm_2) + sddm.conf
├── spicetify/        # legacy top-level Spicetify copy — see config/spicetify
├── themes/           # GTK themes
├── vscode-oss/       # VS Code: argv.json + installed extensions
└── zsh/              # .zshrc, .p10k.zsh, oh-my-zsh tree (custom/ is deployed)
```

> Most things live in `config/` and are deployed with `./install.sh` (or one `cp -r`).

---

## ✅ Before You Start

These paths are assumed by the theme scripts (they are also present in the repo):

| Path | Used for |
|---|---|
| `~/Pictures/wallpapers/Dynamic-Wallpapers/<Theme>/` | random wallpaper per theme |
| `~/Pictures/wallpapers/current/` | current wallpaper (SDDM / hyprlock / fastfetch) |
| `~/Pictures/fastfetch/<theme>/` | fastfetch logo picked per theme |
| `~/.config/rofi/wallust/<Theme>.rasi` | rofi colors per theme |
| `~/.config/waybar/style/<Theme>.css` | waybar style per theme |
| `~/.config/swaync/Themes/<Theme>.css` | swaync style per theme |
| `~/.config/hypr/hyprlockthemes/<Theme>.conf` | hyprlock theme per theme |

All of these ship in this repo. Missing directories are skipped safely by the scripts.

Optional integrations:

- **Steam skin** — `~/.config/millennium/colors/<theme>.css`. If the directory is absent the
  step is skipped, nothing breaks.
- **opencode desktop** — `~/.config/opencode/bin/opencode-desktop-theme.py`. Skipped when missing.

> The rose-pine icon packs (`rose-pine-dawn-icons`, `rose-pine-moon-icons`, ~2 GB) are
> **not tracked** (see `.gitignore`). Either add them yourself to `~/.icons/` or switch the
> `icon-theme` lines in `RosePine.sh` / `RosePineDawn.sh` to an installed pack.

---

## 🚀 Installation

### 1. AUR helper (yay)
```bash
sudo pacman -Syu --needed base-devel git
git clone https://aur.archlinux.org/yay-bin.git
cd yay-bin && makepkg -si
```

### 2. Dependencies
```bash
# Hyprland stack
sudo pacman -S --needed hyprland waybar quickshell swaync rofi hyprlock hypridle \
  wlogout nwg-look kitty pavucontrol slurp swappy jq
yay -S --needed wallust awww grimblast-git lavat

# Fonts & Icons
sudo pacman -S --needed woff2-font-awesome noto-fonts-emoji papirus-icon-theme ttf-firacode-nerd

# Utilities & CLI
sudo pacman -S --needed fastfetch cava zsh neovim tty-clock thunar xarchiver btop \
  python rsync wl-clipboard cliphist
yay -S --needed pipes.sh

# zsh ecosystem (CachyOS: `cachyos` repo already has all of these)
sudo pacman -S --needed oh-my-zsh-git zsh-autosuggestions zsh-syntax-highlighting
yay -S --needed zsh-theme-powerlevel10k-git

# Spotify + Steam skinning (used by theme scripts)
yay -S --needed spicetify-cli millennium
```
> - `quickshell` lives in `extra` on current Arch/CachyOS; if your mirror is older use `yay -S quickshell-git`.
> - `awww` is an swww fork (wallpaper daemon) and lives in the AUR.
> - On plain Arch `oh-my-zsh-git` / `zsh-theme-powerlevel10k-git` may only be in the AUR;
>   the official package `zsh-theme-powerlevel10k` works too.
> - `pipes.sh`, `lavat`, `grimblast-git`, `wallust`, `spicetify-cli`, `millennium` are AUR.

### 3. Quick deploy (recommended)
```bash
cd Dots
./install.sh
```
What it does:

- checks every command the rice expects and prints missing packages;
- copies every overwritten file/dir into `~/.dotfiles-backup/<timestamp>/` (dirs are merged, never wiped);
- deploys `config/*` → `~/.config/` (VS Code: `User/` only), `icons/*` → `~/.icons/`,
  `themes/*` → `~/.themes/`, `Pictures/*` → `~/Pictures/`;
- installs `.zshrc`, `.p10k.zsh` and `oh-my-zsh/custom`;
- deploys VS Code `argv.json` + extensions, Firefox profile bits, the Obsidian vault
  config (path from `~/.config/hypr/pathtonotes.conf`), Spicetify;
- makes every `hypr/scripts/*.sh` executable;
- with sudo: refreshes the SDDM theme + `/etc/sddm.conf`, copies GRUB themes and runs
  `grub-mkconfig`.

Flags: `-y` (no questions), `-n`/`--no-system` (skip sudo steps).

### 4. Manual deploy (without install.sh)
```bash
# .config dirs (maps each folder in config/ into ~/.config/)
cp -r config/* ~/.config/

# Wallpapers + fastfetch assets
mkdir -p ~/Pictures
cp -r Pictures/* ~/Pictures/

# Icons & GTK themes
mkdir -p ~/.icons ~/.themes
cp -r icons/* ~/.icons/
cp -r themes/* ~/.themes/

# zsh
cp zsh/.zshrc zsh/.p10k.zsh ~/
cp -r zsh/oh-my-zsh/custom/* ~/.oh-my-zsh/custom/

# make the theme scripts executable
chmod +x ~/.config/hypr/scripts/*.sh ~/.config/hypr/scripts/themesscript/*.sh
```
> `swww` is aliased to `awww` (a fork with image-name support) in `zsh/.zshrc`, so only
> `awww` needs installing.

### 5. VS Code, Firefox, Obsidian
```bash
# VS Code: installed extensions + argv.json
mkdir -p ~/.vscode-oss/extensions
cp vscode-oss/argv.json ~/.vscode-oss/
cp -r vscode-oss/extensions/* ~/.vscode-oss/extensions/

# Firefox: whole-profile overlays into the default profile
rsync -a firefox/chrome/ ~/.mozilla/firefox/*.default-release/chrome/
cp -f firefox/user.js ~/.mozilla/firefox/*.default-release/
cp -f firefox/*.json ~/.mozilla/firefox/*.default-release/
rsync -a firefox/extensions/ ~/.mozilla/firefox/*.default-release/extensions/

# Obsidian: apply to the vault from hypr/pathtonotes.conf
cp -r obsidian/* "$(cat ~/.config/hypr/pathtonotes.conf).obsidian/"
```

### 6. Spotify (Spicetify)
```bash
sudo chmod a+wr /opt/spotify
sudo chmod a+wr /opt/spotify/Apps -R
spicetify backup apply
cp spicetify/* ~/.config/spicetify/
cp config/spicetify/* ~/.config/spicetify/
```

### 7. SDDM & GRUB
```bash
# SDDM
sudo cp -r sddm/simple_sddm_2 /usr/share/sddm/themes/
sudo cp sddm/sddm.conf /etc/sddm.conf

# GRUB (pick any theme dir; theme scripts expect them in /usr/share/grub/themes/)
sudo cp -r grub/* /usr/share/grub/themes/
sudo grub-mkconfig -o /boot/grub/grub.cfg
```

### 8. Sudoers (required for theme scripts)
The theme scripts change SDDM metadata, the cursor fallback and GRUB without prompts:

```text
# visudo — add at the end (replace YourUser)
YourUser ALL=(ALL) NOPASSWD: /usr/bin/sed *, /usr/bin/tee *, /usr/bin/cp, /usr/bin/grub-mkconfig *, /usr/bin/modprobe *
```

> Without this every `Super + T` theme switch will stall on a password prompt (or silently
> skip the SDDM/GRUB part).

---

## 🎨 Theme Switching

`Super + T` → `rofi-theme-launcher.sh` (lists everything in `hypr/scripts/themesscript/`)
→ the selected per-theme script. Each script applies the theme everywhere at once:

| Layer | How it's applied |
|---|---|
| Cursors | `gsettings` + `hyprctl setcursor` (+ patch `hypr/lua/Startup_Apps.lua`) |
| GTK theme & icons | `gsettings` (dconf is the source of truth) |
| Light themes | additionally enable `~/.config/gtk-3.0/gtk.css` from `gtk-3.0/Themes/` |
| Hyprland borders | `hypr/lua/Decorations.lua` + `hyprctl reload` |
| Wallpaper | random pick from `Pictures/wallpapers/Dynamic-Wallpapers/<Theme>/` → `awww img` |
| Hyprlock | `hypr/hyprlockthemes/<Theme>.conf` → `hyprlock.conf` |
| SDDM | `sed` config in `metadata.desktop` + copy wallpaper to `Backgrounds/default` |
| GRUB | `sed` `GRUB_THEME=` in `/etc/default/grub` + `grub-mkconfig` |
| Terminal stack | `kitten themes` for kitty, color aliases for `cava`/`pipes.sh`/`tty-clock`/`lavat` written into `~/.zshrc` |
| Apps | nvim, Obsidian, VS Code, Firefox `userChrome`, spicetify, Steam (millennium), cavalier, fastfetch wallpaper, opencode theme |

Mapping for the less obvious ones:

| Script | SDDM theme | GRUB theme |
|---|---|---|
| `Catppuccin.sh` | `Catppuccin.conf` | `catppuccin-macchiato-grub-theme` |
| `CatppuccinLight.sh` | `CatppuccinLight.conf` | `CatppuccinLight` |
| `Dracula.sh` | `Dracula.conf` | `dracula` |
| `GruvBox.sh` | `GruvBoxMaterial.conf` | `tartarus` |
| `GruvBoxLight.sh` | `GruvBoxMaterialLight.conf` | `tartaruslight` |
| `Kanagawa.sh` | `Kanagawa.conf` | `tokyo-night` |
| `Nord.sh` | `Nord.conf` | `Nord` |
| `RosePine.sh` | `RosePineMoon.conf` | `RosePineMoon` |
| `RosePineDawn.sh` | `RosePineDawn.conf` | `RosePineDawn` |
| `TokyoNight.sh` | `TokyoNightMoon.conf` | `tokyo-night` |

Wallpapers have their own picker: `Super + W` → `theme-wallpaper-picker.sh` (rofi gallery).
`hypr/UserScripts/Wallpaper*.sh` (AutoChange / Random / Select / Effects) are used by the
lockscreen & fastfetch pipelines. `WallpaperHotplug.sh` restores the wallpaper when a
monitor is plugged in (`RestoreWallpaper.sh`).

Adding a theme: drop `<Name>.sh` into `config/hypr/scripts/themesscript/`, add
`<Name>.css` to `waybar/style` + `swaync/Themes`, `<Name>.rasi` to `rofi/wallust`,
`<Name>.conf` to `hypr/hyprlockthemes`, wallpapers to `Pictures/wallpapers/Dynamic-Wallpapers/<Name>/`
and an icon (`<name>.png`) to `config/hypr/icons/`. The launcher picks it up automatically.

> wallust still produces the color files the rofi themes are picked from (`config/rofi/wallust/`).

---

## ⌨️ Keybindings

| Bind | Action |
|---|---|
| `Super + Q` | Close window |
| `Super + Return` | Terminal (kitty) |
| `Super + E` | File manager |
| `Super + D` | App launcher (rofi drun) |
| `Super + T` | Theme switcher (rofi) |
| `Super + W` | Wallpaper picker |
| `Super + Shift + W` | Wallpaper effects |
| `Ctrl + Alt + L` | Lock screen (hyprlock) |
| `Ctrl + Alt + P` | Power menu (wlogout) |
| `Super + Shift + N` | SwayNC notification panel |
| `Super + Shift + E` | KooL settings menu |
| `Super + S` | Rofi web search |
| `Super + Alt + V` | Clipboard manager |
| `Super + Alt + W` | Waybar layout switcher |
| `Super + Alt + O` | Toggle blur |
| `Super + Alt + D` | Toggle DNS |
| `Super + Shift + A` | Animations menu |
| `Super + Shift + O` | Change oh-my-zsh theme |
| `Super + Shift + F` | Fullscreen |
| `Super + Space` | Toggle floating |
| `Super + Shift + Return` | Drop-down terminal |
| `Super + Print` / `Super + Shift + Print` | Screenshot / area screenshot |
| `Super + Shift + S` | Screenshot → swappy |
| `Super + Alt + L` | Toggle Master / Dwindle layout |
| `Super + Shift + G` | Game mode (toggle animations) |
| `Super + V` | VPN toggle |
| `Super + Ctrl + Alt + B` | Hide / show waybar |

Full list: `hypr/configs/Keybinds.conf` + `hypr/UserConfigs/UserKeybinds.conf`.

---

## 🩺 Troubleshooting

| Symptom | Fix |
|---|---|
| `Super + T` does nothing | `rofi` missing, or scripts not executable: `chmod +x ~/.config/hypr/scripts/*.sh ~/.config/hypr/scripts/themesscript/*.sh` |
| Theme applies but wallpaper doesn't change | `awww` not installed or daemon not running: `awww-daemon &` |
| Theme switch hangs | sudoers entry missing (see step 8) |
| SDDM shows a black/broken screen | the theme from `metadata.desktop` is missing in `/usr/share/sddm/themes/simple_sddm_2/Themes/` — copy `sddm/simple_sddm_2` again |
| GRUB theme doesn't change | GRUB theme dir missing in `/usr/share/grub/themes/` (scripts skip when absent) |
| Gtk theme not applied | `gsettings set org.gnome.desktop.interface gtk-theme "<name>"`, check `~/.themes` |
| Kitty theme not applied | `kitten` must be on PATH (ships with `kitty`) |
| opencode/Steam steps print nothing | optional integrations absent — expected |

---

## 📜 Credits

Based on [JaKooLit's Hyprland-Dots](https://github.com/JaKooLit/Hyprland-Dots);
theme palettes from Catppuccin, Dracula, Gruvbox, Rose Pine, Tokyo Night, Nord and Kanagawa.

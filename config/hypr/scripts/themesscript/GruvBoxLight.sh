#!/bin/zsh

CONFIG_FILE="$HOME/.config/hypr/pathtonotes.conf"

if [ -f "$CONFIG_FILE" ]; then
    OBSIDIAN_VAULT=$(cat "$CONFIG_FILE")
else
    echo "Enter full path to your Obsidian vault (example: ~/.config/obsidian/notes/ MANDATORY / at the end):"
    read -r OBSIDIAN_VAULT
    echo "$OBSIDIAN_VAULT" > "$CONFIG_FILE"
fi

COLOR_HEX="#C26318"
COLOR_ANSI="3"
GTK3_DIR="$HOME/.config/gtk-3.0"
if [ -f "$GTK3_DIR/Themes/GruvBoxLight.css" ]; then
    cp "$GTK3_DIR/Themes/GruvBoxLight.css" "$GTK3_DIR/gtk.css"
fi
gsettings set org.gnome.desktop.interface cursor-theme 'phinger-cursors-gruvbox-material-light'
gsettings set org.gnome.desktop.interface cursor-size 24
hyprctl setcursor phinger-cursors-gruvbox-material-light 24
CURSOR_LUA="$HOME/.config/hypr/lua/Startup_Apps.lua"
sed -E -i 's|hyprctl setcursor [A-Za-z0-9-]+ 24|hyprctl setcursor phinger-cursors-gruvbox-material-light 24|' "$CURSOR_LUA"
gsettings set org.gnome.desktop.interface gtk-theme "Gruvbox-BL-LB-Light-Soft"
gsettings set org.gnome.desktop.interface icon-theme "Gruvbox-Material-Dark"

DECOR_LUA="$HOME/.config/hypr/lua/Decorations.lua"
sed -E -i 's/active_border = "rgb\([0-9a-fA-F,]*\)"/active_border = "rgb(b57614)"/' "$DECOR_LUA"
sed -E -i 's/inactive_border = "rgb\([0-9a-fA-F,]*\)"/inactive_border = "rgb(fbf1c7)"/' "$DECOR_LUA"
hyprctl reload 2>/dev/null || true

WALL_DIR="$HOME/Pictures/wallpapers/Dynamic-Wallpapers/GruvBoxLight/"
CURRENTWALL="$HOME/Pictures/wallpapers/current"
WALL=$(find "$WALL_DIR" -type f \( -iname "*.jpg" -o -iname "*.png" -o -iname "*.jpeg" \) 2>/dev/null | shuf -n 1)
if [ -n "$WALL" ]; then
    mkdir -p "$CURRENTWALL"
    find "$CURRENTWALL" -mindepth 1 -maxdepth 1 -delete
    cp "$WALL" "$CURRENTWALL/"
    if command -v awww &> /dev/null; then
        pgrep -x awww-daemon > /dev/null || awww-daemon &
        sleep 0.5
        awww img "$WALL" --transition-type any --transition-fps 60 --transition-duration 1
    fi
fi

HYPRLOCK_CONFIG="$HOME/.config/hypr/hyprlockthemes/GruvBoxLight.conf"
[ -f "$HYPRLOCK_CONFIG" ] && cp "$HYPRLOCK_CONFIG" "$HOME/.config/hypr/hyprlock.conf"

if [ -f /usr/share/sddm/themes/simple_sddm_2/metadata.desktop ]; then
    sudo sed -i 's/ConfigFile=Themes\/.*/ConfigFile=Themes\/GruvBoxMaterialLight.conf/' /usr/share/sddm/themes/simple_sddm_2/metadata.desktop
fi
if [ -f /usr/share/icons/default/index.theme ]; then
    sudo sed -i 's/^Inherits=.*/Inherits=phinger-cursors-gruvbox-material-light/' /usr/share/icons/default/index.theme
fi
CURRENT_WALL=$(find "$HOME/Pictures/wallpapers/current" -maxdepth 1 -type f -print -quit 2>/dev/null)
if [ -n "$CURRENT_WALL" ]; then
    sudo cp "$CURRENT_WALL" /usr/share/sddm/themes/simple_sddm_2/Backgrounds/default
fi

WALLALLDIREC="$HOME/Pictures/fastfetch/gruvbox"
WALLFASTDIREC="$HOME/Pictures/fastfetch/curent"
mkdir -p "$WALLFASTDIREC"
WALLFAST=$(find "$WALLALLDIREC" -type f \( -iname "*.jpg" -o -iname "*.png" -o -iname "*.jpeg" \) 2>/dev/null | shuf -n 1)
if [ -n "$WALLFAST" ]; then
    find "$WALLFASTDIREC" -mindepth 1 -maxdepth 1 -delete
    cp "$WALLFAST" "$WALLFASTDIREC/"
fi

if command -v kitten > /dev/null 2>&1; then
    kitten themes --reload-in=all Gruvbox Material Light Soft
fi

OPENCODE_CLI="$HOME/.config/opencode/cli.json"
if [ -f "$OPENCODE_CLI" ] && command -v jq > /dev/null 2>&1; then
    jq '.theme.name = "gruvbox-light" | .theme.mode = "light"' "$OPENCODE_CLI" > "$OPENCODE_CLI.tmp" && mv "$OPENCODE_CLI.tmp" "$OPENCODE_CLI"
else
    echo '{"$schema": "https://opencode.ai/v2/cli.json", "theme": {"name": "gruvbox-light", "mode": "light"}}' > "$OPENCODE_CLI"
fi
if [ -f "$HOME/.config/opencode/bin/opencode-desktop-theme.py" ]; then
    python3 "$HOME/.config/opencode/bin/opencode-desktop-theme.py" gruvbox light "$HOME/.config/opencode/themes-desktop/gruvbox-light.css"
fi

CAVA_CONFIG="$HOME/.config/cava/config"
if [ -f "$CAVA_CONFIG" ]; then
    sed -i "s|^background *=.*|background = default|" "$CAVA_CONFIG"
    sed -i "s|^foreground *=.*|foreground = '$COLOR_HEX'|" "$CAVA_CONFIG"
    sed -i "s|^gradient *=.*|gradient = 0|" "$CAVA_CONFIG"
fi

PIPES="pipes.sh -c $COLOR_ANSI -f 60"
sed -i "s|^alias pipes\.sh=.*|alias pipes.sh='$PIPES'|" "$HOME/.zshrc"
CLOCK="tty-clock -c -C $COLOR_ANSI -D"
sed -i "s|^alias tty-clock=.*|alias tty-clock='$CLOCK'|" "$HOME/.zshrc"
case "$COLOR_ANSI" in
    0) COLOR_NAME="black" ;;
    1) COLOR_NAME="red" ;;
    2) COLOR_NAME="green" ;;
    3) COLOR_NAME="yellow" ;;
    4) COLOR_NAME="blue" ;;
    5) COLOR_NAME="magenta" ;;
    6) COLOR_NAME="cyan" ;;
    *) COLOR_NAME="white" ;;
esac
LAVAT="lavat -c $COLOR_NAME"
if grep -q '^alias lavat=' "$HOME/.zshrc"; then
    sed -i "s|^alias lavat=.*|alias lavat='$LAVAT'|" "$HOME/.zshrc"
else
    echo "alias lavat='$LAVAT'" >> "$HOME/.zshrc"
fi

if pgrep -x "lavat" > /dev/null; then
    pkill -x "lavat"
    kitty -e zsh -ic "lavat" & disown
fi
if pgrep -x "tty-clock" > /dev/null; then
    pkill -x "tty-clock"
    kitty -e zsh -ic "tty-clock" & disown
fi

NVIM_CONFIG="$HOME/.config/nvim/init.vim"
if [ -f "$NVIM_CONFIG" ]; then
    sed -i "s/theme = '.*'/theme = 'gruvbox-material'/" "$NVIM_CONFIG"
    sed -i "s/^colorscheme .*$/colorscheme gruvbox-material/" "$NVIM_CONFIG"
    sed -i 's/set background=.*/set background=light/' "$NVIM_CONFIG"
    pkill -x nvim
fi

OBSIDIAN_CONFIG="$OBSIDIAN_VAULT.obsidian/appearance.json"
if [ -f "$OBSIDIAN_CONFIG" ]; then
    sed -i 's/"cssTheme": *".*"/"cssTheme": "Material Gruvbox"/' "$OBSIDIAN_CONFIG"
    sed -i 's/"theme": *".*"/"theme": "moonstone"/' "$OBSIDIAN_CONFIG"
    if pgrep -f "obsidian" > /dev/null; then
        pkill -f "obsidian"
        obsidian "$OBSIDIAN_VAULT" & disown
    fi
fi

VSCODE_SETTINGS="$HOME/.config/Code - OSS/User/settings.json"
if [ -f "$VSCODE_SETTINGS" ]; then
    sed -i 's/"workbench.colorTheme": *".*"/"workbench.colorTheme": "Gruvbox Light Soft"/' "$VSCODE_SETTINGS"
fi

ROFI_CONFIG="$HOME/.config/rofi/style.rasi"
if [ -f "$ROFI_CONFIG" ]; then
    sed -i 's|^@theme.*|@theme "~/.config/rofi/wallust/GruvBox.rasi"|' "$ROFI_CONFIG"
fi

PROFILE_DIR=$(find "$HOME/.mozilla/firefox" -maxdepth 1 -type d -name "*.default-release" | head -n 1)
if [ -d "$PROFILE_DIR" ]; then
    cp -f "$HOME/.config/firefox-themes/gruvboxlight/userChrome.css" "$PROFILE_DIR/chrome/"
    cp -f "$HOME/.config/firefox-themes/gruvboxlight/index.html" "$HOME/.config/firefox-custom-addons/index.html"
    pkill -x firefox
    nohup firefox &> /dev/null &
fi

pkill -x swaync
SWAYNC_CSS="$HOME/.config/swaync/Themes/GruvBoxLight.css"
if [ -f "$SWAYNC_CSS" ]; then
    cp "$SWAYNC_CSS" "$HOME/.config/swaync/style.css"
fi
swaync & disown

spicetify config color_scheme gruvbox-material-light-soft
if pgrep -x "spotify" > /dev/null; then
    spicetify apply -n
    pkill -x spotify
    spotify & disown
else
    spicetify apply -n
fi

MILLENNIUM_CSS="$HOME/.config/millennium/colors/gruvbox-light.css"
if [ -f "$MILLENNIUM_CSS" ]; then
    cp "$MILLENNIUM_CSS" "$HOME/.config/millennium/quick.css"
fi

WAYBAR_CSS="$HOME/.config/waybar/style/GruvBoxLight.css"
if [ -f "$WAYBAR_CSS" ]; then
    cp "$WAYBAR_CSS" "$HOME/.config/waybar/style.css"
    killall -q waybar || true
    waybar & disown
fi

CAVALIER_CONF="$HOME/.var/app/org.nickvision.cavalier/config/Nickvision Cavalier/config.json"
if [ -f "$CAVALIER_CONF" ]; then
    sed -i -E 's/"ActiveProfile": [0-9]+/"ActiveProfile": 4/' "$CAVALIER_CONF"
fi

THEMEFOLDER="/usr/share/grub/themes/"
THEME="tartaruslight"
GRUBCONF="/etc/default/grub"
if [ -d "$THEMEFOLDER" ] && [ -f "$GRUBCONF" ] && [ -d "$THEMEFOLDER$THEME" ]; then
    if grep -q "^GRUB_THEME=" "$GRUBCONF"; then
        sudo sed -i "s|^GRUB_THEME=.*|GRUB_THEME=\"${THEMEFOLDER}${THEME}/theme.txt\"|" "$GRUBCONF"
    else
        echo "GRUB_THEME=\"${THEMEFOLDER}${THEME}/theme.txt\"" | sudo tee -a "$GRUBCONF" > /dev/null
    fi
    if command -v grub-mkconfig > /dev/null 2>&1; then
        sudo grub-mkconfig -o /boot/grub/grub.cfg
    fi
fi

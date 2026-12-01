#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
HOME_DIR="${HOME:?}"
BACKUP_DIR="$HOME_DIR/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
WITH_SYSTEM=1
ASSUME_YES=0

usage() {
    cat <<'EOF'
usage: ./install.sh [options]

  -y, --yes        do not ask for confirmation
  -n, --no-system  skip SDDM/GRUB/system steps that need sudo
  -h, --help       show this help
EOF
}

for arg in "$@"; do
    case "$arg" in
        -y|--yes) ASSUME_YES=1 ;;
        -n|--no-system) WITH_SYSTEM=0 ;;
        -h|--help) usage; exit 0 ;;
        *) echo "unknown option: $arg" >&2; usage >&2; exit 1 ;;
    esac
done

confirm() {
    [ "$ASSUME_YES" -eq 1 ] && return 0
    local answer
    read -r -p "$1 [y/N] " answer
    [[ "$answer" =~ ^[Yy]$ ]]
}

deploy_path() {
    local src="$1" dst="$2"
    [ -e "$src" ] || return 0
    if [ -e "$dst" ] || [ -L "$dst" ]; then
        local rel="${dst#"$HOME_DIR"}"
        mkdir -p "$BACKUP_DIR$(dirname "$rel")"
        cp -a "$dst" "$BACKUP_DIR$rel"
    fi
    if [ -d "$src" ]; then
        mkdir -p "$dst"
        cp -a "$src/." "$dst/"
    else
        mkdir -p "$(dirname "$dst")"
        cp -a "$src" "$dst"
    fi
}

deploy_contents() {
    local src="$1" dst="$2"
    [ -d "$src" ] || return 0
    mkdir -p "$dst"
    local item
    for item in "$src"/*; do
        [ -e "$item" ] || continue
        deploy_path "$item" "$dst/$(basename "$item")"
    done
}

check_deps() {
    local missing=()
    local entry cmd pkg
    for entry in \
        hyprctl:hyprland waybar:waybar rofi:rofi swaync:swaync kitty:kitty \
        hyprlock:hyprlock hypridle:hypridle awww:awww jq:jq \
        python3:python wallust:wallust grimblast:grimblast-git \
        slurp:slurp swappy:swappy wl-paste:wl-clipboard cliphist:cliphist \
        fastfetch:fastfetch cava:cava nvim:neovim zsh:zsh; do
        cmd="${entry%%:*}"
        pkg="${entry##*:}"
        command -v "$cmd" > /dev/null 2>&1 || missing+=("$pkg")
    done
    if [ "${#missing[@]}" -gt 0 ]; then
        echo "missing commands, install these packages:"
        printf '  %s\n' "${missing[@]}"
        echo
    fi
}

echo "repository: $REPO_DIR"
echo "target:     $HOME_DIR"
echo "backup:     $BACKUP_DIR"
echo

check_deps

confirm "deploy dotfiles into $HOME_DIR?" || exit 1

for item in "$REPO_DIR/config"/*; do
    [ -e "$item" ] || continue
    [ "$(basename "$item")" = "Code - OSS" ] && continue
    deploy_path "$item" "$HOME_DIR/.config/$(basename "$item")"
done
if [ -d "$REPO_DIR/config/Code - OSS/User" ]; then
    deploy_contents "$REPO_DIR/config/Code - OSS/User" "$HOME_DIR/.config/Code - OSS/User"
fi
deploy_contents "$REPO_DIR/icons" "$HOME_DIR/.icons"
deploy_contents "$REPO_DIR/themes" "$HOME_DIR/.themes"
deploy_contents "$REPO_DIR/Pictures" "$HOME_DIR/Pictures"

for file in .zshrc .p10k.zsh; do
    [ -f "$REPO_DIR/zsh/$file" ] && deploy_path "$REPO_DIR/zsh/$file" "$HOME_DIR/$file"
done

if [ -d "$REPO_DIR/zsh/oh-my-zsh/custom" ]; then
    deploy_contents "$REPO_DIR/zsh/oh-my-zsh/custom" "$HOME_DIR/.oh-my-zsh/custom"
fi

if [ -d "$REPO_DIR/vscode-oss" ]; then
    mkdir -p "$HOME_DIR/.vscode-oss"
    [ -f "$REPO_DIR/vscode-oss/argv.json" ] && cp -a "$REPO_DIR/vscode-oss/argv.json" "$HOME_DIR/.vscode-oss/argv.json"
    deploy_contents "$REPO_DIR/vscode-oss/extensions" "$HOME_DIR/.vscode-oss/extensions"
fi

if [ -d "$REPO_DIR/spicetify" ]; then
    deploy_contents "$REPO_DIR/spicetify" "$HOME_DIR/.config/spicetify"
fi

find "$HOME_DIR/.config/hypr/scripts" -type f -name "*.sh" -exec chmod +x {} +

PROFILE_DIR="$(find "$HOME_DIR/.mozilla/firefox" -maxdepth 1 -type d -name "*.default-release" 2>/dev/null | head -n 1 || true)"
if [ -n "$PROFILE_DIR" ] && [ -d "$REPO_DIR/firefox" ]; then
    mkdir -p "$PROFILE_DIR/chrome"
    [ -d "$REPO_DIR/firefox/chrome" ] && cp -a "$REPO_DIR/firefox/chrome/." "$PROFILE_DIR/chrome/"
    if [ -d "$REPO_DIR/firefox/extensions" ]; then
        mkdir -p "$PROFILE_DIR/extensions"
        cp -a "$REPO_DIR/firefox/extensions/." "$PROFILE_DIR/extensions/"
    fi
    for file in user.js extension-settings.json extension-preferences.json extensions.json; do
        [ -f "$REPO_DIR/firefox/$file" ] && cp -a "$REPO_DIR/firefox/$file" "$PROFILE_DIR/$file"
    done
fi

NOTES_CONF="$HOME_DIR/.config/hypr/pathtonotes.conf"
if [ -f "$NOTES_CONF" ] && [ -d "$REPO_DIR/obsidian" ]; then
    VAULT="$(cat "$NOTES_CONF" 2>/dev/null || true)"
    if [ -n "$VAULT" ] && [ -d "$VAULT" ]; then
        mkdir -p "$VAULT.obsidian"
        cp -a "$REPO_DIR/obsidian/." "$VAULT.obsidian/"
    else
        echo "vault not found, skipping obsidian config ($VAULT)"
    fi
fi

if [ "$WITH_SYSTEM" -eq 1 ]; then
    if [ -d "$REPO_DIR/sddm/simple_sddm_2" ]; then
        sudo mkdir -p /usr/share/sddm/themes/simple_sddm_2
        sudo cp -a "$REPO_DIR/sddm/simple_sddm_2/." /usr/share/sddm/themes/simple_sddm_2/
    fi
    [ -f "$REPO_DIR/sddm/sddm.conf" ] && sudo cp -a "$REPO_DIR/sddm/sddm.conf" /etc/sddm.conf
    if [ -d "$REPO_DIR/grub" ]; then
        GRUB_THEME_DIR=/usr/share/grub/themes
        sudo mkdir -p "$GRUB_THEME_DIR"
        for item in "$REPO_DIR/grub"/*; do
            [ -d "$item" ] || continue
            [ -f "$item/theme.txt" ] || continue
            sudo cp -a "$item" "$GRUB_THEME_DIR/"
        done
        command -v grub-mkconfig > /dev/null 2>&1 && sudo grub-mkconfig -o /boot/grub/grub.cfg
    fi
fi

cat <<EOF

done.

backup of replaced files: $BACKUP_DIR

for passwordless theme switching add this via visudo:

    $(whoami) ALL=(ALL) NOPASSWD: /usr/bin/sed *, /usr/bin/tee *, /usr/bin/cp, /usr/bin/grub-mkconfig *, /usr/bin/modprobe *

then run the theme switcher once:

    ~/.config/hypr/scripts/rofi-theme-launcher.sh
EOF

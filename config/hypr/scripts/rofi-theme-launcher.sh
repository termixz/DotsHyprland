#!/bin/bash

SCRIPT_DIR="$HOME/.config/hypr/scripts/themesscript"
ICON_DIR="$HOME/.config/hypr/icons"

MENU=""
while IFS= read -r file; do
  name=$(basename "$file" .sh)
  icon="$ICON_DIR/${name,,}.png"
  if [ -f "$icon" ]; then
    MENU+="${name}\x0icon\x1f${icon}\n"
  else
    MENU+="${name}\n"
  fi
done < <(find "$SCRIPT_DIR" -maxdepth 1 -type f -name "*.sh" | sort)

[ -z "$MENU" ] && exit 1

SELECTED=$(printf '%b' "$MENU" | rofi -dmenu -show-icons -p "Choose Theme")

[ -z "$SELECTED" ] && exit 0

THEME_SCRIPT="$SCRIPT_DIR/${SELECTED}.sh"
[ -f "$THEME_SCRIPT" ] || exit 1

exec "$THEME_SCRIPT"

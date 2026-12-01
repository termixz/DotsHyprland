#!/bin/bash
wall=""

if [ -d "$HOME/Pictures/wallpapers/current" ]; then
    wall=$(ls -1 "$HOME/Pictures/wallpapers/current"/*.{jpg,jpeg,png} 2>/dev/null | head -n 1)
fi

if [ -z "$wall" ]; then
    for f in "$HOME/.cache/swww"/*; do
        [ -f "$f" ] || continue
        p=$(awk '{print $2}' "$f" 2>/dev/null)
        if [ -n "$p" ] && [ -f "$p" ]; then
            wall="$p"
            break
        fi
    done
fi

[ -z "$wall" ] && exit 1

awww img "$wall" --transition-type any --transition-fps 60 --transition-duration 1

#!/usr/bin/env bash
# wallpaper.sh — random image from ~/Pictures/Wallpapers, else the bundled default.
user_dir="$HOME/Pictures/Wallpapers"
default_dir="$HOME/.local/share/wallpapers"

if [ -d "$user_dir" ] && find "$user_dir" -maxdepth 1 -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) | grep -q .; then
  feh --no-fehbg --bg-fill --randomize "$user_dir"/*
elif [ -d "$default_dir" ] && ls "$default_dir"/* >/dev/null 2>&1; then
  feh --no-fehbg --bg-fill --randomize "$default_dir"/*
else
  xsetroot -solid '#1e1e2e'
fi

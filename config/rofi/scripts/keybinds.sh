#!/usr/bin/env bash
# keybinds.sh — searchable cheatsheet built from the "## Description" comments in the i3 config.
# Each "## ..." comment labels the bindsym line(s) under it. Picking an entry runs it.

cfg="$HOME/.config/i3/config"
entries=$(awk '
  /^[[:space:]]*## / { sub(/^[[:space:]]*## /, ""); desc = $0; next }
  /^[[:space:]]*bindsym / {
    if (desc == "") next
    key = $2; gsub(/\$mod/, "Alt", key); gsub(/\+/, " + ", key)
    cmd = $0; sub(/^[[:space:]]*bindsym [^ ]+ /, "", cmd)
    printf "%-26s  %s\t%s\n", key, desc, cmd
    next
  }
  /^[[:space:]]*$/ { desc = "" }
' "$cfg")

choice=$(printf '%s\n' "$entries" | cut -f1 |
  rofi -dmenu -i -p "  Keys" -theme-str 'window { width: 760px; } listview { lines: 14; } mode-switcher { enabled: false; }' -format i)

[ -z "$choice" ] && exit 0
cmd=$(printf '%s\n' "$entries" | sed -n "$((choice + 1))p" | cut -f2)
i3-msg -q "$cmd"

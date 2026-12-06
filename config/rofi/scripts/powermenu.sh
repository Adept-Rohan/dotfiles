#!/usr/bin/env bash
# powermenu.sh — a row of big buttons: lock, suspend, log out, reboot, shut down.
# Reboot / shut down / log out ask for confirmation. Arrow keys or mouse to pick.

row_theme() {  # row_theme <columns> <width>
  cat <<EOF
window       { width: $2px; }
mainbox      { children: [ inputbar, listview ]; spacing: 16px; padding: 18px; }
inputbar     { children: [ prompt ]; background-color: transparent; padding: 0 0 0 6px; }
prompt       { text-color: #a6adc8; font: "JetBrainsMono Nerd Font Bold 10"; }
listview     { columns: $1; lines: 1; spacing: 12px; fixed-columns: true; }
element      { orientation: vertical; padding: 10px 0; border-radius: 14px; background-color: #313244; }
element selected.normal { background-color: #cba6f7; text-color: #1e1e2e; }
element-text { horizontal-align: 0.5; vertical-align: 0.5; }
EOF
}

big() { printf "<span font='JetBrainsMono Nerd Font 22'>%s</span>\n<span size='small'>%s</span>" "$1" "$2"; }

menu() {  # menu <prompt> <columns> <width> <entries...>  → prints chosen index
  local prompt=$1 cols=$2 width=$3; shift 3
  local IFS='|'
  printf '%s' "$*" | rofi -dmenu -sep '|' -eh 3 -markup-rows -format i -no-custom \
    -p "$prompt" -theme-str "$(row_theme "$cols" "$width")"
}

confirm() {
  [ "$(menu "$1?" 2 300 "$(big "󰄬" Yes)" "$(big "󰅖" No)")" = 0 ]
}

uptime_str=$(uptime -p | sed 's/^up //')
choice=$(menu "󰅐  up $uptime_str" 5 640 \
  "$(big "󰌾" Lock)" "$(big "󰤄" Suspend)" "$(big "󰍃" 'Log out')" \
  "$(big "󰜉" Reboot)" "$(big "󰐥" 'Shut down')")

case "$choice" in
  0) ~/.config/i3/scripts/lock.sh ;;
  1) ~/.config/i3/scripts/lock.sh & sleep 0.5; systemctl suspend ;;
  2) confirm "Log out"   && i3-msg exit ;;
  3) confirm "Reboot"    && systemctl reboot ;;
  4) confirm "Shut down" && systemctl poweroff ;;
esac

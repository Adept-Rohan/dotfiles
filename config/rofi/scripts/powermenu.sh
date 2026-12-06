#!/usr/bin/env bash
# powermenu.sh — lock / suspend / logout / reboot / shutdown, with confirmation for destructive ones.

theme='window { width: 360px; } listview { lines: 5; } inputbar { children: [prompt]; } mode-switcher { enabled: false; }'
uptime_str=$(uptime -p | sed 's/^up //')

lock="󰌾  Lock"
suspend="󰤄  Suspend"
logout="󰍃  Log out"
reboot="󰜉  Reboot"
shutdown="󰐥  Shut down"

choice=$(printf '%s\n' "$lock" "$suspend" "$logout" "$reboot" "$shutdown" |
  rofi -dmenu -i -p "  up $uptime_str" -theme-str "$theme")

confirm() {
  ans=$(printf 'Yes\nNo\n' | rofi -dmenu -i -p "$1?" \
    -theme-str 'window { width: 260px; } listview { lines: 2; } mode-switcher { enabled: false; }')
  [ "$ans" = "Yes" ]
}

case "$choice" in
  "$lock")     ~/.config/i3/scripts/lock.sh ;;
  "$suspend")  systemctl suspend ;;
  "$logout")   confirm "Log out"   && i3-msg exit ;;
  "$reboot")   confirm "Reboot"    && systemctl reboot ;;
  "$shutdown") confirm "Shut down" && systemctl poweroff ;;
esac

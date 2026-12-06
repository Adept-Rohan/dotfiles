#!/usr/bin/env bash
# wifi.sh — pick and connect to a Wi-Fi network with nmcli. Asks for a password when needed.

theme='window { width: 520px; } mode-switcher { enabled: false; }'
notify() { notify-send -a wifi -u low -h string:x-dunst-stack-tag:wifi "$@"; }

state=$(nmcli -t -f WIFI radio)
if [ "$state" = "enabled" ]; then toggle="󰖪  Turn Wi-Fi off"; else toggle="󰖩  Turn Wi-Fi on"; fi

notify "󰤨  Scanning…"
# one row per SSID: IN-USE:SIGNAL:SECURITY:SSID  (nmcli escapes ':' inside SSIDs as '\:')
rows=$(nmcli -t -e yes -f IN-USE,SIGNAL,SECURITY,SSID device wifi list --rescan yes 2>/dev/null |
  sed 's/\\:/\x1f/g' | awk -F: '$4!="" && !seen[$4]++')
ssids=$(printf '%s\n' "$rows" | cut -d: -f4- | sed 's/\x1f/:/g')
labels=$(printf '%s\n' "$rows" | sed 's/\x1f/:/g' | awk -F: '{
    ssid=$4; for (i=5;i<=NF;i++) ssid=ssid ":" $i
    icon = ($2>75)?"󰤨":($2>50)?"󰤥":($2>25)?"󰤢":"󰤟";
    lock = ($3=="" || $3=="--") ? " " : "";
    cur  = ($1=="*") ? "  (connected)" : "";
    printf "%s %s  %s%s\n", icon, lock, ssid, cur }')

idx=$(printf '%s\n%s\n%s\n' "$toggle" "󰒓  Network settings" "$labels" |
  rofi -dmenu -i -p "󰖩  Wi-Fi" -theme-str "$theme" -format i)
[ -z "$idx" ] && exit 0

case "$idx" in
  0) if [ "$state" = "enabled" ]; then nmcli radio wifi off; notify "Wi-Fi off"
     else nmcli radio wifi on; notify "Wi-Fi on"; fi; exit 0 ;;
  1) nm-connection-editor & exit 0 ;;
esac

ssid=$(printf '%s\n' "$ssids" | sed -n "$((idx - 1))p")
security=$(printf '%s\n' "$rows" | sed -n "$((idx - 1))p" | cut -d: -f3)
[ -z "$ssid" ] && exit 0

if nmcli -g NAME connection show | grep -Fxq "$ssid"; then
  nmcli connection up id "$ssid" >/dev/null 2>&1 && notify "󰤨  Connected to $ssid" || notify -u critical "Failed to connect to $ssid"
  exit 0
fi

if [ -n "$security" ] && [ "$security" != "--" ]; then
  pass=$(rofi -dmenu -password -p "  Password for $ssid" -theme-str 'window { width: 520px; } listview { lines: 0; } mode-switcher { enabled: false; }')
  [ -z "$pass" ] && exit 0
  nmcli device wifi connect "$ssid" password "$pass" >/dev/null 2>&1
else
  nmcli device wifi connect "$ssid" >/dev/null 2>&1
fi && notify "󰤨  Connected to $ssid" || notify -u critical "Failed to connect to $ssid"

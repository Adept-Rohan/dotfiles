#!/usr/bin/env bash
# bluetooth.sh — rofi Bluetooth menu: power, scan, pair, connect / disconnect.
#   bluetooth.sh           open the menu
#   bluetooth.sh --status  one-line status for polybar

theme='window { width: 480px; } mode-switcher { enabled: false; }'
notify() { notify-send -a bluetooth -u low -h string:x-dunst-stack-tag:bluetooth "$@"; }

powered()   { bluetoothctl show 2>/dev/null | grep -q 'Powered: yes'; }
connected() { bluetoothctl info "$1" 2>/dev/null | grep -q 'Connected: yes'; }
paired()    { bluetoothctl info "$1" 2>/dev/null | grep -q 'Paired: yes'; }

if [ "${1:-}" = "--status" ]; then
  # polybar: coloured icon + text
  item() { printf '%%{T2}%%{F%s}%s%%{F-}%%{T-} %s\n' "$1" "$2" "$3"; }
  if ! bluetoothctl show 2>/dev/null | grep -q 'Controller'; then
    echo ""                                   # no adapter: hide module
  elif ! powered; then
    item "#6c7086" "󰂲" "%%{F#6c7086}Off%%{F-}"
  else
    name=$(bluetoothctl devices Connected 2>/dev/null | head -1 | cut -d' ' -f3-)
    if [ -n "$name" ]; then item "#89b4fa" "󰂱" "${name:0:14}"; else item "#89b4fa" "󰂯" "On"; fi
  fi
  exit 0
fi

while true; do
  if powered; then power="󰂲  Turn Bluetooth off"; else power="󰂯  Turn Bluetooth on"; fi

  macs=() labels=()
  if powered; then
    while read -r _ mac name; do
      [ -z "$mac" ] && continue
      macs+=("$mac")
      if connected "$mac"; then labels+=("󰂱  $name  (connected)")
      elif paired "$mac";  then labels+=("󰂯  $name")
      else                      labels+=("󰂳  $name  (new — pair)"); fi
    done < <(bluetoothctl devices 2>/dev/null | sort -u -k2,2)
  fi

  idx=$(printf '%s\n' "$power" "󰑐  Scan for devices" "󰒓  Bluetooth manager" "${labels[@]}" |
    rofi -dmenu -i -p "󰂯  Bluetooth" -theme-str "$theme" -format i)
  [ -z "$idx" ] && exit 0

  case "$idx" in
    0) if powered; then bluetoothctl power off >/dev/null; notify "󰂲  Bluetooth off"
       else rfkill unblock bluetooth 2>/dev/null; bluetoothctl power on >/dev/null; notify "󰂯  Bluetooth on"; fi
       continue ;;
    1) powered || bluetoothctl power on >/dev/null
       notify "󰑐  Scanning for 10 seconds… put your device in pairing mode"
       bluetoothctl --timeout 10 scan on >/dev/null 2>&1
       continue ;;
    2) blueman-manager & exit 0 ;;
  esac

  mac=${macs[$((idx - 3))]}
  name=$(bluetoothctl info "$mac" | sed -n 's/^\s*Name: //p')
  if connected "$mac"; then
    bluetoothctl disconnect "$mac" >/dev/null && notify "󰂲  Disconnected $name"
  else
    if ! paired "$mac"; then
      notify "󰂳  Pairing with $name…"
      bluetoothctl --timeout 20 pair "$mac" >/dev/null 2>&1
      bluetoothctl trust "$mac" >/dev/null 2>&1
    fi
    if bluetoothctl --timeout 15 connect "$mac" 2>&1 | grep -q 'Connection successful'; then
      notify "󰂱  Connected to $name"
    else
      notify -u critical "Could not connect to $name" "Is it on and in range? For new devices, use pairing mode."
    fi
  fi
  exit 0
done

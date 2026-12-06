#!/usr/bin/env bash
# brightness.sh up|down — change backlight and show a dunst progress bar
case "${1:-}" in
  up)   brightnessctl -q set +5% ;;
  down) brightnessctl -q set 5%- ;;
  *) echo "usage: $0 up|down" >&2; exit 1 ;;
esac
pct=$(( $(brightnessctl get) * 100 / $(brightnessctl max) ))
notify-send -a brightness -u low -h string:x-dunst-stack-tag:brightness -h "int:value:$pct" "󰃠  Brightness ${pct}%"

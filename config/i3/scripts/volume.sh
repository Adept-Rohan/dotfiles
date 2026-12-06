#!/usr/bin/env bash
# volume.sh up|down|mute|micmute — change volume and show a dunst progress bar
set -u
case "${1:-}" in
  up)      pactl set-sink-mute @DEFAULT_SINK@ 0; pactl set-sink-volume @DEFAULT_SINK@ +5% ;;
  down)    pactl set-sink-volume @DEFAULT_SINK@ -5% ;;
  mute)    pactl set-sink-mute @DEFAULT_SINK@ toggle ;;
  micmute) pactl set-source-mute @DEFAULT_SOURCE@ toggle
           state=$(pactl get-source-mute @DEFAULT_SOURCE@ | awk '{print $2}')
           [ "$state" = yes ] && msg="Microphone muted" || msg="Microphone on"
           notify-send -a volume -u low -h string:x-dunst-stack-tag:mic "$msg"
           exit 0 ;;
  *) echo "usage: $0 up|down|mute|micmute" >&2; exit 1 ;;
esac

vol=$(pactl get-sink-volume @DEFAULT_SINK@ | grep -o '[0-9]*%' | head -1 | tr -d '%')
if pactl get-sink-mute @DEFAULT_SINK@ | grep -q yes; then
  notify-send -a volume -u low -i notification-audio-volume-muted -h string:x-dunst-stack-tag:volume "Muted"
else
  if   [ "$vol" -ge 66 ]; then icon=high
  elif [ "$vol" -ge 33 ]; then icon=medium
  else icon=low; fi
  notify-send -a volume -u low -i "notification-audio-volume-$icon" -h string:x-dunst-stack-tag:volume -h "int:value:$vol" "Volume ${vol}%"
fi

#!/usr/bin/env bash
# audio.sh — pick the sound output (speakers, headphones, Bluetooth, HDMI…) or open the mixer.

theme='window { width: 560px; } mode-switcher { enabled: false; }'
default=$(pactl get-default-sink)

names=() labels=()
while IFS=$'\t' read -r name desc; do
  names+=("$name")
  if [ "$name" = "$default" ]; then labels+=("󰓃  $desc  (active)"); else labels+=("󰓃  $desc"); fi
done < <(pactl -f json list sinks 2>/dev/null | python3 -I -c '
import json,sys
for s in json.load(sys.stdin): print(s["name"]+"\t"+s["description"])')

idx=$(printf '%s\n' "󰒓  Open volume mixer" "${labels[@]}" |
  rofi -dmenu -i -p "󰕾  Output" -theme-str "$theme" -format i)
[ -z "$idx" ] && exit 0
if [ "$idx" = 0 ]; then pavucontrol & exit 0; fi

sink=${names[$((idx - 1))]}
pactl set-default-sink "$sink"
# move anything already playing to the new output
pactl list short sink-inputs | cut -f1 | xargs -r -I{} pactl move-sink-input {} "$sink"
notify-send -a volume -u low -h string:x-dunst-stack-tag:volume "󰓃  ${labels[$((idx - 1))]#󰓃  }"

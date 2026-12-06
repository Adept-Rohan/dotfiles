#!/usr/bin/env bash
# battery.sh — battery notifications and details.
#   battery.sh --watch   background watcher (started by i3): notifies on plug / unplug /
#                        full, and warns at 20 % and 10 %
#   battery.sh --info    one notification with charge, time left, power draw and health

bat=$(ls /sys/class/power_supply 2>/dev/null | grep -m1 '^BAT') || exit 0
[ -n "$bat" ] || exit 0
sys=/sys/class/power_supply/$bat
dev=$(upower -e 2>/dev/null | grep -m1 "$bat")

up() {  # up <field>  → value from `upower -i`, e.g. up "time to empty"
  upower -i "$dev" 2>/dev/null | awk -F': +' -v k="$1" '{ sub(/^ +/, "", $1) } $1 == k { print $2; exit }'
}

notify() {  # notify <icon> <frame colour> <urgency> <summary> [body]
  notify-send -a battery -u "$3" -i "$1" -h string:x-dunst-stack-tag:battery \
    -h string:frcolor:"$2" -h string:hlcolor:"$2" -h "int:value:$(cat "$sys/capacity")" "$4" "${5:-}"
}

time_left() {  # "1.2 hours" → "1h 12m"
  local t; t=$(up "time to $1"); [ -z "$t" ] && return
  awk -v t="$t" 'BEGIN { split(t, a, " "); v = a[1]; u = a[2]
    m = (u ~ /hour/) ? v * 60 : (u ~ /minute/) ? v : v / 60
    h = int(m / 60); m = int(m % 60)
    if (h > 0) printf "%dh %02dm", h, m; else printf "%dm", m }'
}

info() {
  local pct status rate health body t
  pct=$(cat "$sys/capacity"); status=$(cat "$sys/status")
  rate=$(up "energy-rate"); health=$(up "capacity" | cut -d. -f1)
  case "$status" in
    Charging)       t=$(time_left full);  sum="󱐋  Charging · $pct%";  body="${t:+Full in $t}"; icon=battery-good-charging; col="#a6e3a1" ;;
    Full)           sum="󰚥  Fully charged · $pct%"; body="Plugged in"; icon=battery-full-charging; col="#94e2d5" ;;
    "Not charging") sum="󰚥  Plugged in · $pct%"; body="Not charging (battery protection limit)"; icon=ac-adapter; col="#94e2d5" ;;
    *)              t=$(time_left empty); sum="󰁾  On battery · $pct%"; body="${t:+About $t left}"; icon=battery-good; col="#f9e2af" ;;
  esac
  rate=$(LC_ALL=C printf '%.1f' "${rate%% *}" 2>/dev/null)
  [ -n "$rate" ] && [ "$rate" != "0.0" ] && body+="${body:+\n}Power draw $rate W"
  [ -n "$health" ] && body+="${body:+\n}󰋑  Health $health% of original capacity"
  notify "$icon" "$col" low "$sum" "$(printf '%b' "$body")"
}

watch() {
  # one watcher only: replace any previous one (i3 re-runs this on every restart)
  local pidfile="${XDG_RUNTIME_DIR:-/tmp}/battery-watch.pid"
  [ -f "$pidfile" ] && kill "$(cat "$pidfile")" 2>/dev/null
  echo $$ > "$pidfile"

  local last warned=100
  last=$(cat "$sys/status")
  while sleep 3; do
    local status pct t
    status=$(cat "$sys/status"); pct=$(cat "$sys/capacity")

    if [ "$status" != "$last" ]; then
      sleep 2  # give upower a moment to produce time estimates
      case "$status" in
        Charging)       t=$(time_left full)
                        notify battery-good-charging "#a6e3a1" low "󱐋  Charging · $pct%" "${t:+Full in $t}" ;;
        Full)           notify battery-full-charging "#94e2d5" normal "󰚥  Fully charged" "You can unplug the charger" ;;
        "Not charging") notify ac-adapter "#94e2d5" low "󰚥  Plugged in · $pct%" "Not charging (battery protection limit)" ;;
        Discharging)    t=$(time_left empty)
                        notify battery-good "#f9e2af" low "󰁾  On battery · $pct%" "${t:+About $t left}" ;;
      esac
      last=$status
    fi

    if [ "$status" = Discharging ]; then
      if   [ "$pct" -le 10 ] && [ "$warned" -gt 10 ]; then
        notify battery-caution "#f38ba8" critical "󰂃  Battery critical · $pct%" "Plug in now — the laptop will shut down soon"; warned=10
      elif [ "$pct" -le 20 ] && [ "$warned" -gt 20 ]; then
        notify battery-low "#fab387" normal "󰂃  Battery low · $pct%" "Plug in the charger soon"; warned=20
      fi
    else
      warned=100
    fi
  done
}

case "${1:-}" in
  --watch) watch ;;
  --info)  info ;;
  *) echo "usage: $0 --watch | --info" >&2; exit 1 ;;
esac

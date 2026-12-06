#!/usr/bin/env bash
# launch.sh — (re)start polybar on every monitor, detecting this machine's hardware.

polybar-msg cmd quit >/dev/null 2>&1
killall -q polybar
while pgrep -u "$UID" -x polybar >/dev/null; do sleep 0.2; done

# Hardware detection: modules only appear when the hardware exists.
BAT=$(ls /sys/class/power_supply 2>/dev/null | grep -m1 '^BAT')
ADAPTER=$(ls /sys/class/power_supply 2>/dev/null | grep -m1 -E '^(AC|ADP|ACAD)')
BACKLIGHT=$(ls /sys/class/backlight 2>/dev/null | head -1)
WLAN=$(ls /sys/class/net 2>/dev/null | grep -m1 '^wl')
export BAT ADAPTER BACKLIGHT WLAN
export BAT_MODULE=${BAT:+battery}
export BL_MODULE=${BACKLIGHT:+backlight}
if [ -n "$WLAN" ]; then export NET_MODULE=network; else export NET_MODULE=wired; fi

for m in $(polybar --list-monitors | cut -d: -f1); do
  MONITOR=$m polybar --reload main 2>>"${XDG_RUNTIME_DIR:-/tmp}/polybar-$m.log" &
done
disown -a

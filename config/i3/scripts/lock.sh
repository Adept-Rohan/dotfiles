#!/usr/bin/env bash
# lock.sh — never start two lockers; pause media first
pgrep -x i3lock >/dev/null && exit 0
playerctl -a pause 2>/dev/null
dunstctl set-paused true 2>/dev/null
i3lock --nofork --ignore-empty-password --show-failed-attempts -c 1e1e2e
dunstctl set-paused false 2>/dev/null

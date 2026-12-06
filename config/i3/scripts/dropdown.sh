#!/usr/bin/env bash
# dropdown.sh — Quake-style terminal. First press starts it, later presses toggle it.
if xdotool search --classname '^dropdown$' >/dev/null 2>&1; then
  i3-msg -q '[class="dropdown"] scratchpad show, move position center'
else
  kitty --class dropdown --name dropdown &
  # the for_window rule in i3 config parks it in the scratchpad; show it once it exists
  for _ in $(seq 1 30); do
    xdotool search --classname '^dropdown$' >/dev/null 2>&1 && break
    sleep 0.1
  done
  sleep 0.1
  i3-msg -q '[class="dropdown"] scratchpad show, move position center'
fi

#!/usr/bin/env bash
# gaps-toggle.sh — flip between the configured gaps and zero gaps on the current workspace
state="${XDG_RUNTIME_DIR:-/tmp}/i3-gaps-off"
if [ -f "$state" ]; then
  i3-msg -q 'gaps inner current set 8; gaps outer current set 2'
  rm -f "$state"
else
  i3-msg -q 'gaps inner current set 0; gaps outer current set 0'
  touch "$state"
fi

#!/usr/bin/env bash
# lock.sh — lock the screen.
#
#   lock.sh           lock now (keybinding / power menu). With xss-lock running this goes
#                     through it (`xset s activate`), as XSecureLock recommends, so the two
#                     never fight; otherwise it starts the locker directly.
#   lock.sh --locker  the locker itself (what xss-lock runs on idle, suspend, or activate)
#
# Locker: XSecureLock — blurred background (lock-image.py + lock-saver.sh); when you type,
# a dark prompt with live date/time, your username and one * per character.
# Falls back to i3lock if XSecureLock is not installed.
here="$(dirname "$(readlink -f "$0")")"

if [ "${1:-}" != "--locker" ]; then
  if pgrep -x xss-lock >/dev/null; then xset s activate; else exec "$0" --locker; fi
  exit 0
fi

pgrep -x xsecurelock >/dev/null && exit 0
pgrep -x i3lock >/dev/null && exit 0

img="${XDG_RUNTIME_DIR:-/tmp}/lock-screen.png"     # private tmpfs, removed after unlock
python3 -I "$here/lock-image.py" "$img" 2>/dev/null || rm -f "$img"

playerctl -a pause 2>/dev/null
dunstctl set-paused true 2>/dev/null

if command -v xsecurelock >/dev/null; then
  export LOCK_IMAGE="$img"
  export XSECURELOCK_SAVER="$here/lock-saver.sh"
  export XSECURELOCK_PASSWORD_PROMPT=asterisks        # one * per typed character
  export XSECURELOCK_DISCARD_FIRST_KEYPRESS=0          # the first key already counts
  export XSECURELOCK_SHOW_DATETIME=1
  export XSECURELOCK_DATETIME_FORMAT='%A, %d %B  ·  %I:%M %p'
  export XSECURELOCK_SHOW_USERNAME=1
  export XSECURELOCK_SHOW_HOSTNAME=0
  export XSECURELOCK_SHOW_KEYBOARD_LAYOUT=0
  export XSECURELOCK_SINGLE_AUTH_WINDOW=1
  export XSECURELOCK_FONT='JetBrainsMono Nerd Font:style=Bold:size=14'
  export XSECURELOCK_AUTH_BACKGROUND_COLOR='#1e1e2e'
  export XSECURELOCK_AUTH_FOREGROUND_COLOR='#cba6f7'
  export XSECURELOCK_AUTH_WARNING_COLOR='#f38ba8'
  export XSECURELOCK_BLANK_TIMEOUT=300                 # screen off after 5 min locked
  xsecurelock
else
  if [ -f "$img" ]; then bg=(-i "$img"); else bg=(-c 1e1e2e); fi
  i3lock --nofork --ignore-empty-password --show-failed-attempts "${bg[@]}"
fi

dunstctl set-paused false 2>/dev/null
rm -f "$img"

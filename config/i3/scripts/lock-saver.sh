#!/usr/bin/env bash
# lock-saver.sh — XSecureLock "saver": shows the blurred lock image in the lock window.
# XSecureLock passes the window in $XSCREENSAVER_WINDOW; lock.sh passes the image in $LOCK_IMAGE.
if [ -f "${LOCK_IMAGE:-}" ] && command -v mpv >/dev/null; then
  exec mpv --no-config --no-input-terminal --really-quiet --no-stop-screensaver --no-audio \
    --no-osc --no-osd-bar --osd-level=0 --wid="$XSCREENSAVER_WINDOW" \
    --image-display-duration=inf --keepaspect=no "$LOCK_IMAGE"
fi
# no image or no mpv: plain dark screen (the lock window is already blank)
exec sleep infinity

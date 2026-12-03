#!/bin/sh
# Toggle the Wuthering Waves brainrot video fullscreen, looping, instant start/stop.
FILE=/home/water/Videos/wuthering-waves-brainrot.mp4
SOCK=/run/user/1000/wuwa-brainrot.sock
if pgrep -f "$SOCK" >/dev/null 2>&1; then
  pkill -f "$SOCK" 2>/dev/null
  rm -f "$SOCK"
else
  setsid mpv --no-config --no-resume-playback --hwdec=no --fs --loop-file=inf \
    --input-ipc-server="$SOCK" "$FILE" </dev/null >/dev/null 2>&1 &
fi

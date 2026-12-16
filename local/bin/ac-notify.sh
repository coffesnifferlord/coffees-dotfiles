#!/usr/bin/env bash
# Notify on AC charger plug/unplug. Runs as a user systemd service.
set -u

AC=/sys/class/power_supply/AC/online
BAT=/sys/class/power_supply/BAT0/capacity

state=$(cat "$AC" 2>/dev/null || echo unknown)

stdbuf -oL udevadm monitor --udev --subsystem-match=power_supply 2>/dev/null |
while IFS= read -r _line; do
  new=$(cat "$AC" 2>/dev/null || echo unknown)
  [ "$new" = "$state" ] && continue
  state=$new
  pct=$(cat "$BAT" 2>/dev/null || echo "?")
  if [ "$new" = 1 ]; then
    notify-send -i ac-adapter -u normal "Charger plugged in" "Battery at ${pct}% - charging"
  else
    notify-send -i battery -u normal "Charger unplugged" "Running on battery at ${pct}%"
  fi
done

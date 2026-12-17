#!/usr/bin/env bash
# Restart the Lumen LuaTools sidecar when Steam publishes a new CEF port.
# A fresh Lumen process attaches reliably; a long-lived one can miss the new
# Steam session and leave the patch inactive even though Steam is running.
set -u

CONTRACT="$HOME/.local/share/Lumen/cef_port"
last=$(stat -c %Y "$CONTRACT" 2>/dev/null || echo 0)

while true; do
  stamp=$(stat -c %Y "$CONTRACT" 2>/dev/null || echo 0)
  if [ "$stamp" != "0" ] && [ "$stamp" != "$last" ]; then
    last=$stamp
    if pgrep -x steamwebhelper >/dev/null 2>&1; then
      systemctl --user restart lumen.service >/dev/null 2>&1 || true
    fi
  fi
  sleep 2
done

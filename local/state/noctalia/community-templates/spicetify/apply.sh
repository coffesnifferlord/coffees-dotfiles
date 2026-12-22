#!/usr/bin/env bash
# Patch Spotify only when the generated palette actually changed.
set -euo pipefail
INI="${XDG_CONFIG_HOME:-$HOME/.config}/spicetify/Themes/NoctaliaCompact/color.ini"
MARK="${XDG_CACHE_HOME:-$HOME/.cache}/noctalia/spicetify-colors.seen"
[ -f "$INI" ] || exit 0
H=$(sha256sum "$INI" | cut -d' ' -f1)
if [ -f "$MARK" ] && [ "$(cat "$MARK")" = "$H" ]; then
    exit 0
fi
mkdir -p "$(dirname "$MARK")"
spicetify -q apply --no-restart
printf '%s' "$H" > "$MARK"

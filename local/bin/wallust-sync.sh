#!/usr/bin/env bash
# Generate a wallust palette from the current Noctalia wallpaper.
# Runs detached from the wallpaper_changed hook; flock serializes rapid changes.
set -eu

STATE="$HOME/.local/state/noctalia/settings.toml"
LOCK="$HOME/.cache/noctalia/wallust-sync.lock"
mkdir -p "$(dirname "$LOCK")"
exec 9>"$LOCK"
flock -w 20 9 || exit 0

wall="${1:-${NOCTALIA_WALLPAPER_PATH:-}}"
if [ -z "$wall" ] && [ -f "$STATE" ]; then
  wall=$(python3 - "$STATE" <<'PY'
import sys, tomllib
with open(sys.argv[1], 'rb') as f:
    d = tomllib.load(f)
wp = d.get('wallpaper', {})
for m, vv in (wp.get('monitors') or {}).items():
    if isinstance(vv, dict) and vv.get('path'):
        print(vv['path']); raise SystemExit
for k in ('last', 'default'):
    p = (wp.get(k) or {}).get('path')
    if p:
        print(p); raise SystemExit
PY
) || true
fi

if [ -z "$wall" ] || [ ! -f "$wall" ]; then
  echo "wallust-sync: wallpaper not found: $wall" >&2
  exit 0
fi

wallust run "$wall" >/dev/null 2>&1 || {
  echo "wallust-sync: wallust failed" >&2
  exit 0
}
echo "wallust-sync: updated from $(basename "$wall")"

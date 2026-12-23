#!/usr/bin/env bash
# Noctalia-native palette selection based on wallpaper saturation.
#   grayscale wallpaper -> m3-monochrome (Noctalia's own scheme)
#   colored wallpaper   -> m3-content
set -eu

STATE="$HOME/.local/state/noctalia/settings.toml"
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

[ -f "$wall" ] || { echo "auto-scheme: wallpaper not found: $wall" >&2; exit 0; }

sat=$(python3 - "$wall" <<'PY' 2>/dev/null
import sys
from PIL import Image
im = Image.open(sys.argv[1]).convert('RGB').resize((160, 90))
px = im.get_flattened_data()
# Mean chroma (max-min per pixel): near 0 for black-and-white art whatever
# its brightness. HSV saturation is not used: almost-black pixels report a
# huge saturation for a tiny tint, so dark monochrome walls looked colorful.
n = len(px)
print(f"{sum(max(p) - min(p) for p in px) / n / 255:.4f}")
PY
) || { echo "auto-scheme: saturation check failed" >&2; exit 0; }

if awk -v s="$sat" 'BEGIN { exit !(s < 0.11) }'; then
  scheme="m3-monochrome"
else
  scheme="m3-content"
fi
noctalia msg color-scheme-set wallpaper "$scheme" >/dev/null 2>&1 || true
echo "auto-scheme: saturation=$sat -> $scheme"

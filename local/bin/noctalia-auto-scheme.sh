#!/usr/bin/env bash
# Noctalia-native palette selection based on wallpaper chroma and tint coverage.
#   monochrome wallpaper -> m3-monochrome (Noctalia's own scheme)
#   tinted/muted-color wallpaper (e.g. purple) -> m3-content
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

metrics=$(python3 - "$wall" <<'PY' 2>/dev/null
import sys
from PIL import Image
im = Image.open(sys.argv[1]).convert('RGB').resize((160, 90))
px = im.get_flattened_data()
# Mean chroma and tinted-pixel coverage, both from (max-min)/255:
# - HSV saturation is unusable on dark art (near-black pixels with a tiny
#   tint report huge saturation).
# - Mean chroma alone is too low for muted purple/blue artwork that is
#   genuinely tinted across most of the image, so it got forced to grayscale.
# Truly monochrome walls have either near-zero mean chroma or almost no
# pixels with a visible tint; muted purple walls have high tinted coverage.
n = len(px)
chroma = [(max(p) - min(p)) / 255 for p in px]
mean = sum(chroma) / n
coverage = sum(1 for c in chroma if c > 0.06) / n
print(f"{mean:.4f} {coverage:.4f}")
PY
) || { echo "auto-scheme: color check failed" >&2; exit 0; }

read -r chroma coverage <<< "$metrics"
mono=$(awk -v c="$chroma" -v f="$coverage" 'BEGIN { print (c < 0.02 || f < 0.15) ? 1 : 0 }')
if [ "$mono" = 1 ]; then
  scheme="m3-monochrome"
else
  scheme="m3-content"
fi
noctalia msg color-scheme-set wallpaper "$scheme" >/dev/null 2>&1 || true
echo "auto-scheme: chroma=$chroma tinted=$coverage -> $scheme"

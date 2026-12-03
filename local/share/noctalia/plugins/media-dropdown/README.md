# Media Dropdown

Click the media title in your Noctalia bar and a panel drops down with the album
art, track info, a seek bar and previous / play-pause / next buttons. It follows
the shell's active MPRIS player (limusic, Spotify, Firefox, mpv, ...) and uses
your theme's colours.

## Requirements

- Noctalia **v5.5.0 or newer** (plugin API 51 - `noctalia.mediaPlayer()`).
- Optional: `playerctl` for the seek bar. Without it the plugin falls back to
  `busctl` (part of systemd); with neither, the bar is a read-only progress bar.

## Install

```sh
mkdir -p ~/.local/share/noctalia/plugins
cp -r media-dropdown ~/.local/share/noctalia/plugins/
noctalia msg plugins enable water/media-dropdown
```

`.luau` edits hot-reload; after changing `plugin.toml`, disable and re-enable
the plugin.

## Use it

**Option A - keep your existing `media` bar widget** and make left click open the
dropdown, in `~/.config/noctalia/config.toml`:

```toml
[widget.media.actions]
left = "panel-toggle water/media-dropdown:player"
```

**Option B - use this plugin's own title widget.** Add `water/media-dropdown:title`
from the bar editor (or `type = "water/media-dropdown:title"` by hand). Left click
opens the dropdown, right click toggles play/pause, and it dims while paused.

**Keybind** (any compositor): `noctalia msg panel-toggle water/media-dropdown:player`

## Settings

Settings -> Plugins -> gear on the plugin row:

| Setting | Default | |
| --- | --- | --- |
| Album art size | 300 | cover width/height in px (160-320) |
| Show album name | on | album line under the artist |

Title widget (edited where the widget is configured): maximum title length (48),
play/pause icon before the title (off). Placement (attached / floating, position,
open near click) is on the plugin row too; the default is attached to the bar and
opened under the clicked widget.

## Notes

- Remote covers (Spotify, browsers) are downloaded once to the plugin data
  directory and reused; the cache is cleared when it passes 60 files. `file://`
  covers are used in place.
- Buttons use Tabler glyph names kept in the `GLYPH` table at the top of
  `panel.luau`. If an icon renders blank, that is the one place to change.
- Controls call `noctalia msg media ...` (falling back to `playerctl`).

MIT licensed.

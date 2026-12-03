--!nonstrict
-- Bar widget: the current track as "Title - Artist". Left click opens the
-- Media Dropdown panel (also bound in plugin.toml); right click toggles playback.

local PANEL_ID = "water/media-dropdown:player"

local MAX_LENGTH = math.max(noctalia.getConfig("max_length") or 48, 4)
local SHOW_GLYPH = noctalia.getConfig("show_glyph") == true

-- Cut by characters, not bytes, so multi-byte titles never split mid-glyph.
local function ellipsize(text, max)
  local len = utf8.len(text)
  if len == nil or len <= max then
    return text
  end
  return string.sub(text, 1, utf8.offset(text, max) - 1) .. "\u{2026}"
end

local function joinArtists(artists)
  if type(artists) ~= "table" then
    return ""
  end
  return table.concat(artists, ", ")
end

function update()
  local p = noctalia.mediaPlayer()
  if p == nil or p.title == nil or p.title == "" then
    barWidget.setVisible(false)
    return
  end
  barWidget.setVisible(true)

  local artist = joinArtists(p.artists)
  local text = p.title
  if artist ~= "" then
    text = text .. " - " .. artist
  end
  barWidget.setText(ellipsize(text, MAX_LENGTH))

  local playing = (p.status == "Playing")
  barWidget.setColor(playing and "on_surface" or "on_surface_variant")
  if SHOW_GLYPH then
    barWidget.setGlyph(playing and "player-play" or "player-pause")
  end

  local rows = { { noctalia.tr("widget.tooltip.player"), p.identity or "" } }
  if p.album ~= nil and p.album ~= "" then
    rows[#rows + 1] = { noctalia.tr("widget.tooltip.album"), p.album }
  end
  barWidget.setTooltip(rows)
end

function onClick()
  noctalia.togglePanel(PANEL_ID)
end

noctalia.setUpdateInterval(500)

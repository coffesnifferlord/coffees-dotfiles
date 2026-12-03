--!nonstrict
-- Media Dropdown: album art, seek bar and transport controls for the shell's
-- active MPRIS player, in a panel that drops down from the bar.

-- Tabler glyph names. If a button renders blank, this is the one place to fix it.
local GLYPH = {
  prev  = "player-skip-back",
  next  = "player-skip-forward",
  play  = "player-play",
  pause = "player-pause",
  note  = "music",
  list  = "list",
  stop  = "player-stop",
}

local UPDATE_MS = 250        -- how often the panel re-reads the player
local OPTIMISTIC_MS = 1200   -- show the toggled play/pause icon this long after a click
local SEEK_HOLD_MS = 2000    -- keep the seek target on screen until the player catches up
local ART_CACHE_LIMIT = 60   -- downloaded covers kept on disk before the cache is cleared

local showPlayers = false
local mediaPlayers = {}

local ART_SIZE = noctalia.getConfig("art_size") or 96
local TEXT_WIDTH = 190
local SHOW_ALBUM = noctalia.getConfig("show_album")
if SHOW_ALBUM == nil then
  SHOW_ALBUM = false
end

local HAS_NOCTALIA = noctalia.commandExists("noctalia")
local HAS_PLAYERCTL = noctalia.commandExists("playerctl")
local SEEK_MODE = nil -- how the seek bar talks to the player; nil = read-only progress bar
if HAS_PLAYERCTL then
  SEEK_MODE = "playerctl"
elseif noctalia.commandExists("busctl") then
  SEEK_MODE = "busctl"
end

local opened = false
local lastKey = nil
local seeking = false   -- the user is dragging the seek slider
local dragSeconds = 0
local seekTarget = nil  -- { ms, untilMs } shown until the player reports the new position
local pending = nil     -- { status, untilMs } optimistic play/pause state
local artState = {}     -- cover url -> local path (string) | true (downloading) | false (failed)
local cacheDir = nil
local refresh

-- ---------------------------------------------------------------- helpers

local function tr(key)
  return noctalia.tr(key)
end

local function clamp(v, lo, hi)
  if v < lo then
    return lo
  end
  if v > hi then
    return hi
  end
  return v
end

local function fmtTime(ms)
  local total = math.floor(math.max(ms, 0) / 1000)
  local h = total // 3600
  local m = (total % 3600) // 60
  local s = total % 60
  if h > 0 then
    return string.format("%d:%02d:%02d", h, m, s)
  end
  return string.format("%d:%02d", m, s)
end

local function joinArtists(artists)
  if type(artists) ~= "table" then
    return ""
  end
  return table.concat(artists, ", ")
end

local function playerName(p)
  return (string.gsub(p.busName, "^org%.mpris%.MediaPlayer2%.", ""))
end

local function hashString(s)
  local h = 5381
  for i = 1, #s do
    h = (h * 33 + string.byte(s, i)) % 4294967296
  end
  return string.format("%08x", h)
end

-- ----------------------------------------------------------------- album art

local function ensureCacheDir()
  if cacheDir == nil then
    local dir = noctalia.pluginDataDir()
    if type(dir) == "string" then
      cacheDir = dir
    end
  end
  return cacheDir
end

local function pruneCache()
  local dir = ensureCacheDir()
  if dir == nil then
    return
  end
  local files = noctalia.listDir(dir)
  if type(files) ~= "table" or #files <= ART_CACHE_LIMIT then
    return
  end
  for _, name in ipairs(files) do
    if string.sub(name, 1, 4) == "art-" then
      noctalia.removeFile(dir .. "/" .. name)
    end
  end
end

local function localArtPath(url)
  if string.sub(url, 1, 7) == "file://" then
    local p = string.sub(url, 8)
    if string.sub(p, 1, 1) ~= "/" then -- file://localhost/path
      local slash = string.find(p, "/", 1, true)
      p = slash and string.sub(p, slash) or ""
    end
    return noctalia.string.urlDecode(p)
  end
  if string.sub(url, 1, 1) == "/" then
    return url
  end
  return nil
end

-- Returns a local image path for the cover, or nil while there is none yet.
-- Remote covers are downloaded once into the plugin data dir and reused.
local function resolveArt(url)
  if url == nil or url == "" then
    return nil
  end
  local localPath = localArtPath(url)
  if localPath ~= nil then
    if noctalia.fileExists(localPath) then
      return localPath
    end
    return nil
  end
  if string.sub(url, 1, 7) ~= "http://" and string.sub(url, 1, 8) ~= "https://" then
    return nil -- data: urls and anything else we cannot show
  end

  local state = artState[url]
  if type(state) == "string" then
    return state
  end
  if state ~= nil then
    return nil -- still downloading, or failed
  end

  local dir = ensureCacheDir()
  if dir == nil then
    artState[url] = false
    return nil
  end
  local ext = string.match(url, "%.(%a%a%a%a?)[%?#]?[^/]*$")
  ext = ext and string.lower(ext) or ""
  if ext ~= "jpg" and ext ~= "jpeg" and ext ~= "png" and ext ~= "webp" then
    ext = "jpg"
  end
  local dest = dir .. "/art-" .. hashString(url) .. "." .. ext
  if noctalia.fileExists(dest) then
    artState[url] = dest
    return dest
  end

  artState[url] = true
  local tmp = dest .. ".part"
  local accepted = noctalia.download(url, tmp, function(ok)
    if ok and noctalia.renameFile(tmp, dest) then
      artState[url] = dest
    else
      artState[url] = false
      noctalia.removeFile(tmp)
    end
    refresh(true)
  end)
  if not accepted then
    artState[url] = false
  end
  return nil
end

-- ---------------------------------------------------------------- commands

local function mediaCommand(action)
  if HAS_NOCTALIA then
    noctalia.runAsync({ "noctalia", "msg", "media", action })
  elseif HAS_PLAYERCTL then
    local map = { previous = "previous", toggle = "play-pause", next = "next" }
    noctalia.runAsync({ "playerctl", map[action] })
  end
end

local function seekTo(p, seconds)
  if SEEK_MODE == "playerctl" then
    noctalia.runAsync({ "playerctl", "-p", playerName(p), "position", string.format("%.3f", seconds) })
  elseif SEEK_MODE == "busctl" then
    local offsetUs = math.floor((seconds * 1000 - p.positionMs) * 1000 + 0.5)
    noctalia.runAsync({
      "busctl", "--user", "call", p.busName, "/org/mpris/MediaPlayer2",
      "org.mpris.MediaPlayer2.Player", "Seek", "x", string.format("%d", offsetUs),
    })
  end
end

-- ------------------------------------------------------------ media players

local function loadMediaPlayers()
  noctalia.runAsync(
    { "playerctl", "-a", "metadata", "--format", "{{playerName}}|{{status}}|{{title}}" },
    function(res)
      local list = {}
      local out = (res ~= nil and res.stdout) or ""
      for line in tostring(out):gmatch("[^\n]+") do
        local f = {}
        for part in line:gmatch("[^|]+") do
          f[#f + 1] = part
        end
        if #f >= 3 then
          list[#list + 1] = { name = f[1], status = f[2], title = f[3] }
        end
      end
      mediaPlayers = list
      refresh(true)
    end
  )
end

local function playerAction(name, action)
  noctalia.runAsync({ "playerctl", "-p", name, action }, function()
    loadMediaPlayers()
  end)
end

local function playersSection()
  if not showPlayers then
    return ui.button({
      glyph = GLYPH.list, variant = "ghost", controlSize = "sm",
      tooltip = "Playing media", onClick = "onTogglePlayers",
    })
  end

  local rows = {
    ui.button({ text = "Players", variant = "ghost", controlSize = "sm", onClick = "onTogglePlayers" }),
  }
  for _, pl in ipairs(mediaPlayers) do
    local glyph = (pl.status == "Playing") and GLYPH.pause or GLYPH.play
    rows[#rows + 1] = ui.row({ gap = 4, align = "center" }, {
      ui.label({ text = pl.name .. " - " .. pl.title, fontSize = 10, color = "fg4" }),
      ui.button({ glyph = glyph, variant = "ghost", controlSize = "sm",
        tooltip = "Play / pause", onClick = function() playerAction(pl.name, "play-pause") end }),
      ui.button({ glyph = GLYPH.stop, variant = "ghost", controlSize = "sm",
        tooltip = "Stop", onClick = function() playerAction(pl.name, "stop") end }),
    })
  end
  return ui.column({ gap = 4 }, rows)
end

local function shownStatus(p)
  if pending ~= nil then
    if noctalia.nowMs() > pending.untilMs or p.status == pending.status then
      pending = nil
    else
      return pending.status
    end
  end
  return p.status
end

-- --------------------------------------------------------------------- UI

local function artNode(path)
  if path ~= nil then
    return ui.image({
      key = "art", path = path, width = ART_SIZE, height = ART_SIZE, radius = 8, fit = "cover",
    })
  end
  return ui.column({
    key = "art-empty", width = ART_SIZE, height = ART_SIZE, radius = 8,
    fill = "surface_container_high", align = "center", justify = "center",
  }, {
    ui.glyph({ name = GLYPH.note, size = 32, color = "on_surface_variant" }),
  })
end

local function textBlock(p)
  local title = p.title
  if title == nil or title == "" then
    title = tr("panel.unknown_title")
  end
  local kids = {
    ui.label({
      key = "title", text = title, fontSize = 15, fontWeight = "bold",
      maxLines = 1, textAlign = "left", maxWidth = TEXT_WIDTH,
    }),
  }
  local artist = joinArtists(p.artists)
  if artist ~= "" then
    kids[#kids + 1] = ui.label({
      key = "artist", text = artist, fontSize = 12, color = "primary",
      maxLines = 1, textAlign = "left", maxWidth = TEXT_WIDTH,
    })
  end
  if SHOW_ALBUM and p.album ~= nil and p.album ~= "" then
    kids[#kids + 1] = ui.label({
      key = "album", text = p.album, fontSize = 10, color = "on_surface_variant",
      maxLines = 1, textAlign = "left", maxWidth = TEXT_WIDTH,
    })
  end
  return ui.column({ gap = 2, align = "start" }, kids)
end

local function timeLabel(key, ms)
  return ui.label({ key = key, text = fmtTime(ms), fontSize = 12, color = "on_surface_variant" })
end

local function progressBlock(p, posMs)
  local len = p.lengthMs or 0
  if len <= 0 then -- live stream or unknown length: just show elapsed time
    return ui.row({ justify = "center" }, { timeLabel("elapsed", posMs) })
  end
  local bar
  if SEEK_MODE ~= nil then
    bar = ui.slider({
      key = "seek", min = 0, max = len / 1000, step = 0.1,
      value = clamp(posMs, 0, len) / 1000, controlSize = "sm",
      onChange = "onSeekChange", onDragEnd = "onSeekEnd",
    })
  else
    bar = ui.progress({
      key = "seekbar", progress = clamp(posMs / len, 0, 1),
      fill = "primary", track = "surface_container_high", height = 4, radius = 2,
    })
  end
  return ui.column({ gap = 2 }, {
    bar,
    ui.row({ justify = "space_between" }, { timeLabel("elapsed", posMs), timeLabel("length", len) }),
  })
end

local function controls(status)
  local playing = (status == "Playing")
  return ui.row({ gap = 10, justify = "center", align = "center" }, {
    ui.button({
      key = "prev", glyph = GLYPH.prev, glyphSize = 18, variant = "ghost", controlSize = "lg",
      tooltip = tr("panel.previous"), onClick = "onPrevious",
    }),
    ui.button({
      key = "toggle", glyph = playing and GLYPH.pause or GLYPH.play, glyphSize = 22,
      variant = "primary", width = 44, height = 44,
      tooltip = playing and tr("panel.pause") or tr("panel.play"), onClick = "onPlayPause",
    }),
    ui.button({
      key = "next", glyph = GLYPH.next, glyphSize = 18, variant = "ghost", controlSize = "lg",
      tooltip = tr("panel.next"), onClick = "onNext",
    }),
  })
end

local function emptyTree()
  return ui.column({ gap = 8, align = "center", paddingV = 16 }, {
    ui.glyph({ name = GLYPH.note, size = 36, color = "on_surface_variant" }),
    ui.label({ key = "idle-title", text = tr("panel.nothing_playing"), fontSize = 15, fontWeight = "bold" }),
    ui.label({
      key = "idle-hint", text = tr("panel.nothing_hint"), fontSize = 11,
      color = "on_surface_variant", textAlign = "center", maxWidth = ART_SIZE,
    }),
    playersSection(),
  })
end

local function playerTree(p, posMs, status, artPath)
  return ui.column({ gap = 6 }, {
    ui.row({ gap = 10, align = "center" }, {
      artNode(artPath),
      textBlock(p),
    }),
    progressBlock(p, posMs),
    controls(status),
    playersSection(),
  })
end

-- ----------------------------------------------------------------- refresh

-- Re-reads the player and re-renders only when something visible changed.
refresh = function(force)
  if not opened then
    return
  end
  local p = noctalia.mediaPlayer()
  if p == nil then
    if force or lastKey ~= "idle" then
      lastKey = "idle"
      panel.render(emptyTree())
    end
    return
  end

  local now = noctalia.nowMs()
  local posMs = p.positionMs or 0
  if seeking then
    posMs = dragSeconds * 1000
  elseif seekTarget ~= nil then
    if now > seekTarget.untilMs or math.abs(posMs - seekTarget.ms) < 1500 then
      seekTarget = nil
    else
      posMs = seekTarget.ms
    end
  end

  local status = shownStatus(p)
  local artPath = resolveArt(p.artUrl)
  local key = table.concat({
    p.title or "", joinArtists(p.artists), p.album or "", status, artPath or "-",
    tostring(math.floor(posMs / UPDATE_MS)), tostring(p.lengthMs or 0), tostring(seeking),
    tostring(showPlayers),
    (function()
      local parts = {}
      for _, pl in ipairs(mediaPlayers) do
        parts[#parts + 1] = pl.name .. pl.status .. pl.title
      end
      return table.concat(parts, ",")
    end)(),
  }, "|")
  if not force and key == lastKey then
    return
  end
  lastKey = key
  panel.render(playerTree(p, posMs, status, artPath))
end

-- --------------------------------------------------------------- callbacks

function onOpen()
  opened = true
  lastKey = nil
  seeking = false
  seekTarget = nil
  for url, state in pairs(artState) do
    if state == false then
      artState[url] = nil -- retry covers that failed earlier
    end
  end
  loadMediaPlayers()
  refresh(true)
end

function onClose()
  opened = false
  seeking = false
  seekTarget = nil
end

function update()
  refresh(false)
end

function onTogglePlayers()
  showPlayers = not showPlayers
  if showPlayers then
    loadMediaPlayers()
  end
  refresh(true)
end

function onPrevious()
  mediaCommand("previous")
end

function onNext()
  mediaCommand("next")
end

function onPlayPause()
  local p = noctalia.mediaPlayer()
  if p ~= nil then
    local nextStatus = (shownStatus(p) == "Playing") and "Paused" or "Playing"
    pending = { status = nextStatus, untilMs = noctalia.nowMs() + OPTIMISTIC_MS }
  end
  mediaCommand("toggle")
  refresh(true)
end

function onSeekChange(value)
  seeking = true
  dragSeconds = tonumber(value) or dragSeconds
  refresh(true)
end

function onSeekEnd(value)
  local target = tonumber(value) or dragSeconds
  seeking = false
  local p = noctalia.mediaPlayer()
  if p ~= nil then
    seekTo(p, target)
    seekTarget = { ms = target * 1000, untilMs = noctalia.nowMs() + SEEK_HOLD_MS }
  end
  refresh(true)
end

-- -------------------------------------------------------------------- init

noctalia.setUpdateInterval(UPDATE_MS)
pruneCache()

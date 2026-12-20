--!nonstrict
-- Bold card clock: big time over uppercase date, on a rounded dark card.

local function render()
  local color = noctalia.getConfig("color") or "#ffffff"
  local font = noctalia.getConfig("font_family")
  if font == "" then font = nil end
  local timeSize = tonumber(noctalia.getConfig("time_size")) or 34
  local dateSize = tonumber(noctalia.getConfig("date_size")) or 20
  local cardColor = noctalia.getConfig("card_color") or "transparent"
  local radius = tonumber(noctalia.getConfig("card_radius")) or 14
  local padding = tonumber(noctalia.getConfig("padding")) or 14
  local shadow = noctalia.getConfig("shadow")
  if shadow == nil then shadow = true end
  -- "transparent" (or a 0 alpha) means draw the text straight on the wallpaper.
  local transparent = cardColor == "transparent" or cardColor == "none" or cardColor == ""
    or string.match(cardColor, "/0$") ~= nil or string.match(cardColor, "#%x%x%x%x%x%x%x%x$") ~= nil

  local time = noctalia.formatTime("{:%I:%M %p}")
  local date = noctalia.formatTime("{:%a %d %b}"):upper()

  local box = { gap = 4, align = "center", padding = padding }
  if not transparent then
    box.fill = cardColor
    box.radius = radius
  end
  -- Noctalia's built-in label shadow has a fixed, barely visible offset.
  -- Stack a few very faint, 1-2 px offset copies to make a soft drop shadow
  -- instead of one hard duplicate. All shadow layers have zero layout height,
  -- so only the real text determines the widget box size.
  local OFFSETS = { {1,1}, {2,2}, {1,2}, {2,1}, {0,2}, {2,0} }
  local function softLabel(text, fontSize)
    if not shadow then
      return ui.label({ text = text, fontSize = fontSize, fontWeight = "heavy", fontFamily = font, color = color, shadow = false })
    end
    local layers = {}
    for _, o in ipairs(OFFSETS) do
      table.insert(layers, ui.label({
        text = text,
        fontSize = fontSize,
        fontWeight = "heavy",
        fontFamily = font,
        color = "#0000002e",
        translateX = o[1],
        translateY = o[2],
        height = 0,
        shadow = false,
      }))
    end
    table.insert(layers, ui.label({
      text = text,
      fontSize = fontSize,
      fontWeight = "heavy",
      fontFamily = font,
      color = color,
      shadow = false,
    }))
    return ui.column({ gap = 0 }, layers)
  end

  desktopWidget.render(ui.column(box, {
    softLabel(time, timeSize),
    softLabel(date, dateSize),
  }))
end

noctalia.setUpdateInterval(1000)
desktopWidget.setWantsSecondTicks(true)

function update()
  render()
end

render()

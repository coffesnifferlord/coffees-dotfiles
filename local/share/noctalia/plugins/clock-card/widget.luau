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

  -- Noctalia's built-in label shadow has a fixed softness/offset. Draw a dark,
  -- offset duplicate behind each line for a noticeably stronger drop shadow.
  local OFF = 3
  local function shadowedLabel(text, fontSize)
    return ui.column({ gap = 0 }, {
      ui.label({
        text = text,
        fontSize = fontSize,
        fontWeight = "heavy",
        fontFamily = font,
        color = "#000000cc",
        translateX = OFF,
        translateY = OFF,
        height = 0,
        shadow = false,
      }),
      ui.label({
        text = text,
        fontSize = fontSize,
        fontWeight = "heavy",
        fontFamily = font,
        color = color,
        shadow = shadow,
      }),
    })
  end

  local box = { gap = 4, align = "center", padding = padding }
  if not transparent then
    box.fill = cardColor
    box.radius = radius
  end
  desktopWidget.render(ui.column(box, {
    shadowedLabel(time, timeSize),
    shadowedLabel(date, dateSize),
  }))
end

noctalia.setUpdateInterval(1000)
desktopWidget.setWantsSecondTicks(true)

function update()
  render()
end

render()

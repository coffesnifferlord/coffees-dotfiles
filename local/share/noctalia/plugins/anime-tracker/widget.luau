--!nonstrict
-- Icon-only bar widget. Click opens the anime panel; hover shows the next
-- airing as a tooltip.

local data = noctalia.state.get("data")

local function relative(at)
  local diff = at - os.time()
  if diff < 0 then return "now" end
  if diff < 3600 then return tostring(math.floor(diff / 60)) .. "m" end
  if diff < 86400 then return tostring(math.floor(diff / 3600)) .. "h" end
  return tostring(math.floor(diff / 86400)) .. "d"
end

local function render()
  local entries = data and data.entries
  local tooltip
  if type(entries) == "table" and #entries > 0 then
    local first = entries[1]
    tooltip = first.title .. " — Ep " .. tostring(first.episode)
      .. " · " .. relative(first.airingAt)
      .. "\n" .. noctalia.tr("widget.tooltip.title")
  else
    tooltip = noctalia.tr("widget.loading")
  end

  local container = barWidget.isVertical() and ui.column or ui.row
  barWidget.render(container({
    gap = 0,
    align = "center",
    justify = "center",
    tooltip = tooltip,
  }, {
    ui.glyph({ name = "Calendar", size = 15 }),
  }))
end

noctalia.state.watch("data", function(value)
  data = value
  render()
end)

function update()
  data = noctalia.state.get("data") or data
  render()
end

render()

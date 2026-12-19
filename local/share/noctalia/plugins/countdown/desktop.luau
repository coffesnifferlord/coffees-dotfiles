--!nonstrict
-- Countdown desktop widget: shows upcoming dates from
-- ~/.local/state/noctalia/countdowns.json, with a description for each.
-- Add/edit dates with the `countdown` command (countdown add YYYY-MM-DD "text").

local FILE = noctalia.expandPath("~/.local/state/noctalia/countdowns.json")

local function parseDate(iso)
  local y, m, d = string.match(tostring(iso or ""), "^(%d+)%-(%d+)%-(%d+)$")
  if not y then return nil end
  y, m, d = tonumber(y), tonumber(m), tonumber(d)
  if not (y and m and d) then return nil end
  return os.time({ year = y, month = m, day = d, hour = 0, min = 0, sec = 0 })
end

local function daysUntil(iso)
  local target = parseDate(iso)
  if not target then return nil end
  local now = os.date("*t")
  local today = os.time({ year = now.year, month = now.month, day = now.day, hour = 0, min = 0, sec = 0 })
  return math.floor((target - today) / 86400 + 0.5)
end

local function pretty(days)
  if days == 0 then return "TODAY" end
  if days == 1 then return "1 DAY" end
  return days .. " DAYS"
end

local function readEvents()
  local raw = noctalia.readFile(FILE)
  if not raw then return nil end
  local ok, data = pcall(noctalia.json.decode, raw)
  if not ok or type(data) ~= "table" then return nil end
  return data
end

function update()
  local title = noctalia.getConfig("title") or "COUNTDOWN"
  local max = tonumber(noctalia.getConfig("max_events")) or 4
  local rows = {
    ui.label({ text = tostring(title):upper(), fontSize = 11, color = "primary", fontWeight = "bold" }),
  }

  local data = readEvents()
  if not data then
    table.insert(rows, ui.label({ text = "No dates yet", fontSize = 13, color = "on_surface" }))
    table.insert(rows, ui.label({ text = "countdown add YYYY-MM-DD \"what\"", fontSize = 10, color = "on_surface_variant" }))
  else
    local list = {}
    for _, ev in ipairs(data) do
      if type(ev) == "table" and ev.date ~= nil then
        local days = daysUntil(ev.date)
        if days ~= nil and days >= 0 then
          table.insert(list, {
            days = days,
            label = tostring(ev.label or ev.description or ""),
            date = tostring(ev.date),
          })
        end
      end
    end
    table.sort(list, function(a, b) return a.days < b.days end)

    if #list == 0 then
      table.insert(rows, ui.label({ text = "Nothing upcoming", fontSize = 12, color = "on_surface_variant" }))
    else
      for i = 1, math.min(max, #list) do
        local item = list[i]
        local color = item.days <= 7 and "tertiary" or "primary"
        local line = pretty(item.days)
        if item.label ~= "" then line = line .. "  ·  " .. item.label end
        table.insert(rows, ui.label({ text = line, fontSize = 15, fontWeight = "bold", color = color }))
        table.insert(rows, ui.label({ text = item.date, fontSize = 10, color = "on_surface_variant" }))
      end
    end
  end

  desktopWidget.render(ui.column({
    gap = 3,
    padding = 12,
    fill = "surface/0.55",
    radius = 12,
  }, rows))
end

noctalia.setUpdateInterval(60000)
update()

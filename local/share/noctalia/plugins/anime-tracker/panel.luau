--!nonstrict
-- Dropdown panel: upcoming episodes with their exact airing dates.

local data = noctalia.state.get("data")

local function render()
  local rows = {
    ui.row({ gap = 8, align = "center" }, {
      ui.glyph({ name = "Calendar", size = 17, color = "primary" }),
      ui.label({
        text = noctalia.tr("widget.tooltip.title"),
        fontSize = 16,
        fontWeight = "bold",
        color = "primary",
      }),
    }),
  }

  local entries = data and data.entries
  if type(entries) ~= "table" or #entries == 0 then
    table.insert(rows, ui.label({
      text = noctalia.tr("widget.empty"),
      fontSize = 12,
      color = "on_surface_variant",
    }))
  else
    for i, item in ipairs(entries) do
      table.insert(rows, ui.row({
        key = "anime-" .. tostring(i),
        gap = 8,
        align = "center",
        padding = 6,
      }, {
        ui.label({
          text = item.title,
          fontSize = 12,
          maxLines = 1,
          flexGrow = 1,
        }),
        ui.label({
          text = "Ep " .. tostring(item.episode),
          fontSize = 11,
          color = "on_surface_variant",
        }),
        ui.label({
          text = noctalia.formatTime("%a %Y-%m-%d %H:%M", item.airingAt),
          fontSize = 11,
          color = "primary",
        }),
      }))
    end
  end

  if data and data.username then
    table.insert(rows, ui.label({
      text = "AniList: " .. tostring(data.username),
      fontSize = 10,
      color = "on_surface_variant",
    }))
  end

  panel.render(ui.column({ gap = 4, padding = 12 }, {
    ui.scroll({ flexGrow = 1 }, rows),
  }))
end

noctalia.state.watch("data", function(value)
  data = value
  render()
end)

function onOpen()
  data = noctalia.state.get("data") or data
  render()
end

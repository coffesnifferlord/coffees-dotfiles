--!nonstrict
-- Anime tracker service: polls the public AniList GraphQL API for the user's
-- CURRENT anime list and publishes the upcoming airing dates to the widget.

local DATA_DIR = noctalia.pluginDataDir()
local DATA_FILE = type(DATA_DIR) == "string" and (DATA_DIR .. "/state.json") or nil

local username = noctalia.getConfig("username") or "Watersnifferlord"
local pollMinutes = tonumber(noctalia.getConfig("poll_minutes")) or 120
if pollMinutes < 30 then pollMinutes = 30 end

local QUERY = [[query ($name: String!) {
  MediaListCollection(userName: $name, type: ANIME, status: CURRENT) {
    lists {
      entries {
        media {
          id
          title { romaji english }
          status
          nextAiringEpisode { airingAt episode }
        }
      }
    }
  }
}]]

local fetching = false

local function loadPersisted()
  if DATA_FILE == nil then return nil end
  local raw = noctalia.readFile(DATA_FILE)
  if raw == nil then return nil end
  local ok, data = pcall(noctalia.json.decode, raw)
  if ok and type(data) == "table" then return data end
  return nil
end

local function persist(data)
  if DATA_FILE == nil then return end
  local encoded = noctalia.json.encode(data)
  if encoded ~= nil then noctalia.writeFile(DATA_FILE, encoded) end
end

local function mediaTitle(media)
  local t = media.title
  if type(t) ~= "table" then return "Unknown" end
  if type(t.english) == "string" and t.english ~= "" then return t.english end
  if type(t.romaji) == "string" and t.romaji ~= "" then return t.romaji end
  return "Unknown"
end

local function publish(entries)
  local data = {
    username = username,
    updatedAt = os.time(),
    count = #entries,
    entries = entries,
  }
  persist(data)
  noctalia.state.set("data", data)
  noctalia.log("anime-tracker: " .. tostring(#entries) .. " upcoming airing(s)")
end

local function fetch()
  if fetching then return end
  fetching = true
  local body = noctalia.json.encode({ query = QUERY, variables = { name = username } })
  if body == nil then
    fetching = false
    return
  end
  local accepted = noctalia.http({
    url = "https://graphql.anilist.co",
    method = "POST",
    body = body,
    headers = { "Content-Type: application/json", "Accept: application/json" },
  }, function(res)
    fetching = false
    if res == nil or not res.ok then
      noctalia.log("anime-tracker: HTTP request failed")
      return
    end
    local ok, payload = pcall(noctalia.json.decode, res.body or "")
    if not ok or type(payload) ~= "table" then
      noctalia.log("anime-tracker: bad JSON response")
      return
    end
    local collection = payload.data and payload.data.MediaListCollection
    local lists = collection and collection.lists
    local now = os.time()
    local entries = {}
    if type(lists) == "table" then
      for _, list in ipairs(lists) do
        for _, entry in ipairs(list.entries or {}) do
          local media = entry.media
          if type(media) == "table" then
            local nextEp = media.nextAiringEpisode
            if type(nextEp) == "table" then
              local at = tonumber(nextEp.airingAt)
              local episode = tonumber(nextEp.episode)
              if at ~= nil and at > now then
                table.insert(entries, {
                  title = mediaTitle(media),
                  episode = episode or 0,
                  airingAt = at,
                  status = media.status or "",
                })
              end
            end
          end
        end
      end
    end
    table.sort(entries, function(a, b) return a.airingAt < b.airingAt end)
    publish(entries)
  end)
  if not accepted then
    fetching = false
    noctalia.log("anime-tracker: could not queue HTTP request")
  end
end

-- Restore the last good snapshot immediately, then refresh.
local saved = loadPersisted()
if saved ~= nil then noctalia.state.set("data", saved) end

noctalia.setUpdateInterval(pollMinutes * 60 * 1000)

function update()
  fetch()
end

fetch()

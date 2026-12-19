-- Hyprland 0.57 Lua config — converted from the MangoWM setup.
-- 9 workspaces, 4px corners, smooth animations, Noctalia shell.

hl.monitor({ output = "eDP-1", mode = "preferred", position = "auto", scale = "auto" })

hl.on("hyprland.start", function()
  hl.exec_cmd("noctalia")
end)

hl.env("XCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("XCURSOR_SIZE", "20")
hl.env("HYPRCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("HYPRCURSOR_SIZE", "20")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct:qt5ct")

-- Persistent workspaces 1-9 (matches Mango tag_num=9)
for i = 1, 9 do
  hl.workspace_rule({ workspace = tostring(i), persistent = true })
end

hl.config({
  general = {
    gaps_in = 3,
    gaps_out = 3,
    border_size = 1,
    ["col.active_border"] = "rgba(d0bcfeff)",
    ["col.inactive_border"] = "rgba(646069ff)",
    layout = "dwindle",
  },
  decoration = {
    rounding = 4,
    shadow = { enabled = false },
    blur = { enabled = false },
  },
  input = {
    kb_layout = "us",
    follow_mouse = 1,
    repeat_rate = 25,
    repeat_delay = 600,
    touchpad = { natural_scroll = false, tap_to_click = true },
  },
  misc = {
    force_default_wallpaper = 0,
    disable_hyprland_logo = true,
  },
})

-- Smooth animations (converted from the Mango curves)
hl.curve("smooth", { type = "bezier", points = { { 0.23, 1.0 }, { 0.32, 1.0 } } })
hl.curve("smoothclose", { type = "bezier", points = { { 0.16, 1.0 }, { 0.3, 1.0 } } })
hl.animation({ leaf = "windows", enabled = true, speed = 3.3, bezier = "smooth" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 4.5, bezier = "smoothclose" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 3.8, bezier = "smooth" })
hl.animation({ leaf = "border", enabled = true, speed = 4.5, bezier = "smooth" })
hl.animation({ leaf = "fade", enabled = true, speed = 4.5, bezier = "smooth" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3.8, bezier = "smooth" })

local mainMod = "SUPER"
local terminal = "kitty"
local fileManager = "luciole"
local nc = "noctalia msg "

-- reload / quit / close
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd("hyprctl reload"))
hl.bind(mainMod .. " + SHIFT + U", hl.dsp.exit())
hl.bind(mainMod .. " + Q", hl.dsp.window.close())

-- launchers / apps
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + SHIFT + E", hl.dsp.exec_cmd(terminal .. " -e yazi"))

-- Noctalia panels / actions
hl.bind(mainMod .. " + SHIFT + T", hl.dsp.exec_cmd(nc .. "panel-toggle tray-drawer"))
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd(nc .. "panel-toggle launcher"))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(nc .. "panel-toggle control-center"))
hl.bind(mainMod .. " + U", hl.dsp.exec_cmd(nc .. "panel-toggle session"))
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd(nc .. "panel-toggle wallpaper"))
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd(nc .. "panel-toggle clipboard"))
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd(nc .. "panel-toggle noctalia/wallhaven:browser"))
hl.bind(mainMod .. " + SHIFT + D", hl.dsp.exec_cmd(nc .. "bar-toggle"))
hl.bind(mainMod .. " + CTRL + W", hl.dsp.exec_cmd(nc .. "wallpaper-random"))
hl.bind(mainMod .. " + CTRL + T", hl.dsp.exec_cmd(nc .. "panel-toggle noctalia/mpvpaper:picker"))
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.exec_cmd(nc .. "panel-toggle faminec/cmf-buds:panel"))
hl.bind(mainMod .. " + Escape", hl.dsp.exec_cmd(nc .. "session lock"))
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd(nc .. "screenshot-region"))
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("/home/water/.local/bin/wuwa-brainrot.sh"))

-- window state
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ action = "toggle" }))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + A", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))

-- focus movement (vim keys)
for dir, key in pairs({ left = "H", down = "J", up = "K", right = "L" }) do
  hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ direction = dir }))
end

-- move windows
for dir, key in pairs({ left = "H", down = "J", up = "K", right = "L" }) do
  hl.bind(mainMod .. " + CTRL + " .. key, hl.dsp.window.move({ direction = dir }))
end

-- resize windows
hl.bind(mainMod .. " + SHIFT + H", hl.dsp.window.resize({ x = -40, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + J", hl.dsp.window.resize({ x = 0, y = 40, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + K", hl.dsp.window.resize({ x = 0, y = -40, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.window.resize({ x = 40, y = 0, relative = true }), { repeating = true })

-- workspaces 1-9 and move-to-workspace
for i = 1, 9 do
  local key = tostring(i)
  hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = key }))
  hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = key }))
end

-- cycle workspaces with Super+Tab
hl.bind(mainMod .. " + Tab", function()
  local ws = hl.get_active_workspace()
  if ws then
    local next = ws.id + 1
    if next > 9 then next = 1 end
    hl.dispatch(hl.dsp.focus({ workspace = tostring(next) }))
  end
end)

-- special workspace / scratchpad
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- monitor focus
hl.bind("ALT + SHIFT + Left", hl.dsp.focus({ monitor = "l" }))
hl.bind("ALT + SHIFT + Right", hl.dsp.focus({ monitor = "r" }))

-- mouse: drag / resize (middle button left free)
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- scroll to cycle workspaces
hl.bind(mainMod .. " + UP", hl.dsp.focus({ workspace = "+" }))
hl.bind(mainMod .. " + DOWN", hl.dsp.focus({ workspace = "-" }))

-- media keys
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
hl.bind("XF86AudioStop", hl.dsp.exec_cmd("playerctl stop"), { locked = true })

-- 3-finger horizontal swipe switches workspaces
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

-- Optional Noctalia visual editor overlay
pcall(function() dofile(os.getenv("HOME") .. "/.cache/noctalia/HVE/overlay.lua") end)

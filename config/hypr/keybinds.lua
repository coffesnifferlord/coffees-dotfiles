
local terminal = "kitty"
local fileManager = "luciole"
local menu = "hyprlauncher"

local mainMod = "SUPER"
local nc = "noctalia msg "

hl.bind(mainMod .. " + SHIFT + R", hl.dsp.reload_config())
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + SHIFT + T", hl.dsp.exec_cmd(nc .. "panel-toggle tray-drawer"))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(
	mainMod .. " + SHIFT + U",
	hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch exit")
)
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + SHIFT + E", hl.dsp.exec_cmd(terminal .. " -e yazi"))

-- Float centered at 70% of the monitor size when toggling into floating mode
hl.bind(mainMod .. " + V", function()
	hl.dispatch(hl.dsp.window.float({ action = "toggle" }))
	local w = hl.get_active_window()
	if w ~= nil and w.floating then
		local mon = hl.get_active_monitor()
		if mon ~= nil then
			local target_w = math.floor(mon.width * 0.7)
			local target_h = math.floor(mon.height * 0.7)
			hl.dispatch(hl.dsp.window.resize({ x = target_w, y = target_h, relative = false }))
			local mon_x = mon.x or 0
			local mon_y = mon.y or 0
			hl.dispatch(hl.dsp.window.move({
				x = mon_x + math.floor((mon.width - target_w) / 2),
				y = mon_y + math.floor((mon.height - target_h) / 2),
				relative = false,
			}))
		end
	end
end)

-- Noctalia shell panels and actions
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("/home/water/.local/bin/wuwa-brainrot.sh"))
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd(nc .. "panel-toggle launcher"))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(nc .. "panel-toggle control-center"))
hl.bind(mainMod .. " + U", hl.dsp.exec_cmd(nc .. "panel-toggle session"))
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd(nc .. "panel-toggle wallpaper"))
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd(nc .. "panel-toggle clipboard"))
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd(nc .. "panel-toggle noctalia/wallhaven:browser"))
hl.bind(mainMod .. " + CTRL + W", hl.dsp.exec_cmd(nc .. "wallpaper-random"))
hl.bind(mainMod .. " + SHIFT + A", hl.dsp.exec_cmd(nc .. "panel-toggle spont-427/alarm-clock:panel"))
hl.bind(mainMod .. " + Escape", hl.dsp.exec_cmd(nc .. "session lock"))
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd(nc .. "screenshot-region"))


-- Window management
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ action = "toggle" }))
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Cycle layouts: dwindle -> master -> scrolling -> master
local layouts = { "dwindle", "master", "scrolling", "master" }
local layoutIndex = 1
hl.bind(mainMod .. " + X", function()
	layoutIndex = layoutIndex % #layouts + 1
	hl.config({ general = { layout = layouts[layoutIndex] } })
end)

-- Focus movement
hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }))
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }))

-- Move windows
hl.bind(mainMod .. " + CTRL + H", hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + CTRL + J", hl.dsp.window.move({ direction = "down" }))
hl.bind(mainMod .. " + CTRL + K", hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + CTRL + L", hl.dsp.window.move({ direction = "right" }))

-- Resize windows
hl.bind(mainMod .. " + SHIFT + H", hl.dsp.window.resize({ x = -20, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.window.resize({ x = 20, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + K", hl.dsp.window.resize({ x = 0, y = -20, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + J", hl.dsp.window.resize({ x = 0, y = 20, relative = true }), { repeating = true })

-- Workspaces 1-6
for i = 1, 6 do
	local key = i % 10
	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
	hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Scratchpad / special workspace
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Media keys
hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioMute",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioMicMute",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
	{ locked = true, repeating = true }
)
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })



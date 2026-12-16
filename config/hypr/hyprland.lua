
hl.monitor({
	output = "",
	mode = "preferred",
	position = "auto",
	scale = "auto",
})


hl.on("hyprland.start", function()
	hl.exec_cmd("noctalia")
end)


hl.env("XCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("XCURSOR_SIZE", "20")
hl.env("HYPRCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("HYPRCURSOR_SIZE", "20")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct:qt5ct")


for i = 1, 5 do
	hl.workspace_rule({ workspace = tostring(i), persistent = true })
end


hl.config({
	misc = {
		force_default_wallpaper = -1, -- Set to 0 or 1 to disable the anime mascot wallpapers
		disable_hyprland_logo = false, -- If true disables the random hyprland logo / anime girl background. :(
	},
})

hl.config({
	layers = {
		allow_new_top_layers_over_existing_fullscreen = true, 
	},
})

hl.config({
	input = {
		kb_layout = "us",
		kb_variant = "",
		kb_model = "",
		kb_options = "",
		kb_rules = "",

		follow_mouse = 1,

		touchpad = {
			natural_scroll = false,
		},
	},
})

hl.gesture({
	fingers = 3,
	direction = "horizontal",
	action = "workspace",
})
-- Managed by the Noctalia cursor plugin - edits here are overwritten.
dofile("/home/water/.config/hypr/cursor.lua")
 

require("~/.config/hypr/decorations.lua")
require("~/.config/hypr/keybinds.lua")
require("~/.config/hypr/windows.lua")

-- >>> HYPRLAND VISUAL EDITOR (HVE) <<<
pcall(function() dofile(os.getenv("HOME") .. "/.cache/noctalia/HVE/overlay.lua") end)
-- <<< HYPRLAND VISUAL EDITOR (HVE) <<<


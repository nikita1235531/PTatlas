const Field = require("@s/movement/field")
const UI = require("@s/ui_schema/builder")
const Utils = require("@s/library/utils")

return UI.Tab("Settings", Utils.SettingsIcon, {
	UI.Folder("Live Dashboard", {
		UI.Switch("Player minimap","live_map",false),
		UI.Switch("Boss Radar","live_boss",false),
		UI.Slider("Radar range","live_range",100,1200,450),
		UI.Button("Connect phone","live_start"),
		UI.Button("Copy private link","live_copy"),
		UI.Button("Disconnect phone","live_stop"),
		UI.Label("", "live_status"),
	}, { Enabled=true, Right=true }),
	UI.Folder("Party System", {
		UI.Button("Create party","party_create"),
		UI.Button("Copy invite","party_copy"),
		UI.TextBox("Join by code","party_join",nil,{Clear=true}),
		UI.Button("Leave party","party_leave"),
		UI.Label("", "party_status"),
	}, { Enabled=true, Right=true }),
	UI.Folder("Night Mode", {
		UI.Dropdown("Night field","night_field",nil,"Dandelion Field",{Field=true,Values=Field.List}),
		UI.Slider("Duration (hours)","night_hours",1,12,8),
		UI.Switch("Recover stalled tasks","night_recover",true),
		UI.Switch("Reconnect on network errors","night_rejoin",true),
		UI.Switch("Resume on script launch","night_resume",true),
		UI.Switch("Maintain five nectars overnight","night_planters",false),
		UI.Switch("Hunt selected mobs","night_mobs",false),
		UI.Slider("Consumable limit per night","night_limit",0,500,0),
		UI.Switch("Night power saving","night_low",true),
		UI.Slider("Night FPS cap","night_fps",20,60,30),
		UI.Switch("Night Discord alerts","night_alerts",false),
		UI.Button("Start night farm","night_start"),
		UI.Button("Stop night farm","night_stop"),
		UI.Label("", "night_status"),
		UI.Button("Morning report","night_report"),
	}, { Enabled=true, Right=true }),

	UI.Folder("Movement", {
		UI.Dropdown("Flight model", "flight_model", {"Storm Shadow", "Glider", "Delta"}, "Storm Shadow"),
		UI.Slider("Model scale", "flight_scale", 1, 10, 3),
		UI.Switch("Exhaust and landing effects", "flight_fx", true),
		UI.Switch("Sync Storm Shadow", "storm_sync", true),
		UI.TextBox("Storm relay URL", "storm_url", "wss://universe-storm-sync.nikita-ivonenko2011.workers.dev", { Width = 210 }),
		UI.Label("", "storm_status"),
		UI.Switch("Show other missiles", "storm_show", true),
		UI.Slider("Missile visibility range", "storm_range", 50, 1200, 400),
		UI.Switch("Flight camera", "flight_cam", false),

		UI.Switch("Route Tween", "route_tween", false, {
			Tooltip = "Fly directly between locations. Walk while farming. Your account may be banned.",
		}),
		UI.Switch("Storm Shadow model", "tween_storm", true, { ShowIf = { Id = "route_tween" } }),
		UI.Slider("Tween Speed", "route_tween_speed", 8, 100, 24, { ShowIf = { Id = "route_tween" } }),
		UI.Switch("Use Red Cannon", "cannon", false),
		UI.Switch("Use Jump Shortcuts", "jump_shortcuts", false),
		UI.Switch("Use Glider", "glider", false),
	}, { Enabled = true }),

	UI.Folder("Settings", {
		UI.Switch("Anonymous Mode", "anonymous", false, {
			Tooltip = "This hides names at hives and alerts (client side)",
		}),
		UI.Switch("Auto Rejoin", "auto_rejoin", false),
		UI.Switch("Enable Websocket", "enable_websocket", true, {
			Confirm = "This will disable graphs and live field updates when following other atlas players.",
			ConfirmOn = "Disable",
		}),
		UI.Button("Open Changelogs", "changelogs_open"),
	}, { Enabled_D = true }),

	UI.Folder("User Interface", {
		UI.Label("", "access_status"),
		UI.Dropdown("Theme", "theme", {"Standard", "Iris", "Lagoon", "Blue", "Red", "Gummy", "Ultra Black", "Custom"}, "Standard"),
		UI.Switch("Theme by field", "theme_field", false),
		UI.Slider("Interface scale (%)", "ui_scale", 60, 160, 100),
		UI.Switch("Farm HUD", "farm_hud", false),
		UI.Switch("Compact HUD", "hud_compact", false),
		UI.Switch("Show HUD FPS", "hud_fps", true),
		UI.Slider("HUD transparency (%)", "hud_opacity", 0, 85, 15),
		UI.Slider("HUD scale (%)", "hud_scale", 70, 160, 100),
		UI.Switch("Rare token alerts", "rare_alert", true),

		UI.Switch("Reduce Motion", "reduce_motion", false),
		UI.Switch("Slider Text Boxes", "slider_text_boxes", false),
		UI.Switch("Mobile Toggle Button", "mobile_toggle", false),
		UI.Switch("Start Minimized", "start_minimized", false, { Indent = true, ShowIf = { Id = "mobile_toggle" } }),

		UI.TextBox("Window Title", "window_title", ""),
		UI.TextBox("Window Background", "window_background", ""),
		UI.TextBox("Window Width (px)", "window_width", nil, { Number = true }),
		UI.TextBox("Window Height (px)", "window_height", nil, { Number = true }),
		UI.Button("Reset Window Size", "reset_window_size"),
		UI.ColorPicker("Configure Color", "color", `#{Utils.OriginalColor:ToHex()}`),
	}, { Enabled_D = true }),

	UI.Folder("Anti Lag", {
		UI.Switch("Hide Tokens", "hide_tokens", false),
		UI.Switch("Only Hide Honey Tokens", "hide_honey_tokens", false, { Indent = true }),

		UI.Switch("Hide Particles", "hide_particles", false),
		UI.Dropdown("Hidden Particles", "hide_particles_bl", {
			"Precise Targets",
			"Flames",
			"Combo Coconuts",
			"Coconuts",
			"Lobs",
			"Bubbles",
			"Showers",
			"Star Saw",
			"Petals",
		}, nil, { Multiple = true, Blacklist = true, Width = 250 }),

		UI.Switch("Hide Duped Tokens", "hide_duped_tokens", false),
		UI.Switch("Hide Blooms", "hide_blooms", false),
		UI.Switch("Hide Marks", "hide_marks", false),
		UI.Switch("Destroy Bees", "hide_bees", false),
		UI.Switch("Destroy Flowers", "hide_flowers", false),
		UI.Switch("Hide Balloons", "hide_balloons", false),
		UI.Switch("Potato mode", "hide_textures", false),
		UI.Switch("Plastic materials", "potato_material", true, { ShowIf = {Id="hide_textures"} }),
		UI.Switch("Hide surface textures", "potato_decals", true, { ShowIf = {Id="hide_textures"} }),
		UI.Switch("Hide mesh textures", "potato_mesh", true, { ShowIf = {Id="hide_textures"} }),
		UI.Switch("Disable part shadows", "potato_shadows", true, { ShowIf = {Id="hide_textures"} }),
		UI.Switch("Destroy Decorations", "hide_decorations", false),
		UI.Switch("Hide Other Players", "hide_other_players", false),
		UI.Switch("Hide BSS UI", "hide_bss_ui", false),
		UI.Switch("Anti Lag", "hide_main", false),
	}, { Right = true, Enabled_D = true }),
})

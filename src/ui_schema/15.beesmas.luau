local UI = require("@s/ui_schema/builder")
local orbits = require("@s/features/battle").Orbits
local function orbit(key)
	local profile = orbits[key]
	return UI.Slider("Orbit radius", "radius_" .. key, profile.min + 2, 55, profile.default)
end
return UI.Tab("Beesmas", "rbxassetid://10747361919", {
	UI.NavBar("Beesmas", {
		UI.Folder(
			"Festive toys",
			{
				UI.Label("Enable Auto Toys in Toys"),
				UI.Switch("Open Beesmas presents", "presents", false),

				UI.Switch("Auto Beesmas Feast", "beesmas_feast", false),
				UI.Switch("Auto Candles", "candles", false),
				UI.Switch("Auto Gingerbread House", "gingerbread_house", false),
				UI.Switch("Auto Onett's Lid Art", "onett_lid_art", false),
				UI.Switch("Auto Samovar", "samovar", false),
				UI.Switch("Auto Honey Wreath", "honey_wreath", false),
				UI.Switch("Auto Stockings", "stockings", false),
				UI.Switch("Auto Snow Machine", "snow_machine", false),
				UI.Button("Check Gingerbread House", "check_gingerbread_house"),

				UI.Switch("Auto Winter Memory Match", "memorymatch_winter", false),
			},
			{ Enabled = true }
		),
		UI.Folder(
			"Quests",
			{
				UI.Label("Enable Auto Complete Quests in Quests"),
				UI.Switch("Do Xmas Quests", "quest_xmas", false),
				UI.Switch("Prioritise Xmas Quests", "quest_xmas_prio", false),
				UI.Switch("Auto Bee Bear", "quest_beebear", false),
				UI.Switch("Auto Gummy Bear", "quest_gummybear", false),
			},
			{ Enabled = true }
		),
		UI.Folder(
			"Snowbear",
			{
				UI.Switch("Summon Snowbear", "work_snow", false),

				UI.Dropdown("Movement", "tactic_snowbear", { "Default", "Walk", "Tween" }, "Default"),
				orbit("snowbear"),

				UI.Switch("Auto Snowbear", "snowbear", false),
				UI.Switch("Auto Robo Party", "roboparty", false),
				UI.Switch("Auto Spawn Robo Party", "roboparty_spawn", false),
				UI.Dropdown("Mobs To Kill", "roboparty_mobs_bl", {
					"Party Cogmower",
					"Party Cogturret",
					"Party Mechsquito",
					"Party Mega Mechsquito",
				}, nil, { Multiple = true, Blacklist = true }),
			},
			{ Right = true, Enabled = true }
		),
		UI.Folder(
			"Beesmas Settings",
			{
				UI.Switch("Auto Honey Mask For Honey Wreath", "convert_honey_mask_wreath", false),

				UI.Switch("Maintain Cool Breeze When Converting", "convert_cool_breeze", false),
				UI.Switch("Use Snowflake To Convert", "convert_snowflake", false),
				UI.Slider("Use Snowflake At", "convert_snowflake_at", 1, 100, 95, {
					Indent = true,
					ShowIf = { Id = "convert_snowflake" },
				}),
			},
			{ Right = true, Enabled = true }
		),
	}),
	UI.NavBar("Gift locations", {
		UI.Folder("Gift boxes", {
			UI.Switch("Show gift markers", "gift_markers", false),
			UI.Switch("Hide opened gifts", "gift_unopened", false),
			UI.Label("", "gift_list"),
		}, { Enabled = true }),
	}),
})

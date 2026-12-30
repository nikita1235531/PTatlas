const UI = require("@s/ui_schema/builder")

const orbits = require("@s/features/battle").Orbits
const function orbit(key: string)
	const profile = orbits[key]
	return UI.Slider("Orbit radius", "radius_" .. key, profile.min + 2, 55, profile.default)
end

local drills={UI.Label("Simulate dodge"),UI.Label("","drill_result")}
for _,row in {{"crab","Coconut Crab"},{"mondo","Mondo Chick"},{"windy","Windy Bee"},{"vicious","Vicious Bee"},{"snail","Stump Snail"},{"tunnel_bear","Tunnel Bear"},{"king_beetle","King Beetle"},{"commando","Commando Chick"},{"stick_bug","Stick Bug"},{"snowbear","Snowbear"}} do
	table.insert(drills,UI.Button(row[2],"drill_"..row[1]))
end
return UI.Tab("Combat", "rbxassetid://10734975692", {
	UI.NavBar("Bosses", {
		UI.Folder("Bosses", {
			UI.Switch("Fly to bosses on spawn", "boss_rush", true, {
				Tooltip = "Fly directly to enabled bosses on spawn or Ready, even with Route Tween off. Skips waiting for Baby Love.",
			}),
			UI.Switch("Collect safe Impale tokens", "boss_impale", true),
			UI.Switch("Boss dodge Tween", "boss_tween", true),
			UI.Switch("Avoid walls during combat","boss_walls",true),
            UI.Switch("Avoid nearby enemies","boss_multi",true),
            UI.Slider("Dodge speed", "boss_speed", 15, 75, 42),
			UI.Slider("Loot time (s)", "boss_loot_time", 8, 60, 30),
			UI.Label("", "boss_status"),
			UI.Switch("Wait For Baby Love", "baby_love", false),
			UI.Switch("Farm Baby Love", "baby_love_farm", false, { Indent = true }),
			UI.Switch("Auto Kill Tunnel Bear", "tunnel_bear", false),
			UI.Switch("Auto Kill King Beetle", "king_beetle", false),
			UI.Switch("Auto King Beetle Amulet", "amulet_kb", false),
			UI.Switch("Auto Keep Old", "amulet_kb_old", false),
			UI.Button("Configure Amulet", "amulet_kb_open"),
		}, { Enabled = true }),

		UI.Folder("Coconut Crab", {
			UI.Switch("Auto Kill Coconut Crab", "crab", false),
			UI.Switch("Auto Oil", "crab_oil", false),
		}, { Enabled_D = true }),

		UI.Folder("Additional targets", {
			UI.Switch("Auto Kill Commando Chick","commando",false),
			UI.Switch("Auto Stick Bug","stick_bug",false),
			UI.Switch("Prefer Gifted Vicious","gifted_first",true),
			UI.Slider("Combat reserve","combat_reserve",0,1000,10),
			UI.Switch("Replace only strict upgrades","amulet_replace",false,{Confirm="Replace the current amulet when every listed bonus is equal or better and one improves?"}),
			UI.Label("","amulet_result"),
			UI.Label("Wins / loot"),
			UI.Label("","boss_summary"),
			UI.Switch("Retry missed spawns","retry_spawn",true),
			UI.Label("Last boss drops"),
			UI.Label("","last_boss_drops"),
		}, {Right=true,Enabled=true}),

		UI.Folder("Boss tests", drills, {Right=true}),
		UI.Folder("Mondo Chick", {
			UI.Switch("Auto Kill Mondo Chick", "mondo", false),
			UI.Switch("Collect Mondo Chick Loot", "mondo_loot", true),
			UI.Switch("Walk and farm during Mondo", "mondo_farm", true),
			UI.Slider("Farm after Mondo (s)", "mondo_farm_seconds", 0, 120, 20, { ShowIf = {Id="mondo_farm"} }),
			UI.Slider("Time To Kill Mondo Chick At (minutes)", "mondo_time", 1, 15, 15),
			UI.Switch("Prepare To Kill Mondo Chick", "mondo_prep", false),
			UI.Slider("Time Before Spawning (seconds)", "mondo_prep_time", 1, 60, 20),
		}, { Enabled_D = true }),

		UI.Folder("Stump Snail", {
			UI.Switch("Train Stump Snail", "snail", false),
			UI.Switch("Auto Shell Amulet", "amulet_snail", false),
			UI.Switch("Auto Keep Old", "amulet_snail_old", false),
			UI.Button("Configure Amulet", "amulet_snail_open"),
		}, { Enabled_D = true }),

		UI.Folder("Boss Timers", {
			UI.Label("Tunnel Bear: —", "boss_timer_1"),
			UI.Label("Commando Chick: —", "boss_timer_2"),
			UI.Label("King Beetle: —", "boss_timer_3"),
			UI.Label("Coconut Crab: —", "boss_timer_4"),
			UI.Label("Stump Snail: —", "boss_timer_5"),
		}, { Right = true, Enabled_D = true }),

		UI.Folder("Vicious Bee", {
			UI.Switch("Auto Kill Vicious Bee", "vicious", false),
            UI.Switch("Collect nearby Vicious drops","vicious_loot",true),
			UI.Switch("Daily Reward Only", "vicious_daily", false, { Indent = true }),
			UI.Switch("Gifted Vicious Only", "vicious_gifted", false, { Indent = true }),
			UI.Switch("Ignore Daily If Gifted", "vicious_ignore", false, { Indent = true }),
			UI.Slider("Min Level", "vicious_min", 1, 12, 1),
			UI.Slider("Max Level", "vicious_max", 1, 12, 12),
		}, { Right = true, Enabled_D = true }),

		UI.Folder("Windy Bee", {
			UI.Switch("Auto Kill Windy Bee", "windy", false),
            UI.Slider("Reacquire Windy (s)","windy_reacquire",2,15,6),
			UI.Switch("Predict next field", "windy_prediction", true),
			UI.Label("", "windy_forecast"),
			UI.Slider("Min Level", "windy_min", 1, 25, 1),
			UI.Slider("Max Level", "windy_max", 1, 25, 25),
			UI.Switch("Stop Farming Degraded Loot", "windy_degrade", false),
			UI.Slider("Max Daily Kills", "windy_max_kills", 1, 20, 5),
			UI.Switch(
				"Auto Donate Cloud Vials",
				"vials_donate",
				false,
				{ Tooltip = "Auto toys also needs to be enabled" }
			),
			UI.Slider("Min Amount To Donate", "vials_min", 1, 10, 5),
		}, { Right = true, Enabled_D = true }),
	}),

	UI.NavBar("Monsters", {
		UI.Folder("Monsters", {
			UI.Switch("Auto Avoid Mobs", "avoid_mobs", true),
			UI.Slider("Mob loot time (s)", "mob_loot_time", 4, 30, 10),
			UI.Switch("Auto Kill Aphid", "aphid", true),
			UI.Switch("Auto Kill Ladybug", "ladybug", false),
			UI.Switch("Auto Kill Rhino Beetle", "beetle", false),
			UI.Switch("Auto Kill Spider", "spider", false),
			UI.Switch("Auto Kill Mantis", "mantis", false),
			UI.Switch("Auto Kill Scorpion", "scorpion", false),
			UI.Switch("Auto Kill Werewolf", "werewolf", false),
		}, { Enabled = true }),

		UI.Folder("Combat", {
			--todo demon mask pathfinding
			--[[ UI.Switch("Auto Demon Mask", "demon_mask", false, { Tooltip = "Default mask is located in convert settings" }),
		UI.Dropdown("Demon Mask Whitelist", "demon_mask_wl", {
			"Ant Challenge",
			"Coconut Crab",
			"Commando Chick",
			"King Beetle",
			"Mondo Chick",
			"Robo Party",
			"Snowbear",
			"Stick Bug",
			"Stump Snail",
			"Tunnel Bear",
		}, nil, { Multiple = true, Indent = true, ShowIf = { Id = "demon_mask" } }), ]]

			UI.Switch("Auto Stingers", "stingers", false),
			UI.Dropdown("Stingers Whitelist", "stingers_wl", {
				"Ant Challenge",
				"Coconut Crab",
				"Commando Chick",
				"King Beetle",
				"Mondo Chick",
				"Robo Party",
				"Snowbear",
				"Stick Bug",
				"Stump Snail",
				"Tunnel Bear",
			}, nil, { Multiple = true, Indent = true, ShowIf = { Id = "stingers" } }),

			UI.Switch("Auto Star Saw", "starsaw", false),
			UI.Dropdown("Star Saw Whitelist", "starsaw_wl", {
				"Ant Challenge",
				"Commando Chick",
				"Mondo Chick",
				"Robo Party",
				"Snowbear",
				"Stick Bug",
				"Stump Snail",
			}, nil, { Multiple = true, Indent = true, ShowIf = { Id = "starsaw" } }),
		}, { Right = true, Enabled_D = true }),
	}),

	UI.NavBar("Tactics", {
		UI.Folder("Coconut Crab", {
			UI.Dropdown("Movement","tactic_crab",{"Default","Walk","Tween"},"Default"),
			UI.Slider("Hover height", "crab_hover_height", 8, 18, 14),
			orbit("crab"),
		}, {Right=false,Enabled=true}),
		UI.Folder("Windy Bee", {
			UI.Dropdown("Movement","tactic_windy",{"Default","Walk","Tween"},"Default"),
			orbit("windy"),
		}, {Right=true,Enabled=true}),
		UI.Folder("Mondo Chick", {
			UI.Dropdown("Movement","tactic_mondo",{"Default","Walk","Tween"},"Default"),
			orbit("mondo"),
		}, {Right=false,Enabled=true}),
		UI.Folder("Vicious Bee", {
			UI.Dropdown("Movement","tactic_vicious",{"Default","Walk","Tween"},"Default"),
			orbit("vicious"),
		}, {Right=true,Enabled=true}),
		UI.Folder("Stump Snail", {
			UI.Dropdown("Movement","tactic_snail",{"Default","Walk","Tween"},"Default"),
			orbit("snail"),
		}, {Right=false,Enabled=true}),
		UI.Folder("King Beetle", {
			UI.Dropdown("Movement","tactic_king_beetle",{"Default","Walk","Tween"},"Default"),
			orbit("king_beetle"),
		}, {Right=true,Enabled=true}),
		UI.Folder("Tunnel Bear", {
			UI.Dropdown("Movement","tactic_tunnel_bear",{"Default","Walk","Tween"},"Default"),
			orbit("tunnel_bear"),
		}, {Right=false,Enabled=true}),

		UI.Folder("Commando Chick", {
			UI.Dropdown("Movement","tactic_commando",{"Default","Walk","Tween"},"Default"),
			orbit("commando"),
		}, {Right=false,Enabled=true}),
		UI.Folder("Stick Bug", {
			UI.Dropdown("Movement","tactic_stick_bug",{"Default","Walk","Tween"},"Default"),
			orbit("stick_bug"),
		}, {Right=true,Enabled=true}),
	}),
	UI.NavBar("Challenges", {
		UI.Folder("Ant Challenge", {
			UI.Switch("Auto Ant Challenge", "ant", false),
			UI.Slider("Ant passes per session","ant_session_limit",0,20,0),
			UI.Switch("Auto Buy Ant Pass", "ant_buy_pass", false),
			UI.Switch("Auto Ant Amulet", "amulet_ant", false),
			UI.Switch("Auto Keep Old", "amulet_ant_old", false),
			UI.Button("Configure Amulet", "amulet_ant_open"),
		}, { Enabled = true }),
	}),
})

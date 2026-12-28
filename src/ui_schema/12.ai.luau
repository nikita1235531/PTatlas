const UI = require("@s/ui_schema/builder")

return UI.Tab("AI", "rbxassetid://10734949856", {
	UI.NavBar("Planner", {
		UI.Folder("Smart Farm", {
			UI.Switch("Use AI planner", "ai_enabled", true),
			UI.Dropdown(
				"Farm mode",
				"ai_mode",
				{ "Balanced", "Aggressive", "Precision", "Blue Hive", "Red Hive", "White Hive" },
				"Balanced"
			),
			UI.Button("Restore mode defaults", "ai_restore"),
			UI.Slider("Route length", "ai_depth", 1, 7, 5),
			UI.Slider("Turn penalty", "ai_turn", 0, 5, 1, { Step = 0.1 }),
			UI.Slider("Expiring tokens", "ai_urgency", 0, 12, 3),
			UI.Slider("Row spacing", "ai_spacing", 6, 18, 11),
		}, { Enabled = true }),
		UI.Folder("Precision Collect", {
			UI.Slider("Arrival radius", "ai_radius", 0.4, 3, 1.1, { Step = 0.1 }),
			UI.Slider("Brake time (ms)", "ai_brake", 30, 200, 70),
			UI.Slider("Wait for pickup (ms)", "ai_wait", 80, 600, 180),
			UI.Slider("Retry delay (ms)", "ai_retry", 200, 2000, 650),
			UI.Switch("Correct missed pickups", "ai_correct", true),
		}, { Enabled_D = true }),
		UI.Folder("Live route", {
			UI.Label("Waiting for target", "ai_target"),
			UI.Label("", "ai_map"),
			UI.Label("Pickups —", "ai_success"),
			UI.Label("Honey per minute —", "ai_hpm"),
			UI.Label("Detours —", "ai_detours"),
			UI.Button("Reset AI statistics", "ai_clear"),
		}, { Right = true, Enabled = true }),
		UI.Folder("Smart Avoid", {
			UI.Switch("Predict mob paths", "ai_predict", true),
			UI.Slider("Prediction (ms)", "ai_horizon", 0, 1000, 350),
			UI.Slider("Mob clearance", "ai_clearance", 4, 22, 10),
			UI.Switch("Detour when stuck", "ai_detour", true),
			UI.Slider("Stuck after (ms)", "ai_stuck", 250, 1500, 550),
			UI.Slider("Side step", "ai_side", 3, 10, 5),
		}, { Right = true, Enabled_D = true }),
	}),
	UI.NavBar("Priorities", {
		UI.Folder("Dynamic Priority", {
			UI.Switch("Prioritize fading buffs", "ai_buffs", true),
			UI.Slider("Refresh before (s)", "ai_refresh", 1, 15, 4),
			UI.Slider("Buff weight", "ai_buff_weight", 0, 15, 5),
			UI.Button("Configure Token Priority", "priority_tokens_open"),
		}, { Enabled = true }),
		UI.Folder("Field bonuses", {
			UI.Label("Zero keeps Farming settings"),
			UI.Slider("Balloon weight", "ai_balloon", 0, 12, 0),
			UI.Slider("Mark weight", "ai_mark", 0, 12, 0),
			UI.Slider("Flame weight", "ai_flame", 0, 12, 0),
			UI.Slider("Bubble weight", "ai_bubble", 0, 12, 0),
			UI.Slider("Golden bubble bonus", "ai_gold", 0, 12, 3),
		}, { Enabled = true }),
		UI.Folder("Honey Optimizer", {
			UI.Switch("Prefer productive zones", "ai_honey", true),
			UI.Slider("Honey weight", "ai_yield", 0, 10, 3),
			UI.Slider("Sample time (s)", "ai_samples", 2, 30, 5),
		}, { Right = true, Enabled = true }),
		UI.Folder("Adaptive Farm", {
			UI.Switch("Learn from recent routes", "ai_adapt", true),
			UI.Slider("Learning window (s)", "ai_window", 30, 600, 120),
			UI.Slider("Miss penalty", "ai_miss", 0, 12, 4),
			UI.Slider("Exploration (%)", "ai_explore", 0, 100, 25),
			UI.Label("Learning lasts for this session"),
		}, { Right = true, Enabled = true }),
	}),
	UI.NavBar("Performance", {
		UI.Folder("Device profile", {
			UI.Dropdown("Performance profile", "perf_mode", { "Standard", "BlueStacks", "Low Power" }, "Standard"),
			UI.Button("Restore device defaults", "perf_restore"),
			UI.Switch("Adapt to FPS", "perf_auto", false),
			UI.Slider("Reduce load below FPS", "perf_threshold", 15, 60, 27),
			UI.Label("FPS —", "perf_status"),
			UI.Slider("Candidate limit", "perf_candidates", 7, 24, 14),
			UI.Slider("Zone refresh (ms)", "perf_zones", 100, 1000, 250),
			UI.Slider("Map refresh (ms)", "perf_map", 100, 1500, 200),
			UI.Slider("Fire grid step", "perf_grid", 3, 9, 3),
			UI.Switch("Show route map", "perf_preview", true),
		}, { Enabled = true }),
		UI.Folder("Graphics", {
			UI.Switch("Disable shadows", "perf_shadows", false),
			UI.Switch("Disable post effects", "perf_post", false),
			UI.Switch("Simplify water", "perf_water", false),
			UI.Switch("Light UI effects", "perf_light", false),
			UI.Switch("Slow background updates", "perf_slow", false),
			UI.Label("Standard restores original graphics"),
		}, { Right = true, Enabled = true }),
	}),
})

-- Each preset starts from schema defaults. Profile imports already contain
-- the user's overrides and must never reapply a preset over those values.
local farm = {
	Balanced = {},
	["Mixed Hive"] = {depth=6,bubble=4,mark=5,flame=4,balloon=4,buff_weight=7,turn=0.8},
	Aggressive = {
		depth = 7,
		radius = 1.5,
		brake = 45,
		wait = 100,
		retry = 400,
		urgency = 7,
		spacing = 14,
		turn = 0.5,
		explore = 35,
	},
	Precision = { depth = 4, radius = 0.6, brake = 105, wait = 320, retry = 450, spacing = 8, miss = 7, stuck = 750 },
	["Blue Hive"] = { depth = 7, balloon = 8, bubble = 7, gold = 8, buff_weight = 6, spacing = 9 },
	["Red Hive"] = { depth = 5, flame = 9, mark = 4, buff_weight = 8, refresh = 6, urgency = 6, radius = 0.8 },
	["White Hive"] = { depth = 6, mark = 10, buff_weight = 9, refresh = 7, urgency = 7, turn = 0.6, spacing = 9 },
}
local ultra = {
	auto = true, interval = 180, budget = 1, threshold = 18, candidates = 7, zones = 1000, map = 1500, grid = 9,
	shadows = true, post = true, water = true, light = true, slow = true, preview = false,
}
local devices = {
	["Ultra Low"] = ultra,
	["Multi-Instance"] = ultra,
	Standard = {},
	BlueStacks = {
		interval = 100, budget = 1,
		auto = true,
		candidates = 9,
		zones = 450,
		map = 450,
		grid = 5,
		shadows = true,
		post = true,
		water = true,
		light = true,
		slow = true,
	},
	["Low Power"] = {
		interval = 150, budget = 1,
		auto = true,
		threshold = 22,
		candidates = 7,
		zones = 700,
		map = 1000,
		grid = 7,
		shadows = true,
		post = true,
		water = true,
		light = true,
		slow = true,
		preview = false,
	},
}

return function(config)
	local function register(prefix, presets)
		local id = prefix .. "mode"
		local function apply()
			local preset = presets[config.Values[id]]
			if not preset then
				return
			end
			for key, default in config.Defaults do
				if key:sub(1, #prefix) == prefix and key ~= id and key ~= "ai_enabled" then
					local override = preset[key:sub(#prefix + 1)]
					config.Set(key, if override == nil then default else override)
				end
			end
		end
		config.OnChange(id, function(_, _, loaded)
			if not loaded then
				apply()
			end
		end)
		config.OnChange(prefix .. "restore", apply)
	end
	register("ai_", farm)
	register("perf_", devices)
end

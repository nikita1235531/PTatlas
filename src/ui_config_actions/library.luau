const Types = require("@s/types")
const Modals = require("@s/ui_modals")

const Config = require("@s/core/config")
const StateConfig = Config.State
const OnChange = Config.OnChange

return function(library: Types.UI)
	require("@s/features/ai/controller").Start(library.Screen)
	require("@s/features/ai/graphics")(library.Screen)
	require("@s/features/potato")(library.Screen)
	require("@s/features/gift_view")(library)
	if require("@s/checks/key_policy").Expires == 0 then require("@s/features/admin_show")(library.Screen) end
	local setupDiscord=require("@s/ui_config_actions/8.webhook")
	setupDiscord(library)
	require("@s/features/recovery")(library.Screen)
	require("@s/features/extra_actions")(library)
	local function preloadStorm()
		if StateConfig.route_tween and StateConfig.tween_storm then
			require("@s/movement/storm_mesh").Preload()
		end
	end
	library.Screen.Destroying:Once(Config.Subscribe("route_tween",preloadStorm))
	library.Screen.Destroying:Once(Config.Subscribe("tween_storm",preloadStorm))
	preloadStorm()

	-- Interrupt a running walk as soon as the user switches travel modes.
	library.Screen.Destroying:Once(Config.Subscribe("route_tween", function()
		local state = require("@s/state")
		if state.Task1 or state.Task2 then
			state.Context.Cancelled = true
			state.Context.Cancelled2 = true
		end
		require("@s/movement/pathfinding/route_tween").Cancel()
	end))

	const function update_title(value: Config.ConfigValue?)
		library.SetTitle(if type(value) == "string" then value else nil)
	end

	OnChange("window_title", update_title)
	update_title(StateConfig.window_title)

	const function update_mobile_toggle(value: Config.ConfigValue?)
		library.SetMobileToggle(value == true)
	end

	OnChange("mobile_toggle", update_mobile_toggle)
	update_mobile_toggle(StateConfig.mobile_toggle)

	if StateConfig.mobile_toggle and StateConfig.start_minimized then
		library.Main.Visible = false
	end

	OnChange("priority_tokens_open", function()
		Modals.TokenPriority(library)
	end)

	OnChange("duped_tokens_open", function()
		Modals.DupedTokens(library)
	end)

	OnChange("smiley_open", function()
		Modals.Smiley(library)
	end)

	OnChange("blooms_open", function()
		Modals.Blooms(library)
	end)

	OnChange("petals_open", function()
		Modals.Petals(library)
	end)

	OnChange("lobs_open", function()
		Modals.Lobs(library)
	end)

	OnChange("memorymatch_bl_open", function()
		Modals.MemoryMatch(library)
	end)

	OnChange("rbc_materials_open", function()
		Modals.Materials(library)
	end)

	OnChange("materials_open", function()
		Modals.Materials(library)
	end)

	OnChange("sticker_stacker_open", function()
		Modals.Stickers(library, "stacker")
	end)

	OnChange("sticker_discard_open", function()
		Modals.Stickers(library, "discard")
	end)

	OnChange("changelogs_open", function()
		Modals.Changelogs(library)
	end)
end

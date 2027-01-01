const Types = require("@s/types")

const Config = require("@s/core/config")
const OnChange = Config.OnChange
const StateConfig = Config.State

const State = require("@s/state")
const Context = State.Context

const Manager = require("@s/core/manager")
const EnabledTasks = Manager.EnabledTasks

const FaceToggle = require("@s/features/face")
const BalloonsToggle = require("@s/listeners/events/balloons")
const CloudsToggle = require("@s/listeners/events/clouds")
const FlowersToggle = require("@s/listeners/events/flowers")
const PassivesToggle = require("@s/listeners/events/passives")
const SproutsToggle = require("@s/listeners/events/sprouts")

const BloomsToggle = require("@s/listeners/functions/blooms")
const DupedToggle = require("@s/listeners/functions/duped")
const MarksToggle = require("@s/listeners/functions/marks")

OnChange("ai_balloon", BalloonsToggle)
OnChange("ai_mark", MarksToggle)
OnChange("ai_enabled", function()
	if State.Task1 and State.Task1.Name == "setfield" then
		Context.Cancelled = true
		Context.Cancelled2 = true
	end
	BalloonsToggle()
	MarksToggle()
end)

do -- Features
	OnChange("field", function(value: Types.ConfigValue?)
		const t1 = State.Task1

		if value and t1 and t1.Name == "setfield" then
			Context.Cancelled = true
		end
	end)

	do -- Face
		const function balloons(value: Types.ConfigValue?)
			BalloonsToggle()
			FaceToggle(value)
		end

		for _, name in { "face_balloons", "face_gballoons" } do
			OnChange(name, balloons)
		end

		for _, name in { "face_bubbles", "face_gbubbles", "face_center", "face_direction", "face_fires" } do
			OnChange(name, FaceToggle)
		end

		OnChange("face_blooms", function(value: Types.ConfigValue?)
			BloomsToggle()
			FaceToggle(value)
		end)
	end
end

do -- Tokens
	const simple_tasks = {
		"fuzzbombs",
		"combo",
		"coconuts",
		"showers",
	}

	for _, name in simple_tasks do
		OnChange(name, function(value: Types.ConfigValue?)
			if not value then
				EnabledTasks[name] = nil
			end
		end)
	end

	const function interrupt()
		EnabledTasks.interrupt = StateConfig.scorching or StateConfig.pop_star or StateConfig.gummy_star or nil
	end

	const function bubbles()
		if not StateConfig.bubbles and not StateConfig.pop_star and not (StateConfig.ai_enabled and StateConfig.ai_bubble > 0) then
			EnabledTasks.bubbles = nil
		end
	end

	OnChange("gummy_star", interrupt)
	OnChange("bubbles", bubbles)

	OnChange("pop_star", function()
		bubbles()
		interrupt()
	end)

	OnChange("clouds", CloudsToggle)
	OnChange("leaves", FlowersToggle)

	const function overlap()
		EnabledTasks.overlap = StateConfig.balloons or StateConfig.marks or nil
	end

	-- These are two views of one preference. Observe writes, including silent
	-- profile changes, so an older queued action cannot re-enable either view.
	const function balloonFarm(other: string, value: Types.ConfigValue?)
		const active = value == true
		if Config.Values[other] == active then return end
		Config.Set(other, active, true)
		const anchored = Context.BalloonFarm
		if anchored or State.Task1 and State.Task1.Name == "setfield" then
			Context.Cancelled = true
			Context.Cancelled2 = true
		end
		if anchored and not active then
			-- Only the balloon task owns these constraints. A boss or sprout
			-- can have its own origin/range which must survive a toggle.
			Context.BalloonFarm, Context.CenterFarm, Context.OneSprinkler = nil, nil, nil
			Context.Origin, Context.Range, Context.BalloonGroup = nil, nil, nil
			if State.Humanoid then State.Humanoid:Move(Vector3.zero, false) end
		end
		overlap()
		BalloonsToggle()
	end
	Config.Subscribe("balloons", function(v) balloonFarm("stay_under_balloons", v) end)
	Config.Subscribe("stay_under_balloons", function(v) balloonFarm("balloons", v) end)

	OnChange("marks", function()
		MarksToggle()
		overlap()
	end)

	for _, name in { "hide_marks", "smiley_marks" } do
		OnChange(name, MarksToggle)
	end

	OnChange("scorching", function()
		PassivesToggle()
		MarksToggle()
		interrupt()
	end)

	OnChange("xflame", PassivesToggle)

	for _, name in { "smiley", "duped_tokens", "quest_duped_tokens", "hide_duped_tokens" } do
		OnChange(name, DupedToggle)
	end

	OnChange("blooms", function(value: Types.ConfigValue?)
		BloomsToggle()
		if not value and not StateConfig.quest_near_blooms then
			EnabledTasks.blooms = nil
		end
	end)

	OnChange("hide_blooms", BloomsToggle)
end

OnChange("sprouts_enabled", SproutsToggle)
OnChange("sprouts_plant", SproutsToggle)

return true

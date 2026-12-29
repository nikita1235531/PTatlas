-- Share the same field bounds and distance metric as the boss scheduler.
local State = require("@s/state")
local Config = require("@s/core/config").State
local Battle = require("@s/features/battle")
local Field = require("@s/movement/field")
return {
	InRobo = require("@s/remotes").InRoboRound,
	FlatDistance = Battle.Distance,
	NearestField = function(pos) return Battle.Nearest(pos,Field) end,
	Running = function()
		return State.Active and Config.autofarm and not State.Context.Cancelled and State.Humanoid.Health > 0
	end,
}

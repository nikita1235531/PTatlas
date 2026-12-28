const Manager = require("@s/core/manager")
const State = require("@s/state")
const Config = require("@s/core/config").State
const Mobs = require("@s/listeners/state").Items.Mob
const Player = require("@s/services").LocalPlayer

-- Keep the live body as an obstacle and add its projected position.
-- Restrict this to ordinary mobs pursuing the local player.
Manager.Add("avoidmobs", function(context)
	if not Config.avoid_mobs then
		return true
	end
	const pos = State.Root.Position
	for mob in Mobs do
		const target = mob:FindFirstChild("Target")
		const body = mob:FindFirstChild("HumanoidRootPart")
		if
			not target
			or not target:IsA("ObjectValue")
			or not target.Value
			or (target.Value ~= Player and target.Value ~= Player.Character)
			or not body
			or not body:IsA("BasePart")
			or (body.Position - pos).Magnitude > 90
		then
			continue
		end
		local avoid = context.Avoid or {}
		context.Avoid = avoid
		const radius = if Config.ai_enabled then Config.ai_clearance else 10
		avoid[body] = radius
		if Config.ai_enabled and Config.ai_predict then
			const v = body.AssemblyLinearVelocity
			const offset = Vector3.new(v.X, 0, v.Z) * (Config.ai_horizon / 1000)
			if offset.Magnitude > 1 then
				avoid[body.Position + offset.Unit * math.min(radius * 1.5, offset.Magnitude)] = radius
			end
		end
	end
	return true
end, true, { "IgnoreField", "IgnoreAvoidMobs" })
Manager.EnabledTasks.avoidmobs = true
return nil

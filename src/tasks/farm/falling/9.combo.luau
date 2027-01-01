const Inside = require("@s/features/atlas/inside")
const Manager = require("@s/core/manager")
const State = require("@s/state")

const StateConfig = require("@s/core/config").State
const Bucket = require("@s/listeners/state").Items.ComboCoconut

const GetField = require("@s/tasks/farm/get_field")
const CheckRange = require("@s/tasks/farm/check_range")
const Hit = require("@s/utils/hit")

const GetBuffInfo = require("@s/remotes").GetBuffInfo
const Farm = require("@s/tasks/farm/falling/farm")

Manager.Add("combo", function(context, background: boolean?)
	if not next(Bucket) then
		Manager.EnabledTasks.combo = nil
		return true
	end

	-- stylua: ignore start
	const field = State.FieldName
	if not field then return false end
	-- stylua: ignore end

	if StateConfig.combo_amount < 100 then
		const started, combo = GetBuffInfo("Coconut Combo")

		if started and combo and workspace:GetServerTimeNow() - started < 10 and combo >= StateConfig.combo_amount then
			return true
		end
	end

	const speed = State.Humanoid.WalkSpeed
	const start_pos = State.Root.Position

	const now = os.clock()
	local nearest
	local deadline, distance = math.huge, math.huge

	for pos, data in Bucket do
		if not Inside(context, State, pos) then continue end
		if context.CenterFarm and not CheckRange(pos, context.Origin, context.Range) then continue end
		if GetField(pos, data, Bucket, pos) ~= field then
			continue
		end

		const dx, dz = pos.X - start_pos.X, pos.Z - start_pos.Z
		const gap = math.max(0, math.sqrt(dx*dx + dz*dz) - 7.9)
		if gap > 0 and speed <= 0 then continue end
		const arrival = if gap == 0 then now else now + gap / speed
		if arrival >= data.End or background and data.End - arrival > 1 then continue end

		if context.Avoid and Hit(context.Avoid, start_pos, pos) then
			continue
		end

		if data.End < deadline or data.End == deadline and gap < distance then
			nearest, deadline, distance = pos, data.End, gap
		end
	end

	if not nearest then
		return true
	end

	return Farm(context, Bucket, nearest, 64, background)
end, true, { "Loot", "NoWait" })
return nil

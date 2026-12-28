const Config = require("@s/core/config").State
const Manager = require("@s/core/manager")
const State = require("@s/state")

const Walk = require("@s/movement/token_walk")
const CheckRange = require("@s/tasks/farm/check_range")
const Hit = require("@s/utils/hit")

const Items = require("@s/listeners/state").Items
const Bucket = Items.Field
const TokensIdMap = Items.TokensIdMap

Manager.Add("tokenlink", function(context)
	if next(Config.priority_tokens) and not Config.smart_link then return true end
	const field_name = State.FieldName
	const field = if field_name then Bucket[field_name] else nil
	const bucket = if field then field.TokenLink else nil

	if not bucket or not next(bucket) then return true end
	if Config.smart_link and Config.ai_enabled then
		local count = 0
		local now = os.clock()
		for id, token in TokensIdMap do
			if token.Field == field_name and not bucket[id] and token.End > now then
				count += 1
				if count >= Config.link_min then break end
			end
		end
		if count < Config.link_min then
			local urgent = false
			for id in bucket do
				if TokensIdMap[id] and TokensIdMap[id].End-now < 2 then urgent=true break end
			end
			if not urgent then return true end
		end
	end

	const root = State.Root
	const start_pos = root.Position

	const speed = State.Humanoid.WalkSpeed
	const now = os.clock()

	local id, nearest
	local nearestd

	for i, pos in bucket do
		local area=State.FarmArea
		if area and not context.Loot and not context.IgnoreField and area.field==State.FieldName and
			(math.abs(pos.X-area.center.X)>area.size.X/2 or math.abs(pos.Z-area.center.Z)>area.size.Z/2) then continue end
		if not context.IgnoreHeight and math.abs(pos.Y - start_pos.Y) > 6 then
			continue
		end

		const dx = pos.X - start_pos.X
		const dz = pos.Z - start_pos.Z
		const distance = dx * dx + dz * dz

		if
			nearestd and distance >= nearestd
			or context.XFlame and not CheckRange(pos, context.Origin, context.Range)
			or context.Avoid and Hit(context.Avoid, start_pos, pos)
		then
			continue
		end

		const token = TokensIdMap[i]
		if not Walk.Reachable(token, math.sqrt(distance), speed, now) then
			continue
		end

		id = i
		nearest = pos
		nearestd = distance
	end

	return if nearest and id then Walk.Collect(context, nearest, bucket, id) else true
end, true, { "IgnorePrio" })

Manager.EnabledTasks.tokenlink = true
return nil

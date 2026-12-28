const Types = require("@s/types")
const Manager = require("@s/core/manager")
const State = require("@s/state")
const Config = require("@s/core/config").State
const CheckOverlap = require("@s/tasks/farm/avoid/32.overlap")
const CheckRange = require("@s/tasks/farm/check_range")
const Walk = require("@s/movement/token_walk")
const Hit = require("@s/utils/hit")
const Items = require("@s/listeners/state").Items

type Candidate = {
	Id: number,
	Source: Types.TokenBucket,
	Pos: Vector3,
	Cost: number,
	Distance: number,
	Expires: number,
}

-- Bound the two-pickup lookahead even during large loot drops.
const LIMIT = 8
const function choose(context: Types.Context): Candidate?
	const root = State.Root
	const start = root.Position
	const velocity = root.AssemblyLinearVelocity
	const pace = math.sqrt(velocity.X * velocity.X + velocity.Z * velocity.Z)
	const speed = State.Humanoid.WalkSpeed
	const now = os.clock()
	const restrict = not context.Loot and not context.Avoid and (Config.balloons or Config.marks)
	const options: { Candidate } = {}

	const function consider(source: Types.TokenBucket, id: number, pos: Vector3, priority: boolean?)
		if not context.IgnoreHeight and math.abs(pos.Y - start.Y) > 6 then
			return
		end
		const dx, dz = pos.X - start.X, pos.Z - start.Z
		const distance = math.sqrt(dx * dx + dz * dz)
		const record = Items.TokensIdMap[id]
		if not record or not Walk.Reachable(record, distance, speed, now) then
			return
		end
		if
			not CheckRange(pos, context.Origin, context.Range)
			or context.Avoid and Hit(context.Avoid, start, pos)
			or restrict and not priority and not CheckOverlap(pos)
		then
			return
		end

		-- Prefer a reachable expiring pickup and avoid unnecessary U-turns.
		const slack = record.End - now - distance / speed
		const turn = if pace > 2 and distance > 1
			then 1 - (velocity.X * dx + velocity.Z * dz) / (pace * distance)
			else 0
		const cost = distance + turn * 0.9 - 3 * math.clamp(1 - slack / 1.5, 0, 1)
		local index = #options + 1
		for i, other in options do
			if other.Id == id then
				return
			end
			if cost < other.Cost or cost == other.Cost and id < other.Id then
				index = i
				break
			end
		end
		if index > LIMIT then
			return
		end
		if #options == LIMIT then
			table.remove(options)
		end
		table.insert(options, index, {
			Id = id,
			Source = source,
			Pos = pos,
			Cost = cost,
			Distance = distance,
			Expires = record.End,
		})
	end

	const function scan(field: Types.FieldBucket)
		if context.Loot2 or not context.Loot and Config.honey_tokens then
			for i, pos in field.TreatToken do
				consider(field.TreatToken, i, pos)
			end
		end
		for i, buff in field.BuffToken do
			consider(field.BuffToken, i, buff.Pos)
		end
		for i, pos in field.Token do
			consider(field.Token, i, pos)
		end
		if context.IgnorePrio then
			for _, source in { field.PriorityToken, field.PriorityTokenLoot, field.TokenLink } do
				for i, pos in source do
					consider(source, i, pos, true)
				end
			end
		end
	end

	if context.IgnoreField then
		for _, field in Items.Field do
			scan(field)
		end
	elseif State.FieldName then
		const field = Items.Field[State.FieldName]
		if field then
			scan(field)
		end
	end

	local best, score = nil, math.huge
	for _, first in options do
		if first.Cost > score then
			break
		end
		local leg = 9
		for _, second in options do
			if first == second then
				continue
			end
			const dx, dz = second.Pos.X - first.Pos.X, second.Pos.Z - first.Pos.Z
			const gap = math.sqrt(dx * dx + dz * dz)
			if
				gap < leg
				and now + (first.Distance + gap) / speed + 0.25 < second.Expires
				and not (context.Avoid and Hit(context.Avoid, first.Pos, second.Pos))
			then
				leg = gap
			end
		end
		const total = first.Cost + 0.32 * leg
		if total < score then
			best, score = first, total
		end
	end
	return best
end

Manager.Add("token", function(context)
	const target = choose(context)
	if not target then
		return true
	end
	return Walk.Collect(context, target.Pos, target.Source, target.Id)
end, true)

Manager.EnabledTasks.token = true
return nil

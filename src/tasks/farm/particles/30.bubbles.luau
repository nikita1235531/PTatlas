const Inside = require("@s/features/atlas/inside")
const Manager = require("@s/core/manager")
const State = require("@s/state")

const Bucket = require("@s/listeners/state").Items.Bubble
const StateConfig = require("@s/core/config").State

const FarmParticle = require("@s/movement").FarmParticle
const GetBuffInfo = require("@s/remotes").GetBuffInfo

const GetField = require("@s/tasks/farm/get_field")
const CheckRange = require("@s/tasks/farm/check_range")
const Hit = require("@s/utils/hit")

const RANGE = 8.5
const Route = require("@s/features/ai/route")
const Session = require("@s/features/ai/session")

Manager.Add("bubbles", function(context)
	if not next(Bucket) then
		Manager.EnabledTasks.bubbles = nil
		return true
	end

	-- stylua: ignore start
	const field = State.FieldName
	if not field then return false end
	-- stylua: ignore end

	if
		not StateConfig.bubbles
		and not (StateConfig.ai_enabled and StateConfig.ai_bubble > 0)
		and not (StateConfig.pop_star and (GetBuffInfo("Pop Star Aura") or GetBuffInfo("Tidal Surge")))
	then
		return true
	end

	const root = State.Root
	const start_pos = root.Position

	const speed = State.Humanoid.WalkSpeed
	const now = os.clock()

	if speed <= 0 then
		return true
	end
	const smart = StateConfig.ai_enabled and StateConfig.ai_bubble > 0
	const options = {}
	local id
	local nearest, nearestd

	for i, data in Bucket do
		const pos = data.Position
		if not Inside(context, State, pos) then continue end

		if GetField(pos, data, Bucket, i) ~= field then
			continue
		end

		const dx = pos.X - start_pos.X
		const dz = pos.Z - start_pos.Z
		const distance = dx * dx + dz * dz

		if
			not smart and nearestd and distance >= nearestd
			or data.End <= now
			or data.End - now < (math.sqrt(distance) - RANGE) / speed
			or not CheckRange(pos, context.Origin, context.Range)
			or context.BalloonFarm and not require("@s/features/ai/under")(pos)
			or context.Avoid and Hit(context.Avoid, start_pos, pos)
		then
			continue
		end

		if smart then
			const gap = math.max(0, math.sqrt(distance) - RANGE)
			local bonus = if data.Gold then StateConfig.ai_gold else 0
			if Session.Stats.BlueBubbles then
				bonus+=math.min(6,6/math.max(1,data.End-now))
			end
			const cost = gap - bonus - StateConfig.ai_bubble * math.clamp(1 - (data.End - now) / 4, 0, 1)
			const limit = if Session.Limited(StateConfig) then 7 else StateConfig.perf_candidates
			if #options < limit or cost < options[limit].Cost then
				local n = #options + 1
				while n > 1 and cost < options[n - 1].Cost do
					n -= 1
				end
				table.insert(
					options,
					n,
					{ Id = i, Pos = pos, Cost = cost, Distance = gap, Bonus = bonus, Expires = data.End }
				)
				if #options > limit then
					table.remove(options)
				end
			end
		else
			id, nearest, nearestd = i, pos, distance
		end
	end

	if smart then
		const avoid = context.Avoid
		const path = Route(
			options,
			StateConfig.ai_depth,
			speed,
			now,
			0.05,
			if avoid
				then function(a, b)
					return Hit(avoid, a, b)
				end
				else nil,
			false, StateConfig.perf_budget, if StateConfig.steady_route then StateConfig.reverse_cost else nil, start_pos
		)
		if path[1] then
			local points = {}
			for _, entry in path do
				table.insert(points, entry.Pos)
			end
			Session.Route("Bubble", points)
			id, nearest = path[1].Id, path[1].Pos
			if Session.Stats.BlueBubbles then
				for i=1,math.min(#path,if Session.Stats.BluePop then 4 else 2) do
					local item=path[i]
					if context.Cancelled or context.Cancelled2 then return false end
					if not Bucket[item.Id] or item.Expires<=os.clock() then continue end
					if context.BalloonFarm and not require("@s/features/ai/under")(item.Pos) then break end
					if avoid and Hit(avoid,root.Position,item.Pos) then break end
					if not FarmParticle(item.Pos,RANGE,Bucket,item.Id,true) then return false end
				end
				return true
			end
		end
	end
	return if nearest and id then FarmParticle(nearest, RANGE, Bucket, id, true) else true
end, true, { "Loot" })
return nil

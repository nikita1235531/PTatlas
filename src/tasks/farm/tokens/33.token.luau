const Types = require("@s/types")
const Manager = require("@s/core/manager")
const State = require("@s/state")
const Config = require("@s/core/config").State
const CheckOverlap = require("@s/tasks/farm/avoid/32.overlap")
const CheckRange = require("@s/tasks/farm/check_range")
const Walk = require("@s/movement/token_walk")
const Hit = require("@s/utils/hit")
const Items = require("@s/listeners/state").Items

const Strategy = require("@s/features/ai/strategy")
const Route = require("@s/features/ai/route")
const Session = require("@s/features/ai/session")
const ZoneBonus = require("@s/features/ai/zones")
const GetBuffTile = require("@s/remotes").GetBuffTile

type Candidate = {
	Bonus: number,
	Id: number,
	Record: Types.Token,
	Source: Types.TokenBucket,
	Pos: Vector3,
	Cost: number,
	Distance: number,
	Expires: number,
	Buff: string?,
}

const function choose(context: Types.Context): { Candidate }
	const root = State.Root
	const start = root.Position
	const velocity = root.AssemblyLinearVelocity
	const pace = math.sqrt(velocity.X * velocity.X + velocity.Z * velocity.Z)
	const speed = State.Humanoid.WalkSpeed
	const now = os.clock()
	local shadow,group = nil, context.BalloonGroup
	if not context.BalloonFarm and Config.ai_enabled and Config.stay_under_balloons then
		local point,_,members=require("@s/features/ai/balloon")(context)
		shadow,group=point,members
	end
	const restrict = not shadow and not context.CenterFarm and not context.Loot and not context.Avoid and (Config.balloons or Config.marks)
	const options: { Candidate } = {}
	const ai = Config.ai_enabled
	const limit = if Session.Limited(Config) then 7 elseif ai then Config.perf_candidates else 8
	const fieldName = if not context.IgnoreField then State.FieldName else nil
	const boost = ai and Config.smart_boost and fieldName and Session.Stats.Boost == fieldName
	const buffs = {}
	local serverTime: number? = nil

	const function consider(source: Types.TokenBucket, id: number, pos: Vector3, priority: boolean?, buff: string?)
		local area=State.FarmArea
		if area and not context.Loot and not context.IgnoreField and area.field==State.FieldName and
			(math.abs(pos.X-area.center.X)>area.size.X/2 or math.abs(pos.Z-area.center.Z)>area.size.Z/2) then return end
		if not context.IgnoreHeight and math.abs(pos.Y - start.Y) > 6 then
			return
		end
		const dx, dz = pos.X - start.X, pos.Z - start.Z
		const distance = math.sqrt(dx * dx + dz * dz)
		const record = Items.TokensIdMap[id]
		if not record or not Walk.Reachable(record, distance, speed, now) then return end
		if ai and not context.Loot then
			if Config.smart_bear and record.PriorityName=="Bear Morph" and
				not require("@s/features/ai/timing").BearDue(workspace:GetServerTimeNow()+distance/math.max(speed,1),Config.bear_lead) then return end
			if Config.smart_link and record.PriorityName=="Token Link" then
				local bucket=Items.Field[record.Field]
				if bucket and not require("@s/features/ai/timing").LinkDue(Items.TokensIdMap,bucket.TokenLink,record.Field,
					now+distance/math.max(speed,1),record.End,Config.link_min,Config.priority_tokens) then return end
			end
		end
		if
			not CheckRange(pos, context.Origin, context.Range)
			or context.BalloonFarm and not require("@s/features/ai/under")(pos)
			or context.Avoid and Hit(context.Avoid, start, pos)
			or shadow and not priority and (pos.X-shadow.X)^2+(pos.Z-shadow.Z)^2>100
			or restrict and not priority and not CheckOverlap(pos)
		then
			return
		end

		-- Prefer a reachable expiring pickup and avoid unnecessary U-turns.
		const slack = record.End - now - distance / speed
		const turn = if pace > 2 and distance > 1
			then 1 - (velocity.X * dx + velocity.Z * dz) / (pace * distance)
			else 0
		local bonus = (if ai then Config.ai_urgency else 3) * math.clamp(1 - slack / 1.5, 0, 1)
		if ai and Config.steady_route and not priority and not record.Rare and slack>1.5 then
			bonus-=math.max(0,turn-1)*Config.reverse_cost
		end
		if group then
			for _,p in group do
				if (pos.X-p.X)^2+(pos.Z-p.Z)^2<=100 then bonus+=3 end
			end
		end
		if ai and fieldName and not context.Loot then
			bonus += (ZoneBonus(fieldName, pos, now) + Session.Score(fieldName, pos, now, Config,start)) * (if boost then 1.6 else 1)
		end
		if ai and not context.Loot and Config.ai_buffs and buff then
			if buffs[buff] == nil then
				const tile = GetBuffTile(buff)
				serverTime = serverTime or workspace:GetServerTimeNow()
				buffs[buff] = Strategy.TimeLeft(tile, serverTime)
			end
			bonus += (if boost then 1.5 else 1) * Config.ai_buff_weight * math.clamp(1 - (buffs[buff] - distance / speed) / Config.ai_refresh, 0, 1)
		end
		-- Loot scans merge every bucket. Keep rare drops ahead of dense
		-- clusters of common pickups even when the candidate list is full.
		const rare = context.Loot and record.Rare
		const cost = distance + turn * (if ai then Config.ai_turn else 0.9) - bonus - (if rare then 10000 else 0)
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
		if index > limit then
			return
		end
		if #options == limit then
			table.remove(options)
		end
		table.insert(options, index, {
			Id = id,
			Record = record,
			Source = source,
			Pos = pos,
			Cost = cost,
			Bonus = bonus,
			Distance = math.max(0, distance - math.min(if ai then Config.ai_radius else 1.1, 1.1)),
			Expires = record.End,
			Buff = buff,
		})
	end

	const function scan(field: Types.FieldBucket)
		if context.Loot2 or not context.Loot and Config.honey_tokens then
			for i, pos in field.TreatToken do
				consider(field.TreatToken, i, pos)
			end
		end
		for i, buff in field.BuffToken do
			consider(field.BuffToken, i, buff.Pos, false, buff.Name)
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

	const avoid = context.Avoid
	const blocked = if avoid
		then function(a, b)
			return Hit(avoid, a, b)
		end
		else nil
	return Route(
		options,
		if ai then Config.ai_depth else 2,
		speed,
		now,
		if context.DropOrigin then math.max(0.32, Session.PickupWait(Config)) else Session.PickupWait(Config),
		blocked,
		ai and Config.smart_combo,
		if ai and Config.perf_budget then Config.perf_budget*(if Session.Limited(Config) then 0.5 else 1) else nil,
		if ai and Config.steady_route then Config.reverse_cost else nil,start, ai and Config.token_magnet
	)
end

local nextScan=0
Manager.Add("token", function(context)
	-- Throttle empty scans only. Never delay the next pickup or a loot run.
	local throttle=Config.ai_enabled and not context.Loot and not context.IgnoreField and (Config.perf_interval or 0)>0
	if throttle and os.clock()<nextScan then
		-- A spawn can interrupt the flower walk during this interval.
		-- Checking bucket heads is constant time and also catches a changed field.
		const bucket = Items.Field[State.FieldName]
		if not bucket or not (next(bucket.Token) or next(bucket.BuffToken)
			or (Config.honey_tokens or context.Loot2) and next(bucket.TreatToken)
			or context.IgnorePrio and (next(bucket.PriorityToken) or next(bucket.PriorityTokenLoot) or next(bucket.TokenLink))) then
			return true
		end
	end
	const path = choose(context)
	const target = path[1]
	if not target then
		if throttle then nextScan=os.clock()+Config.perf_interval/1000*(if Session.Limited(Config) then 2 else 1) end
		return true
	end
	if Walk.Collect(context, target.Pos, target.Source, target.Id, path) then return true end
	if context.Cancelled or context.Cancelled2 or State.Humanoid.Health <= 0 then return false end
	-- Re-evaluate positions, hazards and deadlines once before yielding to the queue.
	const alternate = choose(context)
	const nextTarget = alternate[1]
	if not nextTarget or nextTarget.Id == target.Id then return false end
	return Walk.Collect(context, nextTarget.Pos, nextTarget.Source, nextTarget.Id, alternate)
end, true)

Manager.EnabledTasks.token = true
return nil

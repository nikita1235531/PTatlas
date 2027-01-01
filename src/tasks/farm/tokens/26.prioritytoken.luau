const Strategy = require("@s/features/ai/strategy")
const Types = require("@s/types")
const StateConfig = require("@s/core/config").State
const Manager = require("@s/core/manager")
const State = require("@s/state")

const Walk = require("@s/movement/token_walk")
const CheckRange = require("@s/tasks/farm/check_range")
const Hit = require("@s/utils/hit")
const GetBuffTile = require("@s/remotes").GetBuffTile

const Items = require("@s/listeners/state").Items
const Bucket = Items.Field
const TokensIdMap = Items.TokensIdMap

Manager.Add("prioritytoken", function(context, loot: boolean?)
	const field = State.FieldName
	const bucket = if field then Bucket[field] else nil

	if not bucket then
		return false
	end

	const root = State.Root
	const start_pos = root.Position

	const speed = State.Humanoid.WalkSpeed
	const farmingAI = StateConfig.ai_enabled and not loot and not context.Loot
	const dynamic = farmingAI and StateConfig.smart_priority
	const smartBear = farmingAI and StateConfig.smart_bear
	const server_time = workspace:GetServerTimeNow()
	const now = os.clock()

	local ranks = {}
	for index, name in string.split(StateConfig.token_order or "", "|") do
		if StateConfig.priority_tokens[name] then ranks[name] = index end
	end
	local bestRank = math.huge
	local id_bucket
	local id, nearest, nearestd

	const function consider(source: Types.TokenBucket, i: number, pos: Vector3)
		local area=State.FarmArea
		if area and not context.Loot and not context.IgnoreField and area.field==State.FieldName and
			(math.abs(pos.X-area.center.X)>area.size.X/2 or math.abs(pos.Z-area.center.Z)>area.size.Z/2) then return end
		if not context.IgnoreHeight and math.abs(pos.Y - start_pos.Y) > 6 then
			return
		end

		const dx = pos.X - start_pos.X
		const dz = pos.Z - start_pos.Z
		const distance = dx * dx + dz * dz

		const record = TokensIdMap[i]
		const name = record and record.PriorityName
		if farmingAI and StateConfig.smart_link and source == bucket.TokenLink then return end
		local rank = if record and record.Rare then -math.huge elseif name and StateConfig.priority_tokens[name] then ranks[name] or 10000 else math.huge
		if smartBear and name == "Bear Morph" then
			if not require("@s/features/ai/timing").BearDue(server_time+math.sqrt(distance)/math.max(speed,1),StateConfig.bear_lead) then return end
			rank = -100
		end
		if dynamic and source == bucket.BuffToken and speed > 0 then
			const buff = bucket.BuffToken[i]
			if buff then
				rank = Strategy.Rank(math.min(rank, 15000), GetBuffTile(buff.Name), server_time + math.sqrt(distance)/speed, StateConfig.ai_refresh)
			end
		end
		if
			rank > bestRank or rank == bestRank and nearestd and distance >= nearestd
			or context.BalloonFarm and not require("@s/features/ai/under")(pos)
			or (context.CenterFarm or context.XFlame) and not CheckRange(pos, context.Origin, context.Range)
			or context.Avoid and Hit(context.Avoid, start_pos, pos)
		then
			return
		end

		if not Walk.Reachable(record, math.sqrt(distance), speed, now) then
			return
		end

		bestRank = rank
		id_bucket = source
		id = i
		nearest = pos
		nearestd = distance
	end

	for i, pos in bucket.PriorityTokenLoot do
		consider(bucket.PriorityTokenLoot, i, pos)
	end

	-- Read the profile at selection time so enabling or clearing priorities
	-- also affects tokens already on the field. Keep their original buckets.
	const selected = StateConfig.priority_tokens
	if next(selected) or dynamic or smartBear then
		for _, source in { bucket.TokenLink, bucket.TreatToken } do
			for i, pos in source do
				const record = TokensIdMap[i]
				if source == bucket.TokenLink and next(selected) or record and record.PriorityName and selected[record.PriorityName] then
					consider(source, i, pos)
				end
			end
		end
		for i, pos in bucket.Token do
			const token = TokensIdMap[i]
			if token and token.PriorityName and (selected[token.PriorityName] or smartBear and token.PriorityName=="Bear Morph") then
				consider(bucket.Token, i, pos)
			end
		end
		for i, buff in bucket.BuffToken do
			const token = TokensIdMap[i]
			if (token and token.PriorityName and (selected[token.PriorityName] or smartBear and token.PriorityName=="Bear Morph")) or (dynamic and speed > 0
				and CheckRange(buff.Pos, context.Origin, context.Range)
				and Strategy.Rank(15000, GetBuffTile(buff.Name), server_time + (buff.Pos-start_pos).Magnitude/speed, StateConfig.ai_refresh) < 0) then
				consider(bucket.BuffToken, i, buff.Pos)
			end
		end
	end

	if not loot then
		for i, pos in bucket.PriorityToken do
			consider(bucket.PriorityToken, i, pos)
		end

		if dynamic then
			return if nearest and id then Walk.Collect(context, nearest, id_bucket, id) else true
		end

		const bucket_buff = bucket.BuffToken
		local nearest_time, buff_dist

		const prio_dist = nearestd

		for i, data in bucket_buff do
			const pos = data.Pos
			local area=State.FarmArea
			if area and not context.IgnoreField and area.field==field and
				(math.abs(pos.X-area.center.X)>area.size.X/2 or math.abs(pos.Z-area.center.Z)>area.size.Z/2) then continue end
			if not context.IgnoreHeight and math.abs(pos.Y - start_pos.Y) > 6 then
				continue
			end

			const dx = pos.X - start_pos.X
			const dz = pos.Z - start_pos.Z
			const distance = dx * dx + dz * dz

			if context.BalloonFarm and not require("@s/features/ai/under")(pos) then continue end
			if bestRank < math.huge or prio_dist and distance >= prio_dist then
				continue
			end

			const tile = GetBuffTile(data.Name)
			const time_left, time_left_p = Strategy.TimeLeft(tile, server_time)

			if
				time_left > (if StateConfig.ai_enabled and StateConfig.ai_buffs then StateConfig.ai_refresh else 4)
				or nearest_time and time_left_p > nearest_time
				or nearest_time and time_left_p == nearest_time and buff_dist and distance >= buff_dist
				or not CheckRange(pos, context.Origin, context.Range)
				or context.Avoid and Hit(context.Avoid, start_pos, pos)
			then
				continue
			end

			const token = TokensIdMap[i]
			if not Walk.Reachable(token, math.sqrt(distance), speed, now) then
				continue
			end

			nearest_time = time_left_p
			buff_dist = distance

			id_bucket = bucket_buff
			id = i
			nearest = pos
			nearestd = distance
		end
	end

	return if nearest and id then Walk.Collect(context, nearest, id_bucket, id) else true
end, true, { "IgnorePrio" })

Manager.EnabledTasks.prioritytoken = true
return nil

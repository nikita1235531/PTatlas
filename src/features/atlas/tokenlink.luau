-- Copyright (C) 2026 Chris12089
-- SPDX-License-Identifier: AGPL-3.0-only
-- Atlas BSS 5577091, src/tasks/farm/tokens/25.tokenlink.luau
-- PTatlas adaptation: shared token pickup confirmation, retries and map bounds.
const Inside = require("@s/features/atlas/inside")
const State = require("@s/state")

const Walk = require("@s/movement/token_walk")
const CheckRange = require("@s/tasks/farm/check_range")
const Hit = require("@s/utils/hit")

const Items = require("@s/listeners/state").Items
const Bucket = Items.Field
const TokensIdMap = Items.TokensIdMap

return function(context)
	const field_name = State.FieldName
	const field = if field_name then Bucket[field_name] else nil
	const bucket = if field then field.TokenLink else nil

	if not bucket then
		return false
	end

	const root = State.Root
	const start_pos = root.Position

	const speed = State.Humanoid.WalkSpeed
	const now = os.clock()

	local id, nearest
	local nearestd

	for i, pos in bucket do
		if not Inside(context, State, pos) then continue end
		if not context.IgnoreHeight and math.abs(pos.Y - start_pos.Y) > 6 then
			continue
		end

		const dx = pos.X - start_pos.X
		const dz = pos.Z - start_pos.Z
		const distance = dx * dx + dz * dz

		if
			nearestd and distance >= nearestd
			or (context.CenterFarm or context.XFlame) and not CheckRange(pos, context.Origin, context.Range)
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
end

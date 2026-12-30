const Items = require("@s/listeners/state").Items
const Config = require("@s/core/config").State
const Session = require("@s/features/ai/session")
const Field = require("@s/movement/field")
local revision
local cachedBalloonWeight
local cached, nextUpdate = nil, 0
const cells = {}

-- Bin effects once per refresh. Token scoring only visits nearby zones.
const function add(pos: Vector3, radius: number, weight: number, expires: number?)
	if weight <= 0 then
		return
	end
	const zone = { pos = pos, radius = radius * radius, weight = weight, expires = expires }
	for x = math.floor((pos.X - radius) / 16), math.floor((pos.X + radius) / 16) do
		for z = math.floor((pos.Z - radius) / 16), math.floor((pos.Z + radius) / 16) do
			const key = x * 65536 + z
			local list = cells[key]
			if not list then
				list = {}
				cells[key] = list
			end
			table.insert(list, zone)
		end
	end
end

const function refresh(field: string, now: number)
	local weightBalloon = if Config.stay_under_balloons or Config.balloons then Config.ai_balloon else 0
	if cached == field and now < nextUpdate and cachedBalloonWeight == weightBalloon and revision == Items.BalloonRevision then
		return
	end
	cached, nextUpdate = field, now + Config.perf_zones / 1000 * (if Session.Limited(Config) then 2 else 1)
	table.clear(cells)
	revision = Items.BalloonRevision
	cachedBalloonWeight = weightBalloon
	if weightBalloon > 0 then
		for _, data in Items.Balloon do
			const pos = data.Body.Position
			if Field.Find(pos) == field then
				add(pos, 10, Config.ai_balloon)
			end
		end
	end
	local weight = Session.Stats.TestMarkWeight or Config.ai_mark
	if weight > 0 then
		for _, data in Items.Mark do
			if Field.Find(data.Position) == field then
				add(data.Position, data.Radius, weight)
			end
		end
	end
	if Config.ai_flame > 0 then
		for pos, data in Items.Flame do
			if data.Active and Field.Find(pos) == field then
				add(pos, 15, Config.ai_flame, data.End)
			end
		end
	end
	if Config.ai_bubble > 0 then
		for _, data in Items.Bubble do
			if Field.Find(data.Position) == field then
				add(data.Position, 8, Config.ai_bubble + (if data.Gold then Config.ai_gold else 0), data.End)
			end
		end
	end
end

return function(field: string, pos: Vector3, now: number): number
	refresh(field, now)
	const list = cells[math.floor(pos.X / 16) * 65536 + math.floor(pos.Z / 16)]
	if not list then
		return 0
	end
	local bonus = 0
	for _, zone in list do
		const dx, dz = pos.X - zone.pos.X, pos.Z - zone.pos.Z
		if (not zone.expires or now < zone.expires) and dx * dx + dz * dz <= zone.radius then
			bonus += zone.weight
		end
	end
	return math.min(20, bonus)
end

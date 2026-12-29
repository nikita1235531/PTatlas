local State = require("@s/state")
local balloons = require("@s/listeners/state").Items.Balloon
local inRange = require("@s/tasks/farm/check_range")
local selected

-- Use the same projected shadow for normal tokens and flower movement.
return function(context)
	if context.Loot or context.IgnoreField or context.CenterFarm or context.Avoid then return end
	local area = State.FarmArea
	if area and area.field ~= State.FieldName then area = nil end
	local center = area and area.center or State.FieldPosition
	local size = area and area.size or State.FieldSize
	if not center or not size then return end
	local start = State.Root.Position
	local best, shadow, distance = nil, nil, math.huge
	for id, data in balloons do
		local p = data.Body.Position
		if math.abs(p.X-center.X)>size.X/2 or math.abs(p.Z-center.Z)>size.Z/2 then continue end
		local ground = Vector3.new(p.X, center.Y, p.Z)
		if not inRange(ground,context.Origin,context.Range) then continue end
		local d = (ground-start).Magnitude
		if id == selected or d < distance then
			best, shadow, distance = id, ground, d
			if id == selected then break end
		end
	end
	selected = best
	if not shadow then return end
	local angle = math.atan2(start.Z-shadow.Z,start.X-shadow.X)
	for i=1,8 do
		local a = angle + i*math.pi/4
		local point = shadow + Vector3.new(math.cos(a),0,math.sin(a))*8
		if math.abs(point.X-center.X)<=size.X/2 and math.abs(point.Z-center.Z)<=size.Z/2
			and (point.X-start.X)^2+(point.Z-start.Z)^2>16 and inRange(point,context.Origin,context.Range) then
			return shadow, point
		end
	end
	if (shadow.X-start.X)^2+(shadow.Z-start.Z)^2>16 then return shadow, shadow end
end

-- Sample only our field balloons. Never infer fullness from visual size alone.
local function value(model, key)
	local v = model:GetAttribute(key)
	if v ~= nil then
		return v
	end
	local child = model:FindFirstChild(key)
	if child and child:IsA("ValueBase") then
		return child.Value
	end
end

local scales = {K = 1e3, M = 1e6, B = 1e9, T = 1e12}
local function fullLabel(body)
	local gui = body:FindFirstChild("Gui")
	local bar = gui and gui:FindFirstChild("Bar")
	local label = bar and bar:FindFirstChild("TextLabel")
	if not label or not label:IsA("TextLabel") then
		return false
	end
	local text = label.Text:gsub(",", "")
	if text:upper():match("%f[%a]FULL%f[%A]") or text:match("%f[%d]100%%") then
		return true
	end
	local a, b = text:match("([%d%.]+%a?)%s*/%s*([%d%.]+%a?)%s*$")
	if not a then return false end
	local function amount(raw)
		local digits, unit = raw:upper():match("^(%d+%.?%d*)([KMBT]?)$")
		if not digits then return nil end
		local scale = scales[unit] or 1
		return tonumber(digits) * scale
	end
	local used, capacity = amount(a), amount(b)
	return used ~= nil and capacity ~= nil and capacity > 0 and used >= capacity
end

return function(model, data, now)
	local body = data.Body
	local p = body.Position
	local last = data.SamplePos
	if last and now > data.SampleTime then
		local delta = p - last
		local dt = now - data.SampleTime
		local horizontal = delta.X * delta.X + delta.Z * delta.Z
		-- Two consecutive samples in the same direction suppress idle bobbing.
		if horizontal > (5 * dt) ^ 2 or delta.Y > 9 * dt then
			if data.Motion and data.Motion:Dot(delta) > 0 and (p - data.Anchor).Magnitude >= 2.5 then
				return false
			end
			if not data.Motion or data.Motion:Dot(delta) <= 0 then
				data.Anchor = last
			end
			data.Motion = delta
		else
			data.Motion = nil
		end
	end
	data.SamplePos, data.SampleTime = p, now
	local pollen, capacity = value(model, "Pollen"), value(model, "Capacity")
	if type(pollen) == "number" and type(capacity) == "number" and capacity > 0 then
		if pollen >= capacity then return false end
		-- Smooth successive samples. Discard the forecast on a reset or plateau.
		if not data.PollenTime or now-data.PollenTime>=0.5 then
			local rate = if data.PollenTime then (pollen-data.PollenSample)/(now-data.PollenTime) else 0
			data.PollenRate = if rate>0 then (data.PollenRate or rate)*0.65 + rate*0.35 else nil
			data.FillAt = if data.PollenRate then now+(capacity-pollen)/data.PollenRate else nil
			data.PollenSample, data.PollenTime = pollen, now
		end
	else
		data.PollenTime, data.PollenRate, data.FillAt = nil, nil, nil
		if fullLabel(body) then return false end
	end
	local left = value(model, "TimeLeft")
	data.EndsAt = if type(left)=="number" then now+left else nil
	return not (
		type(left) == "number" and left <= 0
		or value(model, "Full") == true
		or value(model, "IsFull") == true
		or value(model, "Returning") == true
		or value(model, "Leaving") == true
		or value(model, "GoingToHive") == true
	)
end

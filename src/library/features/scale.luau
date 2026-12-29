local Config = require("@s/core/config")
local function factor()
	return math.clamp(tonumber(Config.State.ui_scale) or 100, 60, 160) / 100
end

-- Window dimensions are logical pixels. Drag positions and viewport bounds are physical pixels.
local function fit(viewport,minimum)
	local function axis(length,limit)
		return if length>16 then (length-16)/math.max(1,limit) else 1
	end
	return math.min(factor(),axis(viewport.X,minimum.X),axis(viewport.Y,minimum.Y))
end

local function bind(node,screen,update)
	local connection=screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
	node.Destroying:Once(function() connection:Disconnect() end)
	node.Destroying:Once(Config.Subscribe("ui_scale",update))
	update()
end
local function of(node)
	while node and not node:IsA("ScreenGui") do
		local zoom=node:FindFirstChild("UniverseScale")
		if zoom then return zoom.Scale end
		node=node.Parent
	end
	return 1
end
return {Factor=factor,Fit=fit,Bind=bind,Of=of}

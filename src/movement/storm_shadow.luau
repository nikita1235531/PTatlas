local Asset = require("@s/movement/storm_mesh")
local RunService = require("@s/services").RunService
local scale = Asset.Scale
local renderName = "PTatlasStormShadowVisibility"
-- Cosmetic model, local to this client. Its parts never participate in physics.
local craft, wings
local function build()
	local model = Instance.new("Model")
	model.Name = "PTatlas Storm Shadow"
	local steel = Color3.fromRGB(102,116,123)
	local top = Color3.fromRGB(146,157,161)
	local edge = Color3.fromRGB(68,80,89)
	local dark = Color3.fromRGB(27,37,44)
	local amber = Color3.fromRGB(255,182,57)
	local function piece(name, size, offset, color, class)
		local part = Instance.new(class or "Part")
		part.Name = name
		part.Size = size
		part.CFrame = offset
		part.Color = color
		part.Material = Enum.Material.SmoothPlastic
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true,false,false,false
		part.CastShadow = false
		part.Parent = model
		return part
	end
	local v, at, rotate = Vector3.new, CFrame.new, CFrame.Angles
	model.PrimaryPart = piece("Fuselage",v(1.34,0.93,6.35),at(),steel)
	piece("Spine",v(1.06,0.18,5.93),at(0,0.5,0.1),top)
	piece("Chin",v(1.12,0.22,5.6),at(0,-0.5,0),edge)
	piece("Nose",v(1.32,0.86,1.56),at(0,-0.03,-3.94),steel,"WedgePart")
	piece("Sensor",v(1.14,0.62,1.43),at(0,-0.23,-4.13),dark).Shape = Enum.PartType.Ball
	piece("Band",v(1.355,0.95,0.12),at(0,0,-2.63),amber)
	piece("Intake",v(0.86,0.38,1.85),at(0,-0.66,1.66),edge)
	piece("Inlet",v(0.66,0.23,0.05),at(0,-0.66,0.72),dark)
	local function ring(name,z,diameter,length,color)
		local part = piece(name,v(length,diameter,diameter),at(0,0,z)*rotate(0,math.pi/2,0),color)
		part.Shape = Enum.PartType.Cylinder
		return part
	end
	ring("Nozzle",3.28,0.9,0.35,edge)
	ring("Exhaust",3.46,0.71,0.05,dark)
	ring("Glow",3.5,0.46,0.04,amber).Material = Enum.Material.Neon
	wings = {}
	for _, side in {-1,1} do
		piece("Tailplane",v(1.17,0.08,0.55),at(side*1.12,0,2.77)*rotate(0,-side*0.25,0),steel)
		piece("Fin",v(0.09,1.04,0.86),at(side*0.76,0.72,2.78)*rotate(0,0,-side*0.48),edge,"WedgePart")
		piece("Shoulder",v(0.18,0.16,5.84),at(side*0.59,0.45,0.09)*rotate(0,0,math.pi/4),steel)
		local wing = piece("Wing",v(3.12,0.11,0.72),at(),top)
		local tip = piece("Wingtip",v(0.19,0.12,0.72),at(),edge)
		table.insert(wings,{side=side,wing=wing,tip=tip})
	end
	model:ScaleTo(scale)
	return model
end

return function(character, origin, delta)
	if delta.Magnitude < 0.01 then return nil end
	local visual = Asset.Get()
	if not visual then
		craft = craft or build()
		visual = craft
	end
	local up = if math.abs(delta.Unit.Y)>0.99 then Vector3.zAxis else Vector3.yAxis
	local rotation = CFrame.lookAt(Vector3.zero,delta.Unit,up)
	local hidden = {}
	local elapsed, closed = 0,false
	local bound, removing = false, nil
	local function hide(part)
		if not closed and (part:IsA("BasePart") or part:IsA("Decal")) then
			if hidden[part] == nil then hidden[part] = part.LocalTransparencyModifier end
			part.LocalTransparencyModifier = 1
		end
	end
	local function restore(part)
		local old = hidden[part]
		if old == nil then return end
		hidden[part] = nil
		pcall(function() part.LocalTransparencyModifier = old end)
	end
	local function keepHidden()
		if closed then return end
		-- The camera can rewrite local transparency after a zoom or Shift Lock change.
		for part in hidden do
			if part.LocalTransparencyModifier ~= 1 then part.LocalTransparencyModifier = 1 end
		end
	end
	local function close()
		if closed then return end
		closed = true
		if bound then RunService:UnbindFromRenderStep(renderName) end
		if removing then removing:Disconnect() end
		visual.Parent = nil
		for part in hidden do restore(part) end
	end
	local function update(pos,dt)
		local frame = CFrame.new(pos) * rotation
		local loaded = Asset.Get()
		if loaded and visual ~= loaded then
			visual.Parent = nil
			visual = loaded
			visual:PivotTo(frame)
			visual.Parent = workspace
		else
			visual:PivotTo(frame)
		end
		if visual == craft and elapsed < 0.32 then
			elapsed += dt
			local angle = 0.19 + 1.28 * math.max(0,1-elapsed/0.32)^2
			for _,item in wings do
				local side = item.side
				local pivot = frame * CFrame.new(side*0.46*scale,0.38*scale,-0.95*scale) * CFrame.Angles(0,-side*angle,0)
				item.wing.CFrame = pivot * CFrame.new(side*1.56*scale,0,0)
				item.tip.CFrame = pivot * CFrame.new(side*3.13*scale,0,0)
			end
		end
	end
	local ok, err = pcall(function()
		update(origin,0)
		for _,part in character:GetDescendants() do hide(part) end
		removing = character.DescendantRemoving:Connect(restore)
		RunService:BindToRenderStep(renderName, Enum.RenderPriority.Last.Value, keepHidden)
		bound = true
		visual.Parent = workspace
	end)
	if not ok then close() error(err) end
	return { Move=update, Hide=hide, Close=close }
end

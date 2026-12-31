local Asset = require("@s/movement/storm_mesh")
local Services = require("@s/services")
local RunService = Services.RunService
-- Cosmetic model, local to this client. Its parts never participate in physics.
local cachedCraft, cachedWings
local function build(scale)
	local model = Instance.new("Model")
	model.Name = "Universe Storm Shadow"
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
	local wings = {}
	for _, side in {-1,1} do
		piece("Tailplane",v(1.17,0.08,0.55),at(side*1.12,0,2.77)*rotate(0,-side*0.25,0),steel)
		piece("Fin",v(0.09,1.04,0.86),at(side*0.76,0.72,2.78)*rotate(0,0,-side*0.48),edge,"WedgePart")
		piece("Shoulder",v(0.18,0.16,5.84),at(side*0.59,0.45,0.09)*rotate(0,0,math.pi/4),steel)
		local wing = piece("Wing",v(3.12,0.11,0.72),at(),top)
		local tip = piece("Wingtip",v(0.19,0.12,0.72),at(),edge)
		table.insert(wings,{side=side,wing=wing,tip=tip})
	end
	model:ScaleTo(scale)
	return model, wings
end

local meshSize
local function begin(character, origin, delta, options, peer)
	local renderName = "UniverseStormShadowVisibility" .. (peer or "")
	local craft, wings
	if not peer then craft,wings=cachedCraft,cachedWings end
	if options and options.previewOnly then
		local model,parts=build(1)
		for _,item in parts do
			local pivot=CFrame.new(item.side*0.46,0.38,-0.95)*CFrame.Angles(0,-item.side*0.19,0)
			item.wing.CFrame=pivot*CFrame.new(item.side*1.56,0,0)
			item.tip.CFrame=pivot*CFrame.new(item.side*3.12,0,0)
		end
		model:ScaleTo(options.size)
		return model
	end
	if delta.Magnitude < 0.01 then return nil end
	local mode=options and options.flight_model or "Storm Shadow"
	local scale=math.clamp(options and options.flight_scale or Asset.Scale,1,10)
	local visual
	if mode=="Storm Shadow" then
		Asset.Preload()
		local loaded, failed = Asset.Get()
		if not loaded and not failed then
			-- Keep the avatar visible while the mesh is being prepared. No
			-- background callback can attach a visual after the flight ends.
			local active, cancelled = nil, false
			return {
				Move=function(pos,dt,direction)
					if cancelled then return end
					if active then active.Move(pos,dt,direction) return end
					local ready, unavailable = Asset.Get()
					if ready or unavailable then
						active = begin(character,pos,direction or delta,options,peer)
					end
				end,
				Hide=function(part)
					if active and not cancelled then active.Hide(part) end
				end,
				Close=function()
					cancelled = true
					if active then active.Close() end
				end,
			}
		end
		visual = loaded
		if peer and loaded then
			visual = loaded:Clone()
			if visual then visual:ClearAllChildren() end
		end
		if visual then
			meshSize=meshSize or visual.Size/Asset.Scale
			visual.Size=meshSize*scale
		end
	end
	local camera=options and options.flight_cam and workspace.CurrentCamera
	local oldType,oldFrame
	if camera then oldType,oldFrame=camera.CameraType,camera.CFrame end
	local fx
	if not visual then
		if not craft then
			craft,wings=build(scale)
			if not peer then cachedCraft,cachedWings=craft,wings end
		end
		craft:ScaleTo(scale)
		for _,item in wings do
			local width=if mode=="Glider" then 5 elseif mode=="Delta" then 3.8 else 3.12
			item.width=width
			item.wing.Size=Vector3.new(width,0.11,if mode=="Delta" then 2.2 else 0.72)*scale
		end
		visual = craft
	end
	local up = if math.abs(delta.Unit.Y)>0.99 then Vector3.zAxis else Vector3.yAxis
	local rotation = CFrame.lookAt(Vector3.zero,delta.Unit,up)
	local hidden = {}
	local panels = {}
	local guiAdded,guiRemoved,added
	local elapsed, closed = 0,false
	local bound, removing = false, nil
	local function hide(part)
		if closed then return end
		if part:IsA("SurfaceGui") or part:IsA("BillboardGui") then
			if panels[part] == nil then panels[part] = part.Enabled end
			part.Enabled = false
		elseif part:IsA("BasePart") or part:IsA("Decal") then
			if hidden[part] == nil then hidden[part] = part.LocalTransparencyModifier end
			part.LocalTransparencyModifier = 1
		end
	end
	local function attached(gui)
		if closed or not (gui:IsA("SurfaceGui") or gui:IsA("BillboardGui")) then return end
		if gui.Adornee and gui.Adornee:IsDescendantOf(character) then hide(gui) end
	end
	local function restore(part)
		if panels[part] ~= nil then
			local enabled = panels[part]
			panels[part] = nil
			pcall(function() part.Enabled = enabled end)
			return
		end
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
		for gui in panels do
			if gui.Enabled then gui.Enabled = false end
		end
	end
	local function close()
		if closed then return end
		closed = true
		if fx then fx:Destroy() end
		if camera and camera.Parent then camera.CameraType=oldType camera.CFrame=oldFrame end
		if bound then RunService:UnbindFromRenderStep(renderName) end
		if added then added:Disconnect() end
		if removing then removing:Disconnect() end
		if guiAdded then guiAdded:Disconnect() end
		if guiRemoved then guiRemoved:Disconnect() end
		visual.Parent = nil
		if peer then visual:Destroy() end
		for part in hidden do restore(part) end
		for gui in panels do restore(gui) end
	end
	local function update(pos,dt,direction)
		if peer and direction and direction.Magnitude > 0.01 then
			local forward = direction.Unit
			-- Retain the previous bank reference near vertical flight.
			local reference = if math.abs(forward.Y) > 0.96 then rotation.UpVector else Vector3.yAxis
			if math.abs(reference:Dot(forward)) > 0.995 then reference = Vector3.zAxis end
			local goal = CFrame.lookAt(Vector3.zero, forward, reference)
			rotation = rotation:Lerp(goal, 1 - math.exp(-15 * dt))
		end
		elapsed+=dt
		local roll=if options then math.sin(elapsed*1.7)*0.12 else 0
		local frame = CFrame.new(pos) * rotation * CFrame.Angles(0,0,roll)
		if camera and camera.Parent then
			camera.CameraType=Enum.CameraType.Scriptable
			local eye=frame:PointToWorldSpace(Vector3.new(2,3,10)*scale)
			camera.CFrame=camera.CFrame:Lerp(CFrame.lookAt(eye,pos+delta.Unit*scale),1-math.exp(-7*dt))
		end
		visual:PivotTo(frame)
		if options and options.flight_fx then
			if not fx then
				fx=Instance.new("Attachment")
				fx.Position=Vector3.new(0,0,3.55*scale)
				local fire=Instance.new("Fire",fx)
				fire.Size=1.4*scale
				fire.Heat=0
				local smoke=Instance.new("Smoke",fx)
				smoke.Opacity=0.28
				smoke.Size=1.25*scale
				smoke.RiseVelocity=1
			end
			fx.Parent=if visual==craft then craft.PrimaryPart else visual
		end
		if visual == craft then
			local angle = (if mode=="Delta" then 0.75 elseif mode=="Glider" then 0.04 else 0.19) + 1.28 * math.max(0,1-elapsed/0.32)^2
			for _,item in wings do
				local side = item.side
				local pivot = frame * CFrame.new(side*0.46*scale,0.38*scale,-0.95*scale) * CFrame.Angles(0,-side*angle,0)
				item.wing.CFrame = pivot * CFrame.new(side*item.width*0.5*scale,0,0)
				item.tip.CFrame = pivot * CFrame.new(side*item.width*scale,0,0)
			end
		end
	end
	local ok, err = pcall(function()
		update(origin,0)
		for _,part in character:GetDescendants() do hide(part) end
		removing = character.DescendantRemoving:Connect(restore)
		if peer then added=character.DescendantAdded:Connect(hide) end
		local gui=not peer and Services.LocalPlayer and Services.LocalPlayer:FindFirstChildOfClass("PlayerGui")
		if gui then
			for _,child in gui:GetDescendants() do attached(child) end
			guiAdded=gui.DescendantAdded:Connect(attached)
			guiRemoved=gui.DescendantRemoving:Connect(restore)
		end
		RunService:BindToRenderStep(renderName, Enum.RenderPriority.Last.Value, keepHidden)
		bound = true
		visual.Parent = workspace
	end)
	if not ok then close() error(err) end
	return { Move=update, Hide=hide, Close=close }
end
return begin

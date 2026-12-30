local Manager = require("@s/core/manager")
local Config = require("@s/core/config")
local cfg = Config.State
local State = require("@s/state")
local Field = require("@s/movement/field")
local available = require("@s/features/quest_fields").IsAvailable
local Movement = require("@s/movement")
local Walk = require("@s/movement/token_walk")
local records = require("@s/listeners/state").Items.TokensIdMap
local Services = require("@s/services")
local Remotes = require("@s/remotes")
local night = require("@s/features/toys").NightOpen
local retry = setmetatable({}, {__mode="k"})
local nextScan,lingerUntil = 0,0
local flat = Vector3.new(1,0,1)

local function position(obj)
	if not obj or not obj.Parent then return nil end
	if obj:IsA("BasePart") then return obj.Position end
	if obj:IsA("Attachment") then return obj.WorldPosition end
	if obj:IsA("Model") then
		local body = obj:FindFirstChild("Body") or obj.PrimaryPart
		if body and body:IsA("BasePart") then return body.Position end
		if obj:FindFirstChildWhichIsA("BasePart",true) then return obj:GetPivot().Position end
	end
end

local function allowed(field)
	return field and not (cfg.fireflies_fields_bl or {})[field] and available(field)
end

-- Scan known containers only. Never chase high flying swarms between fields.
local function choose(origin,now)
	local best,score = nil,math.huge
	local function consider(obj)
		if (retry[obj] or 0)>now then return end
		local p = position(obj)
		if not p then return end
		local field = Field.Find(p)
		if not allowed(field) then return end
		local zone = workspace.FlowerZones:FindFirstChild(field)
		if not zone or math.abs(p.Y-zone.Position.Y)>10 then return end
		local target = Vector3.new(p.X,zone.Position.Y,p.Z)
		local cost = (target-origin).Magnitude
		if cost<score then
			best,score = {obj=obj,field=field,pos=target},cost
		end
	end
	local function scan(folder,group)
		for _,obj in folder:GetChildren() do
			local name = obj.Name:lower()
			if not group and name=="fireflies" then
				scan(obj,true)
			elseif name:match("^firefly") or group and (obj:IsA("Model") or obj:IsA("BasePart")) then
				consider(obj)
			end
		end
	end
	for _,name in {"NPCBees","Fireflies","Particles","Happenings"} do
		local folder = workspace:FindFirstChild(name)
		if folder then scan(folder,name=="Fireflies") end
	end
	return best
end

local function pickup(origin,since,now,root,hum)
	local best,cost = nil,math.huge
	for id,t in records do
		if not t.Born or t.Born<since or t.Collected or not t.Bucket1[id] then continue end
		local delta = t.Position-origin
		if math.abs(delta.Y)>9 or (delta*flat).Magnitude>24 then continue end
		local distance = (t.Position-root.Position).Magnitude
		if not Walk.Reachable(t,distance,hum.WalkSpeed,now) then continue end
		local moon = t.PriorityName=="Moon Charm" or t.Icon=="rbxassetid://2306224708"
		local weight = distance - (if moon then 60 elseif t.Rare then 35 else 0)
		if weight<cost then best,cost = id,weight end
	end
	return best
end

Manager.Add("fireflies",function(ctx)
	local now = os.clock()
	if not cfg.fireflies or not cfg.autofarm then return true end
	if not night() or Remotes.InRoboRound() then lingerUntil=0 return true end
	if now<nextScan then return now>=lingerUntil end
	nextScan = now+(if now<lingerUntil then 0.2 else 0.6)
	local stats = Services.LocalPlayer.CoreStats
	if cfg.convert_honey and stats.Capacity.Value>0 and stats.Pollen.Value>=stats.Capacity.Value then return true end
	local root,hum = State.Root,State.Humanoid
	local fly = choose(root.Position,now)
	if not fly then return now>=lingerUntil end
	lingerUntil=0
	local function running()
		return State.Active and cfg.autofarm and cfg.fireflies and State.Root==root and State.Humanoid==hum
			and hum.Health>0 and not ctx.Cancelled and not ctx.Cancelled2 and not Remotes.InRoboRound()
	end
	if not running() then return false end
	if State.Console then State.Console.Status(true,"Fireflies",fly.field) end
	Field.Set(fly.field)
	if Field.Find(root.Position)~=fly.field or (root.Position-fly.pos).Magnitude>36 then
		local arrived = Movement.Move(fly.pos,fly.field)
		if not running() then return false end
		if not arrived and (root.Position-fly.pos).Magnitude>36 then
			retry[fly.obj]=os.clock()+6
			return true
		end
	end
	local start = os.clock()
	local close = false
	while running() and night() and os.clock()-start<3 do
		local p = position(fly.obj)
		if not p or (p-fly.pos).Magnitude>14 or not allowed(fly.field) then break end
		local delta = (p-root.Position)*flat
		local d = delta.Magnitude
		if d<=2.4 and math.abs(p.Y-root.Position.Y)<8 then close=true break end
		if hum.WalkSpeed<=0 or d>45 then break end
		hum:Move(delta/math.max(d,hum.WalkSpeed*0.08),false)
		Services.RunService.Heartbeat:Wait()
	end
	if State.Humanoid==hum then hum:Move(Vector3.zero,false) end
	retry[fly.obj] = os.clock()+(if close then 4 else 1.5)
	if not running() then return false end
	if not close and (root.Position-fly.pos).Magnitude>15 then return false end
	-- A landing can vanish on the same frame as contact. Wait for delayed drops.
	local contact = os.clock()
	lingerUntil=contact+3
	local quiet = contact+1.35
	ctx.Loot,ctx.Loot2,ctx.IgnoreField = true,true,true
	ctx.Origin,ctx.DropOrigin,ctx.Range = fly.pos,fly.pos,24
	while running() and os.clock()-contact<5 do
		local id = pickup(fly.pos,contact-1,os.clock(),root,hum)
		if id then
			local token = records[id]
			Walk.Collect(ctx,token.Position,token.Bucket1,id)
			quiet=os.clock()+0.85
		elseif os.clock()>=quiet then break end
		task.wait(0.08)
	end
	nextScan=0
	return false
end,false,{"Passive"})

local function refresh()
	nextScan,lingerUntil=0,0
	Manager.EnabledTasks.fireflies=cfg.fireflies
	if State.Task1 and State.Task1.Name=="fireflies" then
		State.Context.Cancelled=true
		State.Context.Cancelled2=true
	end
end
Config.Subscribe("fireflies",refresh)
Config.Subscribe("fireflies_fields_bl",refresh)
refresh()
return nil

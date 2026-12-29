local fs=require("@lune/fs")
local function signal()
	local s={}
	function s:Connect(fn)
		self.fn=fn
		return {Disconnect=function() self.fn=nil end}
	end
	function s:Fire(...)
		if self.fn then self.fn(...) end
	end
	return s
end
local monsters={ChildAdded=signal(),ChildRemoved=signal(),GetChildren=function() return {} end}
local player={}
local state={Context={},Character={},Active=true}
local items={ViciousTargets={},Mob={},WindyMob={},Snowbear={},Commando={},StickBug={},Aphid={},BossRevision=0}
local listeners=require("../../src/core/listeners")
local mods={
	["@s/types"]={},["@s/state"]=state,["@s/core/config"]={State={}},
	["@s/listeners/state"]={Items=items},["@s/core/manager"]={EnabledTasks={}},
	["@s/services"]={LocalPlayer=player},["@s/core/listeners"]=listeners,["@s/movement/field"]={Find=function()return "Rose Field" end},
}
local f=assert(loadstring(fs.readFile("src/listeners/events/monsters.luau")))
setfenv(f,setmetatable({workspace={Monsters=monsters},require=function(k) return assert(mods[k],k) end},{__index=getfenv()}))
f()
for key,name in {TunnelBear="Tunnel Bear (Lvl 9)",KingBeetle="King Beetle (Lvl 7)",CocoCrab="Coconut Crab (Lvl 12)",StumpSnail="Stump Snail (Lvl 6)"} do
	local changed=signal()
	local target={Name="Target",IsA=function(_,kind) return kind=="ObjectValue" end,GetPropertyChangedSignal=function() return changed end}
	local model={Name=name,Parent=monsters,IsA=function(_,kind) return kind=="Model" end,
		WaitForChild=function() return target end,FindFirstChild=function() return target end,ChildAdded=signal(),ChildRemoved=signal()}
	monsters.ChildAdded:Fire(model)
	assert(not items[key])
	target.Value=player
	changed:Fire()
	assert(items[key]==model,"Missed delayed Target for "..name)
	target.Value=state.Character
	changed:Fire()
	model.ChildRemoved:Fire(target)
	assert(not items[key] and not items.NewBoss and not changed.fn,"Detached Target retained")
	model.ChildAdded:Fire(target)
	assert(items[key]==model)
	target.Value={}
	changed:Fire()
	assert(not items[key],"Retained a different player's boss")
	monsters.ChildRemoved:Fire(model)
	assert(not changed.fn and not model.ChildAdded.fn and not model.ChildRemoved.fn)
end
assert(items.BossRevision==8)
local function vicious(name)
    local root={Position={},IsA=function()return true end}
    local model={Name=name,Parent=monsters,IsA=function()return true end,WaitForChild=function()return root end}
    monsters.ChildAdded:Fire(model)
    return model
end
local gifted=vicious("Gifted Vicious Bee (Lvl 8)")
local normal=vicious("Vicious Bee (Lvl 5)")
assert(items.ViciousTargets[gifted].Gifted and not items.ViciousTargets[normal].Gifted)
monsters.ChildRemoved:Fire(normal)
assert(items.Vicious.Instance==gifted)
monsters.ChildRemoved:Fire(gifted)
assert(not items.Vicious and not next(items.ViciousTargets))
listeners.DisconnectAll()
print("Delayed boss ownership, duplicate targets and cleanup passed")

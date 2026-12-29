local fs=require("@lune/fs")
local V=require("@lune/roblox").Vector3
local now,moves,opened,looted,available=100,0,0,0,false
local stats={ToyTimes={}}
local name="Honey Wreath"
local cfg={autofarm=true,honey_wreath=true}
local toy={Position=V.zero,Instance={FindFirstChild=function(_,key)
	if key=="Cooldown" then return {Value=1800,IsA=function() return true end} end
end}}
local mods={
	["@s/types"]={},["@s/state"]={Context={},Root={Position=V.zero},Active=true,Console={Status=function() end}},
	["@s/core/config"]={State=cfg},["@s/listeners/state"]={Items={Sprout={}}},
	["@s/remotes"]={Cache=function() return stats end,MeetsRequirements=function() return available end,
		Button=function(_,query)
			if query then return "Activate",if opened>0 then "Red" else "Green" end
			opened+=1 stats.ToyTimes[name]=now
		end},
	["@s/movement"]={Move=function() moves+=1 return true end},["@s/movement/field"]={},
	["@s/tasks"]={Farm=function(options) assert(options.Loot and options.Loot2) looted+=1 end},
	["@s/services"]={RunService={Heartbeat={Wait=function() now+=1 end}},WaitWhile=function(f) return not f() end},
}
local fn=assert(loadstring(fs.readFile("src/features/toys.luau")))
setfenv(fn,setmetatable({require=function(k) return assert(mods[k],k) end,
	os={clock=function() return now end},tick=function() return now end,
	workspace={GetServerTimeNow=function() return now end},debug={getupvalue=function() return {} end}},{__index=getfenv()}))
local toys=fn()
assert(toys.DoToy(name,toy) and moves==0)
available=true
assert(toys.DoToy(name,toy) and moves==1 and opened==1 and looted==5)
assert(toys.DoToy(name,toy) and moves==1 and opened==1)
print("Honey Wreath locked, ready, reward collection and cooldown passed")

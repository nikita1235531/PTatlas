local fs=require("@lune/fs")
local V=require("@lune/roblox").Vector3
local now,moves,opened,looted,available=100,0,0,0,false
local stats={ToyTimes={}}
local name="Honey Wreath"
local cfg={toys_enabled=true,autofarm=true,honey_wreath=true}
local toy={Position=V.zero,Instance={FindFirstChild=function(_,key)
	if key=="Cooldown" then return {Value=1800,IsA=function() return true end} end
end}}
local platform={Position=V.zero,IsA=function() return true end}
local prev=toy.Instance.FindFirstChild
toy.Instance.FindFirstChild=function(self,k) if k=="Platform" then return platform end return prev(self,k) end
local mods={
	["@s/features/planter_loot"]={Drops=function(ctx,kind,pos,sent)
		assert(kind=="wreath" and pos==V.zero and sent==now)
		looted+=1
		return true
	end},
	["@s/types"]={},["@s/state"]={FieldName="Rose",Context={},Root={Position=V.zero},Active=true,Console={Status=function() end}},
	["@s/core/config"]={State=cfg},["@s/listeners/state"]={Items={Sprout={}}},
	["@s/remotes"]={Cache=function() return stats end,MeetsRequirements=function() return available end,
		Button=function(_,query)
			if query then return "Activate",if opened>0 then "Red" else "Green" end
			opened+=1 stats.ToyTimes[name]=now
		end},
	["@s/movement"]={Move=function() moves+=1 return true end},["@s/movement/field"]={Find=function() return "Rose" end},
	["@s/tasks"]={Farm=function(options) assert(options.Loot and options.Loot2) looted+=1 end},
	["@s/services"]={RunService={Heartbeat={Wait=function() now+=1 end}},WaitWhile=function(f) return not f() end},
}
local fn=assert(loadstring(fs.readFile("src/features/toys.luau")))
setfenv(fn,setmetatable({require=function(k) return assert(mods[k],k) end,
	os={clock=function() return now end},tick=function() return now end,
	workspace={Toys={FindFirstChild=function() return toy.Instance end},GetServerTimeNow=function() return now end},debug={getupvalue=function() return {} end}},{__index=getfenv()}))
local toys=fn()
assert(toys.DoToy(name,toy) and moves==0)
available=true
assert(toys.FieldWreath(99) and moves==0)
assert(toys.FieldWreath(100) and moves==1 and opened==1 and looted==1)
now+=10
assert(not toys.FieldWreath(100))
assert(toys.DoToy(name,toy) and moves==1 and opened==1)
print("Honey Wreath locked, ready, reward collection and cooldown passed")

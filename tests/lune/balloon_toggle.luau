-- Exercise the real config dispatch, including silent profile writes.
local fs=require("@lune/fs")
local serde=require("@lune/serde")
local r=require("@lune/roblox")
local enabled,files,shown={}, {}, {}
local stopped,refreshed=0,0
local state={Context={},Task1={Name="setfield"},ActiveConfig="farm",
	Humanoid={Move=function(_,v) assert(v==r.Vector3.zero) stopped+=1 end}}
local deps={
	["@s/movement/field"]={FieldNames={}},
	["@s/core/manager"]={EnabledTasks=enabled},["@s/state"]=state,
	["@s/core/storage"]={Folder="test"},["@s/services"]={HttpService={
		JSONEncode=function(_,data) return serde.encode("json",data) end,
		JSONDecode=function(_,data) return serde.decode("json",data) end,
	}},
	["@s/utils/constants/priority_tokens"]={Migrate=function() end},
	["@s/listeners/events/balloons"]=function() refreshed+=1 end,
}
local function noop() end
local function load(name)
	local fn=assert(loadstring(fs.readFile("src/"..name..".luau")))
	setfenv(fn,setmetatable({Vector3=r.Vector3,require=function(id) return deps[id] or noop end,
		task={delay=function(_,cb) return cb end,cancel=noop,spawn=function(cb,...) cb(...) end},
		isfolder=function() return true end,isfile=function(path) return files[path]~=nil end,
		writefile=function(path,v) files[path]=v end,readfile=function(path) return files[path] end,
	},{__index=getfenv()}))
	return fn()
end
local config=load("core/config")
deps["@s/core/config"]=config
load("ui_config_actions/2.farming")
local profiles=load("utils/config")
local items={{Kind="dropdown",ID="priority_tokens",Default={}}}
for _,id in {"balloons","stay_under_balloons","marks","face_balloons","smart_balloon"} do
	table.insert(items,{Kind="switch",ID=id,Default=false})
	config.GetEvents(id).Update=function(v) shown[id]=v end
end
config.GenerateDefaults({{Children={{Children=items}}}})
local cfg= config.State
local ctx=state.Context
cfg.ai_balloon=8
for _,id in {"balloons","stay_under_balloons"} do
	local other=if id=="balloons" then "stay_under_balloons" else "balloons"
	config.Set(id,true)
	assert(shown[other] and cfg[other] and enabled.overlap)
	table.clear(ctx)
	ctx.BalloonFarm,ctx.CenterFarm,ctx.OneSprinkler=true,true,true
	ctx.Origin,ctx.Range,ctx.BalloonGroup=r.Vector3.one,10,{r.Vector3.one}
	local n=stopped
	config.Set(other,false)
	assert(not cfg[id] and not cfg[other] and not shown[id] and not shown[other] and not enabled.overlap)
	assert(ctx.Cancelled and ctx.Cancelled2)
	assert(not ctx.BalloonFarm and not ctx.BalloonGroup and not ctx.CenterFarm and not ctx.OneSprinkler and not ctx.Origin and not ctx.Range)
	assert(stopped==n+1)
	assert(config.SaveConfig(true) and files["test/farm.json"]=="{}")
	config.Set(id,true,true)
	assert(cfg[other])
	assert(profiles.ImportJSON(files["test/farm.json"],"farm"))
	assert(not cfg[id] and not cfg[other])
end
for _,json in {'{"balloons":true}','{"stay_under_balloons":true}'} do
	assert(profiles.ImportJSON(json,"farm"))
	assert(cfg.balloons and cfg.stay_under_balloons)
end
for _,json in {'{"balloons":true,"stay_under_balloons":false}','{"balloons":false,"stay_under_balloons":true}'} do
	config.Set("balloons",true)
	assert(profiles.ImportJSON(json,"farm"))
	assert(not cfg.balloons and not cfg.stay_under_balloons)
end
config.Set("marks",true)
config.Set("smart_balloon",true)
config.Set("face_balloons",true)
state.Task1.Name="bosses"
table.clear(ctx)
ctx.Origin,ctx.Range=r.Vector3.zero,20
config.Set("balloons",true)
config.Set("stay_under_balloons",false)
assert(enabled.overlap and not ctx.Cancelled and ctx.Origin==r.Vector3.zero and ctx.Range==20)
assert(cfg.smart_balloon and cfg.face_balloons and cfg.ai_balloon==8 and refreshed>0)
-- Keep the balloon in the registry for facing, but stop filtering out
-- far-away pickups immediately, even before the next overlap refresh.
local job
deps["@s/core/manager"].Add=function(_,fn) job=fn end
deps["@s/movement/field"].Find=function(p) return if p.X>20 then "Pine" else "Rose" end
deps["@s/tasks/farm/get_field"]=function() return "Rose" end
local items={Balloon={{Body={Position=r.Vector3.zero}}},Mark={}}
deps["@s/listeners/state"]={Items=items}
local inside=load("tasks/farm/avoid/32.overlap")
state.FieldName="Rose"
local far=r.Vector3.new(40,0,0)
config.Set("balloons",true)
assert(job() and not inside(far))
items.Balloon[1].Body.Position=far
items.BalloonRevision=1
assert(inside(far) and job() and inside(far) and items.Balloon[1])
items.Balloon[1].Body.Position=r.Vector3.zero
items.BalloonRevision=2
assert(job() and not inside(far))
config.Set("stay_under_balloons",false)
assert(inside(far) and items.Balloon[1])
items.Mark[1]={Position=far,Radius=5}
assert(job() and inside(far) and not inside(r.Vector3.zero))
config.Set("marks",false)
assert(inside(r.Vector3.zero))
print("Both balloon switches release movement, sync silently and stay off after profile reload")

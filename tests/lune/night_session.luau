local fs=require("@lune/fs")
local serde=require("@lune/serde")
local V=require("@lune/roblox").Vector3
local now,file,fps=1000,nil,60
local http={JSONEncode=function(_,data) return serde.encode("json",data) end,JSONDecode=function(_,s) return serde.decode("json",s) end}
local function setup()
	local state={Active=true,ActiveConfig="day",Root={Position=V.zero,Parent=true},Context={},Task1={Name="setfield"},
		Humanoid={Health=100,Move=function() end,MoveDirection=V.zero}}
	local player={UserId=123,CoreStats={Honey={Value=150},Pollen={Value=0},Capacity={Value=300}}}
	local co,close,report
	local modules={
		["@s/types"]={},["@s/state"]=state,["@s/services"]={LocalPlayer=player,HttpService=http},
		["@s/core/storage"]={Folder="test"},["@s/remotes"]={IsBeesmas=true},
		["@s/library/preferences"]={Text=tostring},["@s/library/utils"]={SettingsIcon="i",OriginalColor={ToHex=function() return "ffffff" end}},
		["@s/movement/field"]={FieldNames={["Rose Field"]=true},List=function() return {} end,Set=function() end},
		["@s/core/tasks"]={Add=function(_,fn) co=coroutine.create(fn) assert(coroutine.resume(co)) end,Get=function() return true end},
		["@s/core/diagnostics"]={Record=function(_,err) if not state.testError then error(err) end end},
		["@s/ui_modals/list"]=function(_,_,rows) report=rows() end,
	}
	local function load(name)
		local fn=assert(loadstring(fs.readFile("src/"..name..".luau")))
		setfenv(fn,setmetatable({os={time=function() return now end},require=function(key) return assert(modules[key],key) end,
			task={wait=coroutine.yield,delay=function() end},Vector3=V,gcinfo=function() return 4096 end,
			getfpscap=function() return fps end,setfpscap=function(v) fps=v end,
			isfolder=function() return true end,isfile=function() return file~=nil end,
			readfile=function() return file end,writefile=function(path,data) if path:find("_night_") then file=data end end,
		},{__index=getfenv()}))
		modules["@s/"..name]=fn()
		return modules["@s/"..name]
	end
	load("ui_schema/builder")
	local config=load("core/config")
	config.GenerateDefaults({load("ui_schema/9.settings")})
	local cfg=config.State
	for k,v in {autofarm=false,field="Day",planters_enabled=false,planters_method="Manual",convert_honey=false} do
		cfg[k]=v config.Defaults[k]=v
	end
	cfg.night_field="Rose Field"
	cfg.night_planters=true
	load("features/night_policy")
	load("features/night")({Screen={Destroying={Once=function(_,fn) close=fn end}}})
	local function tick()
		now+=1
		player.CoreStats.Honey.Value+=5
		local ok,err=coroutine.resume(co)
		assert(ok,err)
	end
	return state,config,tick,close,function() config.RunAction("night_report") return report end,player
end
local s,c,tick,close=setup()
local day=c.Export()
c.RunAction("night_start")
assert(s.Night and s.Night.deadline==29800 and c.State.autofarm and fps==30)
assert(c.State.planters_method=="Nectar" and c.State.field=="Rose Field")
local exported=serde.decode("json",c.Export())
assert(not exported.autofarm and not exported.planters_enabled and not exported.field)
for i=1,16 do tick() end
assert(s.Night.honey==75)
close()
assert(fps==60)
now+=50
local s2,c2,tick2,close2,report=setup()
assert(s2.Night and s2.Night.resumes==1 and s2.Night.idle==50 and s2.Night.honey==75)
assert(s2.Night.deadline==29800 and c2.State.autofarm)
now=29799
tick2()
assert(not s2.Night and not c2.State.autofarm and c2.State.planters_method=="Manual" and fps==60)
assert(#report()>8)
close2()
local s3,c3=setup()
assert(not s3.Night)
c3.RunAction("night_start")
assert(s3.Night)
c3.Set("autofarm",false)
assert(not s3.Night and not serde.decode("json",file).running)
print("Night session resume, deadline, report, manual stop and profile restoration passed")

local s4,c4,step4,_,_,player=setup()
c4.RunAction("night_start")
s4.testError=true
local saved=player.CoreStats.Pollen
player.CoreStats.Pollen=nil
step4()
assert(s4.Night and s4.Night.taskErrors==1)
player.CoreStats.Pollen=saved
step4()
player.CoreStats.Pollen=nil
step4()
step4()
assert(s4.Night and s4.Night.taskErrors==3)
step4()
assert(not s4.Night and not c4.State.autofarm)
print("Overnight intermittent error recovery and bounded shutdown passed")

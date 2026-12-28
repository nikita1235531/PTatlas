local fs=require("@lune/fs")
local V=require("@lune/roblox").Vector3
local s=require("../../src/features/ai/study")
local plot=require("../../src/features/ai/field_plot")
for i=0,1600 do s.Record(i/4,if i<800 then "A" else "B",V.new(i,0,0)) end
assert(s.Play(400))
local row,path,offset,total=s.Replay(0)
assert(total==300 and offset==0 and row.pos.X==400)
s.Seek(100)
row,path=s.Replay(0)
assert(row.field=="B" and #path==0)
s.Pause()
assert(s.Replay(4).pos.X==800)
s.Seek(-30)
assert(s.Replay(0).pos.X==680)
s.Pause()
assert(s.Replay(240).pos.X==1600)
s.ClearFrames()
assert(not s.Play(400) and not s.Replay(0))

for t=0,20,10 do
	s.Windy("A",t)
	s.Windy("A",t+1)
	s.Windy("transit",t+2)
	s.Windy("B",t+3)
	s.Windy("B",t+4)
end
s.Windy("A",30)
s.Windy("A",31)
local from,to,n,count=s.Forecast()
assert(from=="A" and to=="B" and n==3 and count==3)
s.Windy(nil,64)
for t=65,105,40 do
	s.Windy("A",t)
	s.Windy("A",t+1)
	s.Windy(nil,t+33)
end
from,to,n,count=s.Forecast()
assert(not from and to=="A" and count==3)
assert(s.UseAI("A",false))
assert(s.Compare("A",false,90,90)=="Atlas")
assert(not s.UseAI("A",false) and s.UseAI("A",true) and s.UseAI("B",false))
local mode,u,a,won=s.Compare("A",false,90,180)
assert(mode=="Atlas" and won and u==60 and a==120)
assert(s.Compare("A",false,300,600)=="Universe")
assert(s.Compare("A",false,90,900)=="Universe")
s.Reset()
assert(s.UseAI("A",false) and not s.Forecast())

local flowers={GetDescendants=function()
	local function cell(x)
		return {Position=V.new(x,0,0),Size=V.new(4,1,4),IsA=function(_,kind) return kind=="BasePart" end,
			FindFirstChildWhichIsA=function() end}
	end
	return {cell(-2),cell(2)}
end}
local function sample(x,gain)
	return plot.Sample("A",flowers,V.zero,V.new(20,1,20),V.new(x,0,0),1,gain,1)
end
local left=sample(-2,10)
local right=sample(2,2)
assert(left.rate==600 and right.rate==120 and sample(-1,0)==left and left.rate==300)
assert(not sample(8,50) and not plot.Lookup("B",V.zero))
plot.Reset()
assert(not plot.Lookup("A",V.zero))

local buffs={}
local modules={
	["@s/utils/constants/bear_morph"]=require("../../src/utils/constants/bear_morph"),
	["@s/remotes"]={GetBuffTile=function(k) return buffs[k] end},
}
local function load(path)
	local fn=assert(loadstring(fs.readFile("src/"..path..".luau")))
	setfenv(fn,setmetatable({require=function(id) return assert(modules[id],id) end},{__index=getfenv()}))
	return fn()
end
local timing=load("features/ai/timing")
for name in modules["@s/utils/constants/bear_morph"] do
	buffs[name]={TimerStart=20,TimerDur=10}
	assert(not timing.BearDue(27,2) and timing.BearDue(28,2))
	buffs[name]=nil
end
assert(timing.BearDue(20,2))
local tokens={{Field="A",End=40},{Field="A",End=40},{Field="B",End=40},{Field="A",End=25}}
local function due(minimum,expires)
	return timing.LinkDue(tokens,{true},"A",26,expires or 40,minimum,{Focus=true})
end
assert(due(1) and not due(2) and due(2,27) and not due(1,26))
tokens[4].End=27
assert(due(2))
tokens[4].PriorityName="Focus"
assert(due(8))
print("Five minute replay, Windy history, paired farm trials, flower samples and token timing passed")

-- Drive the actual sampler for an accelerated session, including a non-farm reward.
local now,honey=0,{Value=0}
local cfg={compare_farms=true,ai_enabled=true,autofarm=true,record_route=true,smart_heat=true,flower_heat=true,perf_preview=true}
local state={Root={Position=V.new(-2,0,0),Parent=true},Active=true,Humanoid={Health=100},Context={},
	FieldName="A",Task1={Name="setfield"},Status="farm"}
local actions,labels,job={},{},nil
modules["@s/features/ai/study"]=s
modules["@s/features/ai/field_plot"]=plot
modules["@s/features/ai/session"]={Stats={}}
modules["@s/state"]=state
modules["@s/listeners/state"]={Items={}}
modules["@s/services"]={LocalPlayer={CoreStats={Honey=honey}}}
modules["@s/movement/field"]={Find=function() return "A" end}
modules["@s/library/preferences"]={Text=function(v) return v end}
modules["@s/utils/format"]={FormatNum=tostring}
modules["@s/core/tasks"]={Add=function(_,fn) job=coroutine.create(fn) end}
modules["@s/core/config"]={State=cfg,Subscribe=function() end,OnChange=function(k,f) actions[k]=f end,
	GetUpdateEvent=function(k) return function(value) labels[k]=value end end}
local driver=assert(loadstring(fs.readFile("src/tasks/tabs/15.study.luau")))
setfenv(driver,setmetatable({os={clock=function() return now end},task={wait=coroutine.yield},
	workspace={FindFirstChild=function() return flowers end,FlowerZones={FindFirstChild=function()
		return {Position=V.zero,Size=V.new(20,1,20)}
	end}},require=function(id) return assert(modules[id],id) end},{__index=getfenv()}))
driver()
for i=1,760 do
	now+=0.25
	s.Active=s.UseAI("A",false)
	state.Task1.Name=if i==90 then "bosses" else "setfield"
	honey.Value+=if i==90 then 1000000 elseif s.Active then 1 else 2
	local ok,err=coroutine.resume(job)
	assert(ok,err)
end
assert(labels.compare_info:find("Selected Atlas") and labels.compare_rates:find("Universe 240") and labels.compare_rates:find("Atlas 480"))
assert(plot.Lookup("A",state.Root.Position).honey<2000)
actions.replay_start()
assert(s.Replay(0).field=="A")
actions.replay_stop()
assert(not s.Replay(0))
print("Live sampler selected Atlas after 190 seconds and excluded boss loot")

local Data=require("../../src/library/features/insight_data")
local Analyze=require("../../src/features/ai/hive_advice")
local AI=require("../../src/features/ai/analytics")
local M=require("../../src/features/ai/monitor")
local cells=Data.Hive({Honeycomb={
	x1={y1={Type="Cool",Lvl=9,Gifted=true},y2={Type="Cool",Lvl=5,Gifted=false}},
	x2={y1={Type="Frosty",Lvl=8,Gifted=false},y2={Type="Cool",Gifted=false,Equips={Hat=true}}},
	x3={y1={Type="Cool",Gifted=false,Mutation="Attack"},y2={Type="Cool"}}
}})
local report=Analyze(cells,AI)
assert(report.mode=="Blue Hive" and report.missing=="Music" and report.candidate.x==1 and report.candidate.y==2)
assert(report.train.level==5 and report.counts.Blue==6)
report.candidate.gifted=true
assert(not Analyze(cells,AI,"Red Hive").candidate)
assert(not Analyze({},AI).mode)
M.record("fast",.0001,true,0)
M.record("fast",.0001,false,0)
M.record("slow",.00015,true,0)
assert(M.snapshot(false)[1].name=="fast" and M.snapshot(true)[1].name=="slow")
assert(M.snapshot(false)[1].errors==1)
M.reset()
assert(#M.snapshot()==0 and M.rows.fast.errors==1)
print("Hive suggestions protect special cells and performance samples include fast tasks")

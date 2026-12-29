local fs=require("@lune/fs")
local modules={
	["@s/types"]={},["@s/state"]={},["@s/services"]={},
	["@s/core/storage"]={Folder="test"},["@s/remotes"]={IsBeesmas=true},
	["@s/movement/field"]={AllFields={"Rose Field"},List=function() return {"Rose Field"} end},
}
local function load(path)
	local fn=assert(loadstring(fs.readFile("src/"..path..".luau")))
	setfenv(fn,setmetatable({require=function(id) return assert(modules[id],id) end},{__index=getfenv()}))
	local result=fn()
	modules["@s/"..path]=result
	return result
end
load("features/battle")
load("features/progression")
load("utils/constants/beequips")
load("ui_schema/builder")
local config=load("core/config")
local schema={}
for _,name in {"3.combat","4.quests","5.planters","6.toys","7.rbc","12.ai","13.diagnostics","14.economy","15.beesmas","16.admin"} do
	table.insert(schema,load("ui_schema/"..name))
end
config.GenerateDefaults(schema)
local cfg=config.State
assert(not cfg.work_runes and not cfg.work_stick and not cfg.work_snow and not cfg.stacker_tickets and cfg.progress_budget==0 and cfg.work_limit==1)
for _,id in {"ant_session_limit","robo_limit","boost_limit","shrine_cap","condense_cap"} do assert(cfg[id]==0,id) end
assert(cfg.protect_eggs and cfg.amulet_replace==false and cfg.perf_preview)
assert(cfg.rbc_choices=="" and cfg.robo_bees and cfg.quest_preferred)
assert(cfg.planters_rewards_enabled==false and type(cfg.planters_rewards_swirled_fields)=="table")
for _,name in {"crab","windy","snail","commando","tunnel_bear","vicious","king_beetle","mondo","snowbear","stick_bug"} do
	assert(cfg["tactic_"..name]=="Default" and cfg["radius_"..name]>0,name)
end
local live=schema[6].Children[1]
local found=false
for _,folder in live.Children do
	if folder.Title=="Live route" then
		assert(folder.Children[1].ID=="perf_preview" and folder.Children[3].ID=="ai_map")
		found=true
	end
end
assert(found)
print("Integrated UI schemas, ten tactics, Planner map switch and disabled spending defaults passed")
assert(cfg.gift_markers==false and cfg.gift_unopened==false)
assert(cfg.presents==false and cfg.roboparty==false and cfg.quest_xmas==false)

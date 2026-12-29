local Config = require("@s/core/config")
local cfg = Config.State
local List = require("@s/ui_modals/list")
local Text = require("@s/library/preferences").Text
local Quests = require("@s/features/quests")
local Opportunities = require("@s/features/opportunities")
local Codes = require("@s/features/codes")
local Rewards = require("@s/features/planter_rewards")
local Store = require("@s/features/planter_rewards_store")
local Test = require("@s/features/test_run")

local function questRows()
	Quests.Refresh()
	local q = Quests.State
	local rows, seen = {}, {}
	local function add(entry,field)
		if seen[entry] then return end
		seen[entry]=true
		local name = entry.Title or entry.NPC or ""
		local target = field or entry.Field or entry.Color or entry.Type
		table.insert(rows,{Text=string.format("%d. %s · %s\n%s",#rows+1,name,target,entry.Description or "")})
	end
	for _,entry in q.Priority do add(entry) end
	local resolve = q.ResolveField or function(entry) return entry.Field end
	local best = Opportunities.Quests(q.List,resolve,if cfg.quest_bear_priority then cfg.quest_preferred else nil,cfg.quest_combine)
	if best then
		for _,entry in best.rows do add(entry,best.field) end
	end
	for _,items in {q.List,q.Planters,q.Puffshrooms} do
		for _,entry in items do add(entry,entry.Field) end
	end
	if #rows==0 then table.insert(rows,{Text=Text("No matching quests")}) end
	return rows
end

local function recipes()
	local rows = {}
	local timers,now = Store.Timers(),Store.Now()
	for _,r in Rewards.List do
		local history = Store.History(r.Planter) or {}
		local status = Rewards.Status(r,timers[r.ID],now)
		local left = Rewards.Remaining(r,timers[r.ID],now)
		status = if left > 0 then Text("Ready in").." "..Rewards.Duration(left) else Text(status)
		local line = r.Planter.." · "..r.Name.." · "..status.."\n"..Rewards.Fields(r)
		if #history>0 then line ..= "\n"..Text("History").." · "..table.concat(history," → ") end
		local row = {Text=line}
		if timers[r.ID] then
			row.Button=Text("Reset timer")
			row.Sure=Text("Confirm")
			row.Click=function() Store.Reset(r.ID) end
		end
		table.insert(rows,row)
	end
	return rows
end

local function catalog()
	local rows = {}
	for _,code in Codes.List do
		local name = code.Name
		local done = Codes.IsDone(name)
		local label = if Codes.IsSafe(name) then "Materials" else "Manual only"
		local row = {Text=name.." · "..Text(label).."\n"..code.Reward}
		row.Button=Text(if done then "Clear attempt" else "Redeem")
		row.Sure=Text("Confirm")
		row.Click=function()
			if done then Codes.SetDone(name,false) else Codes.RedeemByHand(name) end
		end
		table.insert(rows,row)
	end
	return rows
end

return function(library)
	require("@s/features/amulet_settings")(Config, List, Text, library)
	local busy = false
	local function open(id,title,rows)
		Config.OnChange(id,function() List(library,Text(title),rows) end)
	end
	open("quest_plan_open","Show quest plan",questRows)
	open("recipe_history","Reward history",recipes)
	open("codes_open","Code catalog",catalog)
	Config.OnChange("codes_materials",function()
		if busy then return end
		busy=true
		task.spawn(function()
			for _,name in Codes.Safe() do
				if not library.Screen.Parent then break end
				if not Codes.IsDone(name) then
					pcall(Codes.Redeem,name)
					task.wait(1)
				end
			end
			busy=false
		end)
	end)
	open("report_open","Test report",function()
		local rows={}
		for _,line in Test.Report() do table.insert(rows,{Text=line}) end
		return rows
	end)
	Config.OnChange("report_copy",function()
		local ok=type(setclipboard)=="function" and pcall(setclipboard,table.concat(Test.Report(),"\n"))
		local update=Config.GetUpdateEvent("report_status")
		if update then update(Text(if ok then "Copied" else "Clipboard unavailable")) end
	end)
	local unsubscribe = Config.Subscribe("recorder",Test.Toggle)
	if cfg.recorder then Test.Toggle(true) end
	library.Screen.Destroying:Once(function() unsubscribe() Test.Toggle(false) end)
end

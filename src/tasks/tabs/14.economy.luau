local Config=require("@s/core/config")
local Player=require("@s/services").LocalPlayer
local State=require("@s/state")
local Cache=require("@s/remotes").Cache
local Economy=require("@s/features/economy")
local Analytics=require("@s/features/ai/analytics")
local Stats=require("@s/features/ai/session").Stats
local Text=require("@s/library/preferences").Text
local base
local previous={}
local function show(id,value)
	local update=Config.GetUpdateEvent("economy_"..id)
	if update and previous[id]~=value then
		update(if value=="" then "—" else value)
		previous[id]=value
	end
end
local function counts(values)
	local rows={}
	for k,n in values do table.insert(rows,Text(k).."  ×"..n) end
	table.sort(rows)
	return table.concat(rows,"\n")
end
local function update()
	if base and (not State.SelectedTab or State.SelectedTab.Name~="Economy") then return end
	local data=Cache()
	if not data or not data.Eggs then return end
	base=base or table.clone(data.Eggs)
	show("items",Economy.Inventory(base,data.Eggs,Config.State.inventory_changes))
	local stage,field=require("@s/features/progression").Plan(State.Bees or 0)
    show("stage",stage.." · "..field)
    show("gear",require("@s/features/workshop").Gear(data))
	local recipes=game.ReplicatedStorage:FindFirstChild("BlenderRecipes")
	show("craft",Economy.Craft(Config.State,data.Eggs,recipes and require(recipes).Get))
	show("loot",counts(Stats.Loot or {}))
	local hive=Player.Honeycomb.Value
	local cells=hive and hive:FindFirstChild("Cells")
	local bees,types={},{}
	if cells then
		for _,cell in cells:GetChildren() do
			local kind=cell:FindFirstChild("CellType") or cell:FindFirstChild("BeeType")
			if kind and kind:IsA("StringValue") and kind.Value~="Empty" and kind.Value~="" then
				table.insert(bees,kind.Value)
				types[kind.Value]=(types[kind.Value] or 0)+1
			end
		end
	end
	show("hive",Text(Analytics.Hive(bees) or "Waiting for hive").." · "..#bees)
	show("bees",counts(types))
end
require("@s/core/tasks").Add("economy",function()
	while State.Active do
		local started = os.clock()
		local ok,err=pcall(update)
		require("@s/features/ai/monitor").sample("Economy", os.clock()-started, ok)
		if not ok then require("@s/core/diagnostics").Record("Economy",err) end
		task.wait(if Config.State.perf_slow then 5 else 2)
	end
end)
return true

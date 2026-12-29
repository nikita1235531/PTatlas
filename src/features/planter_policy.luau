-- Copyright (C) 2026 Chris12089
-- SPDX-License-Identifier: AGPL-3.0-only
-- Adapted from Atlas BSS 3830876 for PTatlas.
local sources = {
	Gumdrops = {
		{ Planter = "Candy", Fields = { "Blue Flower Field", "Strawberry Field", "Pineapple Patch" } },
		{ Planter = "Plenty" },
		{ Planter = "Candy" },
		{ Fields = { "Stump Field" } },
	},
	Blueberry = {
		{ Fields = { "Blue Flower Field", "Bamboo Field", "Stump Field", "Pine Tree Forest" } },
	},
	Strawberry = {
		{ Fields = { "Mushroom Field", "Strawberry Field", "Rose Field", "Pepper Patch" } },
	},
	Pineapple = {
		{ Fields = { "Pineapple Patch" } },
	},
	SunflowerSeed = {
		{ Planter = "Tacky" },
		{ Fields = { "Sunflower Field" } },
	},
	Honeysuckle = {
		{ Planter = "Blue Clay" },
		{ Fields = { "Sunflower Field", "Blue Flower Field", "Rose Field" } },
	},
	Stinger = {
		{ Planter = "Heat-Treated", Fields = { "Cactus Field" } },
		{ Fields = { "Cactus Field", "Rose Field" } },
	},
	Whirligig = {
		{ Fields = { "Pine Tree Forest" } },
	},
	["Micro-Converter"] = {
		{ Planter = "Plenty" },
		{ Planter = "Blue Clay", Fields = { "Spider Field" } },
	},
	JellyBeans = {
		{ Planter = "Plenty" },
		{ Planter = "Petal" },
		{ Planter = "Candy" },
	},
	BlueExtract = {
		{ Planter = "Hydroponic" },
	},
	RedExtract = {
		{ Planter = "Heat-Treated" },
		{ Planter = "Red Clay" },
	},
	Glue = {
		{ Planter = "Candy", Fields = { "Stump Field" } },
	},
	Oil = {
		{ Planter = "Hydroponic", Fields = { "Sunflower Field" } },
		{ Planter = "Hydroponic" },
		{ Fields = { "Sunflower Field" } },
	},
	Enzymes = {
		{ Planter = "Heat-Treated", Fields = { "Pineapple Patch" } },
		{ Planter = "Heat-Treated" },
		{ Fields = { "Pineapple Patch" } },
	},
	Neonberry = {
		{ Planter = "Plenty" },
		{ Planter = "Pesticide" },
	},
}

local presets = {
	Blue = {
		{ Name = "Comforting", Minimum = 18 },
		{ Name = "Motivating", Minimum = 18 },
		{ Name = "Satisfying", Minimum = 18 },
		{ Name = "Refreshing", Minimum = 15 },
		{ Name = "Invigorating", Minimum = 10 },
	},
	Red = {
		{ Name = "Invigorating", Minimum = 18 },
		{ Name = "Refreshing", Minimum = 18 },
		{ Name = "Motivating", Minimum = 18 },
		{ Name = "Satisfying", Minimum = 15 },
		{ Name = "Comforting", Minimum = 10 },
	},
	White = {
		{ Name = "Satisfying", Minimum = 18 },
		{ Name = "Motivating", Minimum = 18 },
		{ Name = "Refreshing", Minimum = 18 },
		{ Name = "Comforting", Minimum = 15 },
		{ Name = "Invigorating", Minimum = 10 },
	},
}

local fields = {
	Comforting = { "Pine Tree Forest", "Bamboo Field", "Dandelion Field" },
	Motivating = { "Rose Field", "Spider Field", "Stump Field", "Mushroom Field" },
	Satisfying = { "Pumpkin Patch", "Pineapple Patch", "Sunflower Field" },
	Refreshing = { "Coconut Field", "Strawberry Field", "Blue Flower Field" },
	Invigorating = { "Pepper Patch", "Mountain Top Field", "Cactus Field", "Clover Field" },
}

local function key(s)
	local k=tostring(s or ""):lower():gsub("[^a-z]",""):gsub("planter$","")
	return if k=="theplanterofplenty" then "plenty" else k
end

local function metadata(types,name)
	if not types then return end
	local id=key(name)
	for kind,data in types do
		if type(data)=="table" and (key(kind)==id or key(data.DisplayName)==id) then return data end
	end
end

local function growth(data,field,colors)
	local m=data and data.GrowthMultipliers
	return m and ((m.Zones and m.Zones[field]) or (m.Colors and m.Colors[colors and colors[field] or "White"])) or 1
end

local function score(data,field,colors,nectar)
	return growth(data,field,colors)*(data and data.NectarMultipliers and data.NectarMultipliers[nectar] or 1)
end

local function match(q,name,field)
	if not field then return end
	if q.Type=="Planter Tokens" then
		if (not q.Field or q.Field==field) and (not q.Planter or q.Planter=="Planter" or key(q.Planter)==key(name)) then return 1 end
	elseif q.Type=="Planter Nectar" then
		if table.find(fields[q.NectarType] or {},field) then return 1 end
	elseif q.Type=="Planter Items" then
		for i,source in sources[q.Item] or {} do
			if (not source.Planter or key(source.Planter)==key(name)) and (not source.Fields or table.find(source.Fields,field)) then return i end
		end
	end
end

local function wanted(quests,pot,allowed)
	if not quests then return false end
	for name,enabled in allowed or {} do
		if enabled and key(name)==key(pot.name) then
			for _,q in quests do
				if match(q,name,pot.field) then return true end
			end
		end
	end
	return false
end

local function chooseQuest(quests,allowed,list,eggs,accessible,types,colors)
	local used,busy,owned,count={},{},{},0
	for _,pot in list do
		count+=1
		used[key(pot.name)]=true
		if pot.field then busy[pot.field]=true end
	end
	if count>=3 then return end
	for item,n in eggs do
		if type(n)=="number" and n>0 then owned[key(item)]=true end
	end
	local zones={}
	for _,group in fields do
		for _,field in group do
			if accessible[field] and not busy[field] then table.insert(zones,field) end
		end
	end
	table.sort(zones)
	for _,q in quests do
		local progress=q.Type=="Planter Nectar" and q.Progress
		local remaining=if progress and progress[3] and progress[2] then progress[3]-progress[2] else 1
		for _,pot in list do
			if not wanted({q},pot,allowed) then continue end
			local data=metadata(types,pot.name)
			if not progress or not data or not data.MaxGrowth then remaining=0 break end
			remaining-=data.MaxGrowth*(data.NectarMultipliers and data.NectarMultipliers[q.NectarType] or 1)
		end
		if remaining<=0 then continue end
		local best,zone,rank,value=nil,nil,math.huge,-math.huge
		for name,enabled in allowed do
			if not enabled or used[key(name)] or not owned[key(name)] then continue end
			local data=metadata(types,name)
			for _,field in zones do
				local priority=match(q,name,field)
				if not priority then continue end
				local bonus=score(data,field,colors,q.NectarType)
				if priority<rank or priority==rank and (bonus>value or bonus==value and name<best) then
					best,zone,rank,value=name,field,priority,bonus
				end
			end
		end
		if best then return best,zone end
	end
end

local function bind(config,refresh)
	config.OnChange("planters_nectar_preset",function(value,_,loaded)
		if loaded then return end
		for i,row in presets[value] or {} do
			local prefix="planters_nectar_"..row.Name:lower()
			config.Set(prefix,true,true)
			config.Set(prefix.."_p",i,true)
			config.Set(prefix.."_min",row.Minimum,true)
			config.Set(prefix.."_target",math.round(row.Minimum/24*100),true)
		end
		refresh()
	end)
	for name in fields do
		for _,suffix in {"","_p","_min","_target"} do
			config.OnChange("planters_nectar_"..name:lower()..suffix,function(_,_,loaded)
				if loaded then return end
				config.Set("planters_nectar_preset","Custom",true)
				refresh()
			end)
		end
	end
end

local function validate(cfg,skipQuest)
	if not skipQuest and cfg.quest_enabled and cfg.quest_planters and not next(cfg.quest_allowed_planters or {}) then return "Choose allowed quest planters" end
	if not cfg.planters_enabled then return end
	if cfg.planters_method=="Manual" then
		for i=1,3 do
			local prefix="planters_manual_planter"..i.."_"
			if not cfg[prefix.."plant"] and not cfg[prefix.."harvest"] then continue end
			local found=false
			for j=1,4 do
				local field=cfg[prefix.."field"..j]
				if field and field~="None" then found=true break end
			end
			if not found then return "Choose a field for each active planter" end
		end
	elseif cfg.planters_method=="Nectar" and not cfg.pot_all then
		for name in fields do if cfg["planters_nectar_"..name:lower()] then return end end
		return "Choose at least one nectar"
	elseif cfg.planters_method=="Cycles" and cfg.pot_repeat then
		local found=false
		for cycle=1,5 do
			local prefix="planters_cycles_cycle"..cycle.."_"
			local seen={}
			for slot=1,3 do
				local name,field=cfg[prefix.."planter"..slot],cfg[prefix.."field"..slot]
				if not name or name=="None" then continue end
				if not field or field=="None" or seen[field] or seen[name] then return "Check cycle fields and duplicate planters" end
				seen[field],seen[name],found=true,true,true
			end
		end
		if not found then return "Configure a planter cycle" end
	end
end

return {Key=key,Metadata=metadata,Growth=growth,Score=score,Match=match,Wanted=wanted,ChooseQuest=chooseQuest,Bind=bind,Validate=validate}

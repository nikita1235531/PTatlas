local fs = require("@lune/fs")
local r = require("@lune/roblox")
local icons = require("../../src/library/icons").Planters
local updates, objects, bulbs = {}, {}, {}
local config = {
	BindUpdate = function(_,id,fn) updates[id]=fn end,
	GetUpdateEvent = function(id) return updates[id] end,
}
local modules = {
	["@s/features/boss_timer"]=require("../../src/features/boss_timer"),
	["@s/types"]={},
	["@s/library/icons"] = {Planters=icons}, ["@s/core/config"]=config, ["@s/library/utils"]={},
	["@s/library/preferences"]={Text=function(v) return v end, Watch=function(_,fn) fn() end},
	["@s/state"]={SelectedTab={Name="Planters"}}, ["@s/services"]={},
	["@s/movement/field"]={Find=function(pos) return pos end},
	["@s/ui_schema/builder"]=require("../../src/ui_schema/builder"),
}
local function load(path)
	local code = assert(loadstring(fs.readFile("src/"..path..".luau")))
	setfenv(code, setmetatable({
		require=function(key) return assert(modules[key],key) end,
		Instance={new=function(kind)
			local obj = {kind=kind}
			table.insert(objects,obj)
			return obj
		end},
		workspace={FindFirstChild=function() return {GetChildren=function() return bulbs end} end},
		Enum=r.Enum,UDim2=r.UDim2,
	},{__index=getfenv()}))
	return code()
end
local create = load("library/features/planter_row")
local overview = load("library/features/overview")
local function bulb(name, zone, growth)
	local obj = {Position=zone, Text=name.." ("..growth..")", IsA=function() return true end}
	function obj:FindFirstChild() return self end
	return obj
end
for i, name in {"Blue Clay Planter","Plastic Planter","Tacky Planter"} do
	create({}, "planter_growth_"..i)
	bulbs[i]=bulb(name,"Field "..i,if i==2 then "100.0%" else "63.1%")
end
overview.Refresh()
assert(objects[2].Image==icons["Blue Clay Planter"] and objects[4].Text=="Field 1")
assert(objects[7].Image==icons["Plastic Planter"] and objects[10].Text=="100.0%")
table.remove(bulbs,1)
overview.Refresh()
assert(objects[2].Image==icons["Plastic Planter"] and objects[4].Text=="Field 2")
assert(not objects[12].Visible and objects[14].Text=="" and objects[15].Text=="—")
local found = false
for _,folder in load("ui_schema/5.planters").Children do
	for _,item in folder.Children do
		if item.ID=="planters_nectar_allowed_planters" then
			assert(item.Options.Planter and item.Options.Multiple)
			assert(#item.Values==14)
			for _, name in item.Values do assert(icons[name], name) end
			found=true
		end
	end
end
assert(found)
print("14 planter icons, multiple selection schema, growth, replacement and empty slot passed")

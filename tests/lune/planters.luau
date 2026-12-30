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
	["@s/library/icons"] = {Planters=icons}, ["@s/core/config"]=config, ["@s/library/utils"]={AddCorner=function() end, Ice=r.Color3.fromHex("92DAFF")},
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
		Enum=r.Enum,UDim2=r.UDim2,Color3=r.Color3,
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
local rows={}
for i, name in {"Blue Clay Planter","Plastic Planter","Tacky Planter"} do
	local start=#objects
	create({}, "planter_growth_"..i)
	rows[i]={icon=objects[start+2],field=objects[start+4],growth=objects[start+5],track=objects[start+6],fill=objects[start+7]}
	bulbs[i]=bulb(name,"Field "..i,if i==2 then "100.0%" else "63.1%")
end
overview.Refresh()
assert(rows[1].icon.Image==icons["Blue Clay Planter"] and rows[1].field.Text=="Field 1")
assert(rows[2].icon.Image==icons["Plastic Planter"] and rows[2].growth.Text=="100.0%")
assert(rows[1].track.Visible and math.abs(rows[1].fill.Size.X.Scale-0.631)<0.001)
assert(rows[2].fill.Size.X.Scale==1 and rows[2].fill.BackgroundColor3==r.Color3.fromHex("73E5AC"))
table.remove(bulbs,1)
overview.Refresh()
assert(rows[1].icon.Image==icons["Plastic Planter"] and rows[1].field.Text=="Field 2")
assert(not rows[3].icon.Visible and rows[3].field.Text=="" and rows[3].growth.Text=="—")
assert(not rows[3].track.Visible and rows[3].fill.Size.X.Scale==0)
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

local Prefs=require("@s/library/preferences")
local Data=require("@s/library/features/insight_data")
local Remotes=require("@s/remotes")
local Items=require("@s/listeners/state").Items
local Field=require("@s/movement/field")
local State=require("@s/state")

local function present(m)
	if not m or not m.Parent then return false end
	local hp=m:FindFirstChildOfClass("Humanoid")
	return not hp or hp.Health>0
end
local function events()
	local result={}
	local function add(name) table.insert(result,Prefs.Text(name)) end
	if Items.Vicious and present(Items.Vicious.Instance) then add("Vicious Bee") end
	for _,entry in {{"Mondo","Mondo Chick"},{"CocoCrab","Coconut Crab"},{"KingBeetle","King Beetle"},{"TunnelBear","Tunnel Bear"},{"StumpSnail","Stump Snail"}} do
		if present(Items[entry[1]]) then add(entry[2]) end
	end
	for _,name in {"WindyMob","Snowbear","StickBug","Commando"} do
		for model in Items[name] or {} do
			if present(model) then add(model.Name) break end
		end
	end
	for _,sprout in Items.Sprout or {} do
		table.insert(result,(sprout.RarityName or "Sprout").." · "..(sprout.Field or "—"))
	end
	table.sort(result)
	return result
end
return function()
	local en=Prefs.English()
	local names={"Pop Star Aura","Scorching Star Aura","Gummy Star Aura","Festive Blessing","Tidal Surge","Bubble Bloat"}
	for field in Field.FieldNames do table.insert(names,field.." Boost") end
	local name,seconds,n=Data.TimedBoost(names,Remotes.GetBuffTile,workspace:GetServerTimeNow())
	local boost=if name then string.format("%s%s   %d:%02d",name,if type(n)=="number" and n>1 then " ×"..n else "",math.floor(seconds/60),seconds%60)
		else (if en then "No timed boost" else "Нет активного буста")
	local active=events()
	local line=if #active==0 then (if en then "No events nearby" else "Нет видимых событий") else active[1+math.floor(os.clock()/4)%#active]
	if #active>1 then line..="   +"..(#active-1) end
	return State.FieldName or Prefs.Text("Outside field"),boost,line,table.concat(active,"|")
end
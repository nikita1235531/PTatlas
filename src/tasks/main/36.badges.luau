local Manager=require("@s/core/manager")
local Config=require("@s/core/config")
local cfg=Config.State
local Field=require("@s/movement/field")
local State=require("@s/state")
local Gui=require("@s/features/game_panel")
local P=require("@s/features/challenge_policy")
local nextScan,field,expires=0,nil,0
local function scan(now)
	local menu=Gui.Find({"BadgeMenu","BadgesFrame","BadgeFrame","Badges"})
	if not menu then return end
	local best
	field=nil
	for _,label in menu:GetDescendants() do
		if not label:IsA("TextLabel") or not Gui.Visible(label) then continue end
		local candidate=label.Text:match("^%s*(.-)%s+Badge") or label.Text
		if not Field.FieldNames[candidate] or cfg.badges_bl[candidate] then continue end
		local row=label.Parent
		local text=table.concat(Gui.Labels(row)," ")
		local gap,threshold=P.Badge(text)
		if cfg.badges_claim and Gui.Exact(row,{"claim","claim reward"}) then return end
		if not gap or gap<=0 then continue end
		local cost=if cfg.badges_prio=="Highest Level" then -threshold elseif cfg.badges_prio=="Lowest Level" then threshold else gap
		if not best or cost<best then best,field=cost,candidate end
	end
	expires=now+120
end
Manager.Add("badges",function()
	if not (cfg.badges or cfg.badges_claim) then return true end
	local now=os.clock()
	if now>=nextScan then nextScan=now+4 scan(now) end
	if not cfg.badges or now>=expires or not field or cfg.badges_bl[field] then return true end
	if State.FieldName~=field then Field.Set(field,true,true) end
	return "farm"
end)
Manager.EnabledTasks.badges=true
return true

local fs=require("@lune/fs")
local r=require("@lune/roblox")
local function noop() end
local function signal()
	local slots={}
	local s={}
	function s:Connect(cb)
		local link={Disconnect=function(self) slots[self]=nil end}
		slots[link]=cb
		return link
	end
	s.Once=s.Connect
	function s:fire(...)
		for _,cb in slots do cb(...) end
	end
	function s:count()
		local n=0
		for _ in slots do n+=1 end
		return n
	end
	return s
end
local all={}
local function create(class,parent)
	local node={Name=class,ClassName=class,Visible=true,Position=r.UDim2.new(),Size=r.UDim2.new(),
		AbsoluteSize=r.Vector2.new(320,240),CanvasPosition=r.Vector2.zero,signals={}}
	table.insert(all,node)
	for _,k in {"Activated","DragStart","DragContinue","DragEnd","Destroying","MouseEnter","MouseLeave","FocusLost","InputChanged","InputBegan","InputEnded"} do node[k]=signal() end
	function node:GetPropertyChangedSignal(k)
		if not self.signals[k] then self.signals[k]=signal() end
		return self.signals[k]
	end
	function node:Destroy() self.Parent=nil self.Destroying:fire() end
	function node:FindFirstChildOfClass(c)
		for _,child in all do if child.Parent==self and child.ClassName==c then return child end end
	end
	function node:IsFocused() return false end
	function node:IsA(kind) return self.ClassName==kind or (kind=="BasePart" and self.ClassName=="Part") end
	function node:IsDescendantOf(root)
		local ancestor=self.Parent
		while ancestor do
			if ancestor==root then return true end
			ancestor=ancestor.Parent
		end
		return false
	end
	function node:FindFirstChild(name) return self[name] end
	function node:FindFirstChildOfClass(className)
		for _,c in all do if c.Parent==self and c.ClassName==className then return c end end
	end
	function node:GetChildren()
		local out={}
		for _,c in all do if c.Parent==self then table.insert(out,c) end end
		return out
	end
	function node:GetDescendants()
		local out={}
		for _,c in all do if c:IsDescendantOf(self) then table.insert(out,c) end end
		return out
	end
	function node:Clone()
		local copy=create(self.ClassName)
		for key,value in self do
			if key~="Parent" and type(value)~="table" and type(value)~="function" then copy[key]=value end
		end
		local count=#all
		for i=1,count do
			local child=all[i]
			if child.Parent==self then child:Clone().Parent=copy end
		end
		return copy
	end
	setmetatable(node,{__index=function(self,key)
		for _,child in all do if rawget(child,"Parent")==self and child.Name==key then return child end end
	end})
	node.Parent=parent
	return node
end
local function find(name,parent)
	for _,o in all do if o.Name==name and (not parent or o.Parent==parent) then return o end end
	error("Missing "..name)
end
local function click(text,parent)
	for _,o in all do
		if o.Text==text and (not parent or o.Parent==parent) then
			if o.ClassName=="TextLabel" then o.Parent.Activated:fire() else o.Activated:fire() end
			return
		end
	end
	error("Missing button "..text)
end
local cfg={hud_scale=100,farm_hud=false,autofarm=true}
local callbacks,extra={},{}
local heartbeat=signal()
local sample
local function play(node,_,props) for k,v in props do node[k]=v end end
local modules={
	["@s/library/features/island_status"]=function() return "Rose","Boost","Boss" end,
	["@s/library/features/hud_layout"]=require("../../src/library/features/hud_layout"),
	["@s/library/elements/field_atlas"]=require("../../src/library/elements/field_atlas"),
	["@s/library/icons"]=require("../../src/library/icons"),
	["@s/library/elements/embedded_texture"]=function() return function() return true end end,
	["@s/library/preferences"]={Text=tostring,English=function() return true end,Save=noop,
		Extra=extra,Bind=function(o,v) o.Text=v end,Watch=function(_,fn) fn() end},
	["@s/core/config"]={State=cfg,GetEvents=function() return {} end,
		Subscribe=function(id,cb) callbacks[id]=cb return noop end,
		Set=function(id,value) cfg[id]=value if callbacks[id] then callbacks[id](value) end end},
	["@s/library/features/scale"]={Of=function() return 1 end,Factor=function() return 1 end,
		Fit=function() return .7 end,Bind=function(_,_,cb) cb() end},
	["@s/library/utils"]={AddCorner=noop,AddPadding=noop,AddListLayout=function() return {} end,BindMainColor=noop,AddBorder=function() return {} end},
	["@s/library/features/metrics"]={Bind=function(_,cb) sample=cb end},
	["@s/state"]={Task1={Name="Boss"}},
	["@s/library/motion"]={Play=play,Button=noop,Enabled=function() return true end,Focus=noop,
		Create=function(o,_,props) local s=signal() return {Completed=s,Play=function() play(o,nil,props) s:fire(r.Enum.PlaybackState.Completed) end} end},
	["@s/services"]={TextService={GetTextSize=function() return r.Vector2.new(90,14) end},
		RunService={Heartbeat=heartbeat},GuiService=create("GuiService")},
	["@s/library/show_if"]={Bind=noop},["@s/types"]={},
}
local world=create("Workspace")
local scheduler={defer=function(cb,...) assert(coroutine.resume(coroutine.create(cb),...)) end,wait=coroutine.yield}
local mapClock=100
local function load(name)
	local fn=assert(loadstring(fs.readFile("src/library/"..name..".luau"),name))
	setfenv(fn,setmetatable({os=if name=="features/world_map" then {clock=function() return mapClock end} else os,require=function(key) return assert(modules[key],key) end,Instance={new=create},
		typeof=function(v) if type(v)=="table" and v.ClassName then return "Instance" end return typeof(v) end,
		task=scheduler,workspace=world,NumberSequence=r.NumberSequence,NumberSequenceKeypoint=r.NumberSequenceKeypoint,ColorSequence=r.ColorSequence,CFrame=r.CFrame,Vector3=r.Vector3,UDim=r.UDim,UDim2=r.UDim2,Enum=r.Enum,Vector2=r.Vector2,Color3=r.Color3},{__index=getfenv()}))
	local mod=fn()
	modules["@s/library/"..name]=mod
	return mod
end
local drawActivity=load("elements/activity_icons")
local patterns={}
for _,page in {"Farming","AI","Combat","Quests","Planters","Toys","Beesmas","RBC","Economy","Inventory","Loot History","Hive","3D Map","AI Inspector","Performance Inspector"} do
	local icon=create("ImageLabel")
	icon.ImageColor3=r.Color3.fromHex("909BBC")
	assert(drawActivity(icon,page))
	local shapes={}
	for _,line in icon:GetChildren() do
		table.insert(shapes,tostring(line.Position)..tostring(line.Size)..tostring(line.Rotation))
	end
	local pattern=table.concat(shapes,";")
	assert(#shapes>0 and not patterns[pattern],page)
	patterns[pattern]=true
	icon.ImageColor3=r.Color3.fromHex("4FDDFF")
	icon.signals.ImageColor3:fire()
end
assert(not drawActivity(create("ImageLabel"),"Settings"))
local screen=create("ScreenGui")
screen.Enabled=true
screen.AbsoluteSize=r.Vector2.new(1200,700)
load("features/widgets")
local shell={Appearance={Connect=noop,Close=noop,Toggle=noop},Badge=create("Button"),Open=noop}
local menu=load("features/quick_menu")(screen,shell,noop,noop)
local hud=create("Frame",screen)
hud.Size=r.UDim2.fromOffset(338,54)
menu.Widgets.Attach(hud,create("Frame",hud))
sample(table.create(30,0),"30M","8M",0.73)
assert(find("Pollen").Size.X.Scale>0.72)
local island=find("DynamicIsland")
island.MouseEnter:fire()
assert(island.Size.Y.Offset==114)
island.MouseLeave:fire()
assert(island.Size.Y.Offset==44)
local touch={UserInputType=r.Enum.UserInputType.Touch}
island.TextButton.Activated:fire(touch)
assert(island.Size.Y.Offset==114)
island.TextButton.Activated:fire(touch)
assert(island.Size.Y.Offset==44)
shell.Badge.Activated:fire()
assert(menu.IsOpen())
click("Stop")
assert(not cfg.autofarm and not menu.IsOpen())
menu.Toggle()
click("HUD editor")
local editor=find("WidgetEditor")
assert(editor.Visible)
click("Chart",editor)
click("+",editor)
local graph=find("HoneyChart")
assert(graph.Visible and graph.UIScale.Scale>1.09)
local drag=graph.MoveWidget.UIDragDetector
drag.DragStart:fire(r.Vector2.new(100,50))
drag.DragContinue:fire(r.Vector2.new(-2000,1100))
drag.DragEnd:fire()
assert(graph.Position.X.Offset==6 and graph.Position.Y.Offset>580)
click("Farm HUD",editor)
assert(cfg.farm_hud and hud.Visible)
click("Done",editor)
assert(extra.widgetChart.x==0 and extra.widgetChart.y==1 and extra.widgetChart.scale==110)
assert(not editor.Visible and not graph.MoveWidget.Visible)
local liquid=load("features/liquid")
local surface=create("Frame")
local edge=create("UIStroke",surface)
liquid.Bind(surface)
extra.finish=4
liquid.Refresh()
assert(surface.LiquidTint.Enabled and edge.LiquidRim.Enabled)
extra.finish=2
liquid.Refresh()
assert(not surface.LiquidTint.Enabled and not edge.LiquidRim.Enabled)
local sky=load("features/sky")
local panel,main=create("Frame"),create("Frame")
local grad={}
sky(screen,main,panel,grad)
assert(heartbeat:count()==1)
heartbeat:fire(.11)
assert(grad.Rotation~=80)
cfg.perf_light=true
callbacks.perf_light()
assert(heartbeat:count()==0)
cfg.perf_light=false
callbacks.perf_light()
main.Visible=false
main.signals.Visible:fire()
assert(heartbeat:count()==0)
load("elements/field_cover")
local dropdown=load("elements/dropdown")
local fields=modules["@s/library/elements/field_atlas"].Fields
local selected
local picker=dropdown(screen,"Field","field",fields,fields[1],function(_,v) selected=v end,{Field=true})
picker.TextButton.Activated:fire()
local list=picker.Frame.ScrollingFrame
assert(list.CanvasSize.Y.Offset==17*44 and list.Size.Y.Offset==220)
local seen={}
for _,field in fields do
	local row=find(field,list)
	local rect=row.Landscape.ImageRectOffset
	local key=tostring(rect.X).."/"..tostring(rect.Y)
	assert(not seen[key] and row.Size.Y.Offset==44 and modules["@s/library/icons"].Fields[field])
	seen[key]=true
end
local search=picker.Frame.TextBox
search.Text="pine tree"
search.signals.Text:fire()
assert(list.CanvasSize.Y.Offset==44)
search.FocusLost:fire(true)
assert(selected=="Pine Tree Forest")
local picked
local multi=dropdown(screen,"Choices","c",{"One","Two"},{},function(_,v) picked=v end,{Multiple=true})
multi.TextButton.Activated:fire()
multi.Frame.ScrollingFrame.One.Activated:fire()
assert(picked.One and multi.Frame.ScrollingFrame.One.Size.Y.Offset==28)
load("features/notification/prefabs")
local notify=load("features/notification/init")(screen)
local close=notify("Jelly","Pine",{Icon="jelly",Count=2})
notify("Jelly","Pine",{Icon="jelly",Count=3})
assert(heartbeat:count()==1 and find("ItemIcon").Parent.Title.Text=="Jelly   ×5")
close()
assert(heartbeat:count()==0)
for i=1,5 do notify(tostring(i),"Field",{Icon=tostring(i)}) end
assert(heartbeat:count()==3)
print("Quick menu, widgets, saved layout, sky, 17 landscapes, selection and grouped item notifications passed")
-- Exercise the visible and detached cases on the new tabs using the same UI shim.
local session=require("../../src/features/ai/session")
modules["@s/features/ai/session"]=session
modules["@s/features/ai/monitor"]=require("../../src/features/ai/monitor")
modules["@s/library/features/insight_data"]=require("../../src/library/features/insight_data")
modules["@s/utils/constants/priority_tokens"]={Choices={{Name="Royal Jelly",Icon="rbxassetid://1"}}}
modules["@s/utils/format"]={FormatNum=tostring}
modules["@s/core/diagnostics"]={Record=function(_,err) error(err) end}
local sampleData={Eggs={RoyalJelly=17,Ticket=3},Honeycomb={x1={y1={Type="Basic",Lvl=8,Gifted=true}}}}
modules["@s/remotes"]={Cache=function() return sampleData end,GetBuffTile=function(name)
	if name=="Rose Boost" then return {TimerStart=80,TimerDur=50,Combo=2} end
end}
modules["@s/services"].ReplicatedStorage=create("Folder")
modules["@s/movement/field"]={FieldColors={["Rose Field"]="Red"},FieldNames={["Rose Field"]=true,Rose=true}}
modules["@s/listeners/state"]={Items={Sprout={{Field="Rose",RarityName="Epic"}}}}
world.GetServerTimeNow=function() return 100 end
local zones=create("FlowerZones",world)
local zone=create("Part",zones)
zone.Name="Rose Field"
zone.Size=r.Vector3.new(72,3,65)
zone.CFrame=r.CFrame.new(12,9,47)
zone.Position=zone.CFrame.Position
local function mapPart(name,x,y,z)
	local v=create("Part",zones)
	v.Name=name
	v.Size=r.Vector3.new(72,3,65)
	v.CFrame=r.CFrame.new(x,y,z)*r.CFrame.Angles(0,.35,0)
	v.Position=v.CFrame.Position
end
mapPart("Hub",20000,45,-40000)
mapPart("Bee Challenge",-50000,20,10000)
mapPart("Clover Field",380,122,-80)
local self=create("Player")
self.DisplayName="Player"
self.Character=create("Character")
local ref=create("ObjectValue",self)
ref.Name="Honeycomb"
ref.Value=create("Model")
local cells=create("Cells",ref.Value)
local cell=create("Cell_x1_y1",cells)
local kind=create("StringValue",cell)
kind.Name,kind.Value="CellType","Basic"
local face=create("Decal",cell)
face.Name,face.Texture="BeeFace","rbxassetid://412"
self.Character.HumanoidRootPart={Position=zone.Position}
modules["@s/services"].Players={GetPlayers=function() return {self} end}
modules["@s/services"].LocalPlayer=self
local read=load("features/island_status")
local _,boost,event=read()
assert(boost=="Rose Boost ×2   0:30" and event=="Epic · Rose")
local main=create("Frame",screen)
local ui={Screen=screen,Main=main,Content=create("Frame",create("Frame",create("Frame",main)))}
local function newTab()
	local page=create("ScrollingFrame",ui.Content)
	local f=create("Frame",page)
	f.AbsoluteSize=r.Vector2.new(605,0)
	return {Left=page}
end
load("features/panel_kit")
modules["@s/features/ai/analytics"]=require("../../src/features/ai/analytics")
modules["@s/features/ai/hive_advice"]=require("../../src/features/ai/hive_advice")
modules["@s/library/elements/bss_icons"]=function() return false end
load("features/bee_portraits")
load("features/combo_data")
load("features/combo_match")
load("features/combo_panel")
load("features/comb")
local panels=load("features/insights")
local function has(root,str)
	for _,child in all do
		if child:IsDescendantOf(root) and child.Text and child.Text:find(str,1,true) then return true end
	end
	return false
end
local inv=newTab()
panels(ui,inv,"Inventory")
assert(has(inv.Left,"Royal Jelly") and has(inv.Left,"× 17"))
local filter=inv.Left.Frame.InsightPage.Filter
filter.Text="unknown"
filter.signals.Text:fire()
assert(has(inv.Left,"No entries"))
local hive=newTab()
panels(ui,hive,"Hive")
assert(has(hive.Left,"Lv 8") and has(hive.Left,"Gifted"))
local comb=hive.Left.Frame.InsightPage.Honeycomb
local combos=comb.HiveCombos
click("Hive Combos  ·  0 active  +",combos)
local query=combos.ComboSearch
query.Text="explosively"
query.signals.Text:fire()
assert(has(combos,"Explosively Cool") and has(combos,"Bomber"))
click("All",combos)
assert(has(combos,"No matches"))
sampleData.HiveCombos={Active={{Name="Explosively Cool",X=1,Y=2}}}
hive.Left.Frame.signals.AbsoluteSize:fire()
assert(has(combos,"Active  ·") and has(combos,"[2:1]  Bomber"))
click("Hive Combos  ·  1 active  −",combos)
assert(not query.Visible)
sampleData.HiveCombos=nil
local tile=find("Cell1:1",comb)
assert(tile.BeePortrait.Image==face.Texture and tile.GiftedRim.Visible)
assert(tile.GiftedRim.BackgroundColor3==r.Color3.fromHex("FFDC32"))
sampleData.Honeycomb.x1.y1.Gifted=false
hive.Left.Frame.signals.AbsoluteSize:fire()
assert(not tile.GiftedRim.Visible)
sampleData.Honeycomb.x1.y1.Gifted=true
tile.Activated:fire()
assert(tile.GiftedRim.Visible)
assert(has(comb,"Basic [1,1]") and has(comb,"Hive Analyzer"))
click("Collapse",comb)
assert(not comb.Analyzer.Visible)
click("Expand",comb)
click("Goal  ·  Auto  ›",comb.Analyzer)
assert(has(comb,"Goal  ·  Mixed Hive"))
local performance=newTab()
panels(ui,performance,"Performance Inspector")
assert(has(performance.Left,"UI / Hive") and has(performance.Left,"FPS"))
click("Reset",performance.Left.Frame.InsightPage.Summary)
assert(has(performance.Left,"No entries"))
session.Collect({PriorityName="Jelly",Icon="img",Field="Rose"},os.time())
local loot=newTab()
panels(ui,loot,"Loot History")
assert(has(loot.Left,"Jelly") and has(loot.Left,"Rose"))
session.Route("Ticket",{r.Vector3.new(1,2,3)})
local ai=newTab()
cfg.autofarm=true
panels(ui,ai,"AI Inspector")
assert(has(ai.Left,"Ticket") and has(ai.Left,"Single target"))
local map=newTab()
world.DescendantAdded,world.DescendantRemoving=signal(),signal()
modules["@s/features/ai/field_plot"]=require("../../src/features/ai/field_plot")
modules["@s/services"].Players.GetPlayerFromCharacter=function() end
local function scenery(folderName,name,position,size)
	local folder=create("Folder",world)
	folder.Name=folderName
	local piece=create("Part",folder)
	piece.Name=name
	piece.Position=position
	piece.CFrame=r.CFrame.new(position)
	piece.Size=size
	piece.Shape=r.Enum.PartType.Block
	piece.Color=r.Color3.fromHex("8BE77B")
	piece.Transparency,piece.LocalTransparencyModifier=0,0
	piece.Anchored=true
	return piece
end
local center=(zone.Position+zones["Clover Field"].Position)/2
local tree=scenery("Decorations","Tree",center,r.Vector3.new(12,40,12))
local toy=scenery("Toys","Clock",center,r.Vector3.one*19)
local tiny=scenery("Flowers","Flower",center,r.Vector3.one*.1)
local hidden=scenery("Map","Invisible",center,r.Vector3.one*17)
hidden.Transparency=1
local junk=scenery("Map","Offscreen",r.Vector3.one*20000,r.Vector3.one*15)
local ticks=heartbeat:count()
load("features/world_scene")
load("features/field_icons")
load("features/world_map")(ui,map)
local viewport=map.Left.Frame.WorldAtlas.Terrain.ViewportFrame
assert(viewport.CurrentCamera and #viewport.Model:GetChildren()==3)
local atlas=map.Left.Frame.WorldAtlas
local scene=viewport.Model.Scene
local function refreshMap()
	mapClock+=.25
	for _=1,16 do heartbeat:fire(.1) end
	map.Left.Frame.signals.AbsoluteSize:fire()
end
refreshMap()
assert(#scene:GetChildren()==2)
assert(heartbeat:count()==ticks+1 and world.DescendantAdded:count()==1)
click("Layers  ▾",atlas)
click("Buildings & NPCs",atlas)
assert(#scene:GetChildren()==1)
click("Detail · Auto",atlas)
assert(#scene:GetChildren()==2)
click("Buildings & NPCs",atlas)
assert(#scene:GetChildren()==3)
local balloon=scenery("Balloons","Balloon",center,r.Vector3.one*8)
world.DescendantAdded:fire(balloon)
refreshMap()
assert(#scene:GetChildren()==4)
local old=scene:GetChildren()[4]
assert(old.CanQuery and not old.CanTouch and not old.CanCollide)
balloon.Position+=r.Vector3.new(12,0,0)
balloon.CFrame=r.CFrame.new(balloon.Position)
refreshMap()
assert((old.CFrame.Position-balloon.Position/12).Magnitude<.0001)
world.DescendantRemoving:fire(balloon)
balloon.Parent=nil
assert(#scene:GetChildren()==3)
assert(tree.Parent and toy.Parent and hidden.Parent and junk.Parent and tiny.Parent)
viewport.AbsolutePosition=r.Vector2.zero
viewport.Model.Raycast=function(_,origin,dir)
	assert(dir.Magnitude>0 and origin==viewport.CurrentCamera.CFrame.Position)
	local hit=scene:GetChildren()[1]
	return {Instance=hit,Position=hit.CFrame.Position}
end
local tap={UserInputType=r.Enum.UserInputType.Touch,Position=r.Vector3.new(100,50,0)}
viewport.InputBegan:fire(tap)
viewport.InputEnded:fire(tap)
assert(has(map.Left,"3.0×"))
click("Reset",atlas)
click("Orbit",atlas)
local pivot=viewport.CurrentCamera.Focus.Position
viewport.UIDragDetector.DragStart:fire(r.Vector2.zero)
viewport.UIDragDetector.DragContinue:fire(r.Vector2.new(21,10))
viewport.UIDragDetector.DragEnd:fire()
assert(viewport.CurrentCamera.Focus.Position~=pivot and has(map.Left,"Free view"))
click("Reset",atlas)
assert(viewport.CurrentCamera.CFrame.Position.Magnitude<150)
local outlines,fields=0,{}
for _,v in viewport.Parent:GetChildren() do
	if v.Name=="FieldOutline" and v.Visible then outlines+=1 end
	if v.Name=="MapMarker" and v.Visible and v.Text~="◆" then table.insert(fields,v) end
end
assert(outlines==8 and #fields==2)
local a,b=fields[1].Position,fields[2].Position
assert(math.abs(a.X.Offset-b.X.Offset)+math.abs(a.Y.Offset-b.Y.Offset)>120)
fields[1].Activated:fire()
assert(has(map.Left,"2.4×"))
click("Reset",map.Left.Frame.WorldAtlas)
assert(has(map.Left,"All fields"))
click("+",map.Left.Frame.WorldAtlas)
assert(has(map.Left,"1.3×"))
click("Follow",map.Left.Frame.WorldAtlas)
assert(has(map.Left,"You"))
map.Left.Visible=false
map.Left.signals.Visible:fire()
assert(#scene:GetChildren()==0 and heartbeat:count()==ticks and world.DescendantAdded:count()==0)
map.Left.Visible=true
map.Left.signals.Visible:fire()
refreshMap()
assert(has(map.Left,"You") and heartbeat:count()==ticks+1)
click("Reset",atlas)
local tokens={{PriorityName="Ticket",Position=center,Icon="rbxassetid://123",End=mapClock+1}}
modules["@s/listeners/state"].Items.TokensIdMap=tokens
refreshMap()
assert(#scene:GetChildren()==3)
local pin
for _,v in viewport.Parent:GetChildren() do
	if v.Name=="MapMarker" and v.Visible and v.Text=="•" then pin=v end
end
assert(pin and pin.ImageLabel.Image==tokens[1].Icon)
pin.Activated:fire()
assert(has(map.Left,"Ticket") and has(map.Left,"5.0×"))
click("Tokens & loot",atlas)
assert(not pin.Visible)
tokens[1].Collected=true
refreshMap()
assert(not pin.Parent)
map.Left.Destroying:fire()
assert(heartbeat:count()==ticks and world.DescendantRemoving:count()==0)
print("Inventory search, hive, history, inspector, island events, 3D focus and zoom passed")
modules["@s/library/features/os_data"]=require("../../src/library/features/os_data")
modules["@s/features/economy"]=require("../../src/features/economy")
modules["@s/core/storage"]={Folder="atlas"}
modules["@s/library/preferences"].Pins={}
modules["@s/core/diagnostics"].Line=function() return "" end
modules["@s/core/diagnostics"].Count=function() return 0 end
self.UserId=27
self.Name="Tester"
self.CoreStats={Honey={Value=150}}
cfg.theme="Blue"
cfg.ui_scale,cfg.hud_scale,cfg.hud_opacity=100,100,15
cfg.recipe_1,cfg.quantity_1="Glue",1
load("features/os_hive")
load("features/os_history")
local hub=newTab()
load("features/universe_os")(ui,hub,{})
local osRoot=hub.Left.Frame.UniverseOS
sample({},"1M","5M",.5,120,1234)
local hive3d=osRoot.Workspace.Hive3D
assert(#hive3d.ViewportFrame.WorldModel:GetChildren()==3)
hive3d.BeePortrait.Activated:fire()
assert(has(hive3d,"Gifted"))
local camera=hive3d.ViewportFrame.Camera
local original=camera.CFrame
local drag3d=hive3d.ViewportFrame.UIDragDetector
drag3d.DragStart:fire(r.Vector2.zero)
drag3d.DragContinue:fire(r.Vector2.new(60,25))
assert(original~=camera.CFrame)
click("Planner",osRoot)
assert(has(osRoot,"Gumdrops"))
click("Timeline",osRoot)
click("Wrapped",osRoot)
assert(has(osRoot,"1234"))
click("Friends",osRoot)
click("Styles",osRoot)
click("Next theme",osRoot.Workspace)
assert(has(osRoot,"Red"))
click("System",osRoot)
click("Favorites",osRoot)
click("Updates",osRoot)
assert(has(osRoot,"78d72ef"))
print("Universe OS panels and 3D hive passed")

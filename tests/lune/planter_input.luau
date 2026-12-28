local fs=require("@lune/fs")
local chunk=assert(loadstring(fs.readFile("src/features/planter_input.luau")))
local events,delayed={},nil
local vim={SendKeyEvent=function(_,down,key)
	assert(key=="E")
	table.insert(events,down)
end}
local screen={Enabled=true}
local function isA(self,name) return name=="GuiObject" or name==self.kind end
local action={kind="Frame",Visible=true,Parent=screen,IsA=isA}
local label={kind="TextLabel",Text="Collect Blue Clay Planter",Visible=true,Parent=action,IsA=isA}
function action:GetDescendants() return {label} end
function screen:FindFirstChild(name) if name=="ActivateButton" then return action end end
local focused,held=false,false
local services={
	LocalPlayer={PlayerGui={FindFirstChild=function() return screen end}},
	UserInputService={GetFocusedTextBox=function() return focused end,IsKeyDown=function() return held end},
}
setfenv(chunk,setmetatable({
	Enum={KeyCode={E="E"}},game={GetService=function() return vim end},
	task={delay=function(t,fn) assert(t>0 and t<1) delayed=fn end},
},{__index=getfenv()}))
local press=chunk()
focused=true assert(not press(services))
focused=false held=true assert(not press(services))
held=false screen.Enabled=false assert(not press(services))
screen.Enabled=true action.Visible=false assert(not press(services))
action.Visible=true label.Visible=false assert(not press(services))
label.Visible=true
for _,text in {"Talk to Bear","Collect Honey","Plant Plastic Planter","E"} do
	label.Text=text
	assert(not press(services))
end
assert(#events==0)
for i,text in {"Collect Plastic Planter","Harvest <b>Tacky Planter</b>","Собрать плантер"} do
	label.Text=text
	assert(press(services))
	assert(#events==i*2-1 and events[#events]==true)
	delayed()
	assert(#events==i*2 and events[#events]==false)
end
print("Harvest key press/release, focus, visibility and non-harvest prompts passed")

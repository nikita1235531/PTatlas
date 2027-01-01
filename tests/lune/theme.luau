local fs=require("@lune/fs")
local r=require("@lune/roblox")
local C=r.Color3
local current={theme="Standard"}
local events={}
local palette
local tick
local function connect(_,f)
	tick=f
	return {Disconnect=function() tick=nil end}
end
local mods={
	["@s/services"]={RunService={RenderStepped={Connect=connect}}},
	["@s/movement/field"]={},["@s/state"]={},
	["@s/core/config"]={State=current,Subscribe=function(k,f) events[k]=f return function() end end},
	["@s/features/field_policy"]=require("../../src/features/field_policy"),
	["@s/library/motion"]={Enabled=function() return not current.reduce_motion end,SetPalette=function(f) palette=f end},
	["@s/core/diagnostics"]={Record=function(_,err) error(err) end},
}
local function signal()
	local self={}
	function self:Connect(f) self.fire=f end
	self.Once=self.Connect
	return self
end
local screen={DescendantAdded=signal(),Destroying=signal()}
local function button(name)
	local signals={}
	local props={Name=name,Parent=screen,BackgroundColor3=C.fromHex("223562"),TextColor3=C.fromHex("99E8FF"),
		Font=r.Enum.Font.Code,Text="Reset",
		IsA=function(_,kind) return kind=="GuiObject" or kind=="TextButton" end,
		GetPropertyChangedSignal=function(_,k) signals[k]=signal() return signals[k] end,
		FindFirstAncestor=function() end,SetAttribute=function(self,k,v) self[k]=v end}
	return setmetatable({}, {__index=props,__newindex=function(_,k,v)
		props[k]=v
		if signals[k] then signals[k].fire() end
	end})
end
local pin,bee=button("Favorites"),button("DigitalBee")
local nodes={pin,bee}
function screen:GetDescendants() return nodes end
local fn=assert(loadstring(fs.readFile("src/library/features/theme.luau")))
setfenv(fn,setmetatable({require=function(k) return assert(mods[k]) end,
	Color3=C,Enum=r.Enum,task={defer=function(f,v) f(v) end}}, {__index=getfenv()}))
fn()(screen)
local function selectTheme(v,partial)
	current.theme=v
	events.theme()
	assert(bee.BeeTheme==(if v=="Custom" then "Standard" else v))
	if tick and not partial then tick(1) end
end
selectTheme("Iris")
assert(pin.TextColor3==C.fromHex("D1AAFF"))
local swatch=button("PaletteSwatch")
table.insert(nodes,swatch)
screen.DescendantAdded.fire(swatch)
selectTheme("Lagoon")
assert(pin.TextColor3==C.fromHex("70F3D0") and swatch.BackgroundColor3==C.fromHex("223562"))
selectTheme("Ultra Black")
assert(pin.BackgroundColor3==C.fromHex("252525"))
pin.BackgroundColor3=C.fromHex("283E6C")
assert(pin.BackgroundColor3==C.fromHex("252525"))
local new=button("Reset")
table.insert(nodes,new)
screen.DescendantAdded.fire(new)
assert(new.TextColor3==C.fromHex("DDDDDD"))
local goals,track=palette(pin,{TextColor3=C.fromHex("99E8FF")})
local tween={Completed=signal(),Cancel=function(self) self.Completed.fire() end}
track(tween)
pin.TextColor3=C.fromHex("AAAAAA")
selectTheme("Red")
assert(pin.TextColor3==C.fromHex("FF8590"))
selectTheme("Blue",true)
tick(0.16)
local mid=pin.TextColor3
assert(mid~=C.fromHex("FF8590") and mid~=C.fromHex("6BE3FF"))
selectTheme("Gummy",true)
assert(pin.TextColor3==mid)
tick(1)
assert(not tick)
assert(pin.TextColor3==C.fromHex("007368"))
selectTheme("Blue")
assert(pin.TextColor3==C.fromHex("6BE3FF"))
current.reduce_motion=true
selectTheme("Standard",true)
assert(not tick)
assert(pin.BackgroundColor3==C.fromHex("283E6C") and pin.TextColor3==C.fromHex("99E8FF"))
print("Theme switching, direct recolor, late buttons, interrupted tweens, bee and blue restore passed")
current.color="#00ff00"
selectTheme("Custom")
local green=pin.TextColor3
current.color="#ff0000"
events.theme()
assert(green~=pin.TextColor3)
current.paint_enabled=true
current.paint_button="#ABCD11"
current.paint_hover="#FF1234"
current.paint_blend=50
events.theme()
assert(pin.BackgroundColor3==C.fromHex("ABCD11"))
selectTheme("Standard")
assert(pin.BackgroundColor3==C.fromHex("283E6C"))

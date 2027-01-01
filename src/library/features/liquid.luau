local Prefs=require("@s/library/preferences")
local M={}
local surfaces=setmetatable({},{__mode="k"})
local function active() return Prefs.Extra.finish==4 end
local function apply(frame,info)
	local enabled=active()
	local grad=frame:FindFirstChildOfClass("UIGradient")
	if enabled and not grad then
		grad=Instance.new("UIGradient")
		grad.Name="LiquidTint"
		grad.Rotation=68
		grad.Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromHex("B4C7FA"))
		grad.Parent=frame
	end
	if grad then
		if grad.Name=="LiquidTint" then grad.Enabled=enabled end
		grad.Transparency=if enabled then NumberSequence.new({
			NumberSequenceKeypoint.new(0,0.07),NumberSequenceKeypoint.new(0.35,0.32),
			NumberSequenceKeypoint.new(1,0.16)}) else info.base or NumberSequence.new(0)
	end
	local edge=frame:FindFirstChildOfClass("UIStroke")
	if not edge then return end
	local rim=edge:FindFirstChild("LiquidRim")
	if enabled and not rim then
		rim=Instance.new("UIGradient")
		rim.Name="LiquidRim"
		rim.Rotation=38
		rim.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(0.45,0.92),
			NumberSequenceKeypoint.new(1,0.08)})
		rim.Parent=edge
	end
	if rim then rim.Enabled=enabled end
end
function M.Bind(frame)
	local grad=frame:FindFirstChildOfClass("UIGradient")
	surfaces[frame]={base=grad and grad.Transparency}
	if active() then apply(frame,surfaces[frame]) end
end
function M.Refresh()
	for frame,info in surfaces do apply(frame,info) end
end
-- The reflection shares the sky's throttled clock. It never covers controls.
function M.Reflection(panel)
	local f=Instance.new("Frame")
	f.Name="Refraction"
	f.Size=UDim2.fromScale(1,1)
	f.Interactable=false
	f.BorderSizePixel=0
	f.BackgroundColor3=Color3.fromHex("ACDFFF")
	require("@s/library/utils").AddCorner(f,14)
	local g=Instance.new("UIGradient")
	g.Rotation=28
	g.Transparency=NumberSequence.new({
		NumberSequenceKeypoint.new(0,0.87),NumberSequenceKeypoint.new(0.23,1),
		NumberSequenceKeypoint.new(0.48,0.91),NumberSequenceKeypoint.new(0.55,0.99),
		NumberSequenceKeypoint.new(0.93,0.96),NumberSequenceKeypoint.new(1,0.88)})
	g.Parent=f
	f.Parent=panel
	return function(t)
		f.Visible=active()
		if f.Visible then
			g.Offset=Vector2.new(0.27*math.sin(0.46*t),0.14*math.cos(0.39*t))
			g.Rotation=27+13*math.sin(0.28*t)
		end
	end
end
return M

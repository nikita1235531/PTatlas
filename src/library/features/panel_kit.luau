local Prefs = require("@s/library/preferences")
local Motion = require("@s/library/motion")
local U = require("@s/library/utils")
local cfg = require("@s/core/config").State
local Scale = require("@s/library/features/scale")
local Kit = {}
function Kit.T(ru,en)
	return if Prefs.English() then en else ru
end
function Kit.Box(parent,name,y,height,color)
	local o=Instance.new("Frame")
	o.Name=name
	o.Position=UDim2.fromOffset(0,y)
	o.Size=UDim2.new(1,0,0,height)
	o.BackgroundColor3=color or U.FolderColor
	o.BorderSizePixel=0
	U.AddCorner(o,12)
	o.Parent=parent
	return o
end
function Kit.Label(parent,x,y,right,h,size,color)
	local l=Instance.new("TextLabel")
	l.BackgroundTransparency=1
	l.Text=""
	l.Position=UDim2.fromOffset(x,y)
	l.Size=UDim2.new(1,-x-right,0,h)
	l.Font=if size>=13 then Enum.Font.BuilderSansBold else Enum.Font.BuilderSansMedium
	l.TextSize=size
	l.TextColor3=color or U.Text
	l.TextXAlignment=Enum.TextXAlignment.Left
	l.TextTruncate=Enum.TextTruncate.AtEnd
	l.Parent=parent
	return l
end
function Kit.Button(parent,x,y,width,caption,fn)
	local b=Instance.new("TextButton")
	b.BackgroundColor3=U.ObjectLightColor
	b.TextColor3=U.Text
	b.BorderSizePixel=0
	b.Font=Enum.Font.BuilderSansBold
	b.TextSize=12
	b.TextTruncate=Enum.TextTruncate.AtEnd
	b.Text=caption
	b.Position=UDim2.new(if x<0 then 1 else 0,x,0,y)
	b.Size=UDim2.fromOffset(width,28)
	U.AddCorner(b,8)
	Motion.Button(b)
	b.Activated:Connect(function() fn() end)
	b.Parent=parent
	return b
end
function Kit.Width(node)
	return math.round(node.AbsoluteSize.X/Scale.Of(node))
end
-- Detached pages have no active timers. A page may be selected before its
-- first layout, or remain selected while the window is minimized.
function Kit.Bind(ui,page,refresh,period,metric,suspend)
	local dead,queued,version=false,false,0
	local function visible()
		return not dead and ui.Screen.Enabled and ui.Main.Visible and page.Visible and page:IsDescendantOf(ui.Screen)
			and ui.Content.Parent.Parent.Visible
	end
	local function render()
		if not visible() or Kit.Width(page.Frame)<1 then return end
		local start=os.clock()
		local ok,err=pcall(refresh)
		if metric then require("@s/features/ai/monitor").sample("UI / "..metric,os.clock()-start,ok) end
		if not ok then require("@s/core/diagnostics").Record("Universe panel",err) end
	end
	local function wake()
		if queued or dead then return end
		queued=true
		task.defer(function()
			queued=false
			if dead then return end
			version+=1
			local gen=version
			if suspend and not visible() then suspend() end
			while gen==version and visible() do
				render()
				task.wait(if cfg.perf_slow or cfg.perf_light then math.max(period,1) else period)
			end
		end)
	end
	local listeners={}
	local function watch(node,key,fn)
		table.insert(listeners,node:GetPropertyChangedSignal(key):Connect(fn))
	end
	watch(page,"Visible",wake)
	watch(ui.Screen,"Enabled",wake)
	watch(ui.Main,"Visible",wake)
	watch(ui.Content.Parent.Parent,"Visible",wake)
	watch(page.Frame,"AbsoluteSize",function() task.defer(render) end)
	Prefs.Watch(page,wake)
	page.Destroying:Once(function()
		dead=true
		if suspend then suspend() end
		for _,c in listeners do c:Disconnect() end
	end)
	return render
end
return Kit
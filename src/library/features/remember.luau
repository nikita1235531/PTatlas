local prefs=require("@s/library/preferences")
local bounds=require("@s/library/elements/bounds")
return function(node,window,screen,key)
	local data=prefs.Extra
	key="window:"..key
	local saved=data[key]
	local function restore()
		if type(saved)~="table" or #saved~=4 then return false end
		window.SetSize(saved[3],saved[4])
		local size=window.GetPhysicalSize()
		local v=screen.AbsoluteSize
		node.Position=UDim2.fromOffset(bounds(saved[1],saved[2],size.X,size.Y,v.X,v.Y,8))
		return true
	end
	restore()
	local pending=false
	local function changed()
		local p=node.Position
		local size=window.GetExpandedSize()
		saved={p.X.Offset,p.Y.Offset,size.X,size.Y}
		data[key]=saved
		if not pending then pending=true task.delay(0.6,function() pending=false prefs.Save() end) end
	end
	node:GetPropertyChangedSignal("Position"):Connect(changed)
	node:GetPropertyChangedSignal("Size"):Connect(changed)
	return restore
end

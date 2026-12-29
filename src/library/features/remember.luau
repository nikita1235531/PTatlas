local prefs = require("@s/library/preferences")
local bounds = require("@s/library/elements/bounds")
return function(node, window, screen, key)
	local data = prefs.Extra
	key = "window:" .. key
	local saved = data[key]
	local restoring = false
	local function restore()
		if type(saved) ~= "table" or #saved ~= 4 then
			return false
		end
		-- Resize fires changed() and can overwrite the saved position before it is read.
		local x, y, w, h = table.unpack(saved)
		restoring = true
		window.SetSize(w, h)
		local size = window.GetPhysicalSize()
		local v = screen.AbsoluteSize
		node.Position = UDim2.fromOffset(bounds(x, y, size.X, size.Y, v.X, v.Y, 8))
		restoring = false
		return true
	end
	restore()
	local pending = false
	local function changed()
		if restoring then
			return
		end
		local p = node.Position
		local size = window.GetExpandedSize()
		saved = { p.X.Offset, p.Y.Offset, size.X, size.Y }
		data[key] = saved
		if not pending then
			pending = true
			task.delay(0.6, function()
				pending = false
				prefs.Save()
			end)
		end
	end
	node:GetPropertyChangedSignal("Position"):Connect(changed)
	node:GetPropertyChangedSignal("Size"):Connect(changed)
	return restore
end

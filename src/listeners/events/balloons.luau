local cfg = require("@s/core/config").State
local listeners = require("@s/core/listeners")
local player = require("@s/services").LocalPlayer.Name
local owned = require("@s/listeners/state").Items.Balloon
local folder
local watched = {}
local serial = 0

local function forget(model)
	owned[model] = nil
	local record = watched[model]
	if record then
		listeners.Disconnect(record.key)
		watched[model] = nil
	end
end

local function refresh(model)
	if not folder or model.Parent ~= folder then
		forget(model)
		return
	end
	local owner = model:FindFirstChild("PlayerName")
	local body = model:FindFirstChild("BalloonBody")
	local record = watched[model]
	if record and record.owner ~= owner then
		forget(model)
	end
	if not owner or not owner:IsA("StringValue") then
		owned[model] = nil
		return
	end
	if not watched[model] then
		serial += 1
		local key = "balloonOwner" .. serial
		watched[model] = { owner = owner, key = key }
		listeners.Add(
			key,
			owner:GetPropertyChangedSignal("Value"):Connect(function()
				refresh(model)
			end)
		)
	end
	if owner.Value == player and body and body:IsA("BasePart") then
		owned[model] = { Body = body, Seen = os.clock() }
	else
		owned[model] = nil
	end
end

local function bind(nextFolder)
	if folder == nextFolder then
		return
	end
	listeners.Disconnect("balloons1")
	listeners.Disconnect("balloons2")
	for model in watched do
		forget(model)
	end
	table.clear(owned)
	folder = nextFolder
	if not folder then
		return
	end
	listeners.Add(
		"balloons1",
		folder.DescendantAdded:Connect(function(child)
			if child.Parent == folder then
				refresh(child)
			elseif child.Name == "BalloonBody" or child.Name == "PlayerName" then
				if child.Parent and child.Parent.Parent == folder then
					refresh(child.Parent)
				end
			end
		end)
	)
	listeners.Add(
		"balloons2",
		folder.DescendantRemoving:Connect(function(child)
			if child.Parent == folder then
				forget(child)
			elseif child.Parent and (child.Name == "PlayerName" or child.Name == "BalloonBody") then
				forget(child.Parent)
			end
		end)
	)
	for _, model in folder:GetChildren() do
		refresh(model)
	end
end

return function()
	local enabled = cfg.balloons
		or cfg.stay_under_balloons
		or (cfg.ai_enabled and cfg.ai_balloon > 0)
		or cfg.face_balloons
		or cfg.face_gballoons
		or cfg.hide_balloons
	if not enabled then
		listeners.Disconnect("balloonFolderAdded")
		listeners.Disconnect("balloonFolderRemoved")
		bind(nil)
		return
	end
	local parent = workspace.Balloons
	if not listeners.Get("balloonFolderAdded") then
		listeners.Add(
			"balloonFolderAdded",
			parent.ChildAdded:Connect(function(child)
				if child.Name == "FieldBalloons" then
					bind(child)
				end
			end)
		)
		listeners.Add(
			"balloonFolderRemoved",
			parent.ChildRemoved:Connect(function(child)
				if child == folder then
					bind(nil)
				end
			end)
		)
	end
	bind(parent:FindFirstChild("FieldBalloons"))
end

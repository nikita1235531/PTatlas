local cfg = require("@s/core/config").State
local listeners = require("@s/core/listeners")
local player = require("@s/services").LocalPlayer.Name
local owned = require("@s/listeners/state").Items.Balloon
local available = require("@s/features/ai/balloon_status")
local state = require("@s/state")
local items = require("@s/listeners/state").Items
local function remove(model)
	if owned[model] then
		owned[model] = nil
		items.BalloonRevision = (items.BalloonRevision or 0) + 1
		local ctx = state.Context
		if ctx.BalloonFarm and ctx.Origin and not require("@s/features/ai/under")(ctx.Origin) then
			ctx.Cancelled2 = true
		end
	end
end
local folder
local watched = {}
local serial = 0

local function forget(model)
	remove(model)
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
		remove(model)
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
		local data = { Body = body, Seen = os.clock() }
		if available(model, data, data.Seen) then
			owned[model] = data
			items.BalloonRevision = (items.BalloonRevision or 0) + 1
		else
			remove(model)
		end
	else
		remove(model)
	end
end

local function bind(nextFolder)
	if folder == nextFolder then
		return
	end
	listeners.Disconnect("balloonActivity")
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
	local elapsed = 0
	listeners.Add("balloonActivity", require("@s/services").RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed < 0.15 then return end
		elapsed = 0
		local now = os.clock()
		for model, data in owned do
			if not available(model, data, now) then remove(model) end
		end
	end))
	for _, model in folder:GetChildren() do
		refresh(model)
	end
end

return function()
	local enabled = cfg.balloons
		or cfg.stay_under_balloons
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

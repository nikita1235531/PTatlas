local Config = require("@s/core/config")
local State = require("@s/state")
local Remotes = require("@s/remotes")
local Prefs = require("@s/library/preferences")

local function nearest(point, fields)
	local best, dist = "—", math.huge
	for _, field in fields do
		if field:IsA("BasePart") then
			local gap = (field.Position - point).Magnitude
			if gap < dist then
				best, dist = field.Name, gap
			end
		end
	end
	return best
end

return function(ui)
	local screen = ui.Screen
	local marks = {}
	local function prune(active)
		for part, marker in marks do
			if not active[part] then
				marker:Destroy()
				marks[part] = nil
			end
		end
	end
	local function mark(part, title)
		local board = marks[part]
		if not board then
			board = Instance.new("BillboardGui")
			board.Name = "UniverseGift"
			board.Adornee = part
			board.Size = UDim2.fromOffset(168, 25)
			board.StudsOffsetWorldSpace = Vector3.new(0, 5, 0)
			board.AlwaysOnTop = true
			local tag = Instance.new("TextLabel")
			tag.BackgroundColor3 = Color3.fromRGB(18, 34, 56)
			tag.BackgroundTransparency = 0.12
			tag.Size = UDim2.fromScale(1, 1)
			tag.Font = Enum.Font.BuilderSansBold
			tag.TextSize = 12
			tag.TextColor3 = Color3.fromRGB(155, 255, 214)
			Instance.new("UICorner", tag)
			tag.Parent = board
			board.Parent = game:GetService("Players").LocalPlayer.PlayerGui
			marks[part] = board
		end
		board.TextLabel.Text = title
	end
	local function update()
		local cfg = Config.State
		local visible = screen.Enabled and ui.Main.Visible and State.SelectedTab and State.SelectedTab.Name == "Beesmas"
		if not cfg.gift_markers then
			prune({})
		end
		if not visible and not cfg.gift_markers then
			return
		end
		local toys = workspace:FindFirstChild("Toys")
		local zones = workspace:FindFirstChild("FlowerZones")
		local fields = zones and zones:GetChildren() or {}
		local cache = Remotes.Cache()
		local uses = cache and cache.Totals and cache.Totals.ToyUses or {}
		local active, rows = {}, {}
		local ru = not Prefs.English()
		for _, toy in (if toys then toys:GetChildren() else {}) do
			if not toy.Name:match(" Gift Box$") then
				continue
			end
			local opened = (tonumber(uses[toy.Name]) or 0) > 0
			if opened and cfg.gift_unopened then
				continue
			end
			local part = toy:FindFirstChild("Platform") or toy:FindFirstChildWhichIsA("BasePart", true)
			local name = toy.Name .. (if opened then " ✓" else "")
			if part and part:IsA("BasePart") then
				local p = part.Position
				local distance = if State.Root
					then " · " .. math.round((State.Root.Position - p).Magnitude) .. " st"
					else ""
				if cfg.gift_markers then
					active[part] = true
					mark(part, name .. distance)
				end
				if visible then
					table.insert(
						rows,
						name
							.. distance
							.. "\n"
							.. (if ru then "Рядом · " else "Near · ")
							.. nearest(p, fields)
							.. string.format("\nXYZ   %d   %d   %d", math.round(p.X), math.round(p.Y), math.round(p.Z))
					)
				end
			else
				table.insert(
					rows,
					name .. " · " .. (if ru then "Нет координат" else "Position unavailable")
				)
			end
		end
		prune(active)
		local publish = Config.GetUpdateEvent("gift_list")
		if visible and publish then
			table.sort(rows)
			publish(
				if #rows > 0
					then table.concat(rows, "\n\n")
					elseif ru then "Нет загруженных подарков по фильтру"
					else "No matching gift boxes loaded"
			)
		end
	end
	screen.Destroying:Once(function()
		prune({})
	end)
	screen.Destroying:Once(Config.Subscribe("gift_markers", function(enabled)
		if not enabled then
			prune({})
		end
	end))
	task.spawn(function()
		while screen.Parent do
			local ok, err = pcall(update)
			if not ok then
				require("@s/core/diagnostics").Record("Beesmas", err)
			end
			task.wait(if Config.State.perf_slow then 3 else 1)
		end
	end)
end

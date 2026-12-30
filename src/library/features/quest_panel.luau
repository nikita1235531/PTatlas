local Model = require("@s/features/quest_panel")
local R = require("@s/remotes")
local State = require("@s/state")
local Config = require("@s/core/config")
local Tasks = require("@s/core/tasks")
local Services = require("@s/services")
local RS = Services.ReplicatedStorage
local Utils = require("@s/library/utils")
local Prefs = require("@s/library/preferences")
local Motion = require("@s/library/motion")
local format = require("@s/utils/format").FormatNum
local function text(parent, size, bold)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Font = if bold then Enum.Font.BuilderSansBold else Enum.Font.BuilderSansMedium
	t.TextSize = size
	t.TextColor3 = if bold then Utils.Text else Utils.Muted
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextTruncate = Enum.TextTruncate.AtEnd
	t.Text = ""
	t.Parent = parent
	return t
end
local function column(folder)
	local root = Instance.new("Frame")
	root.Name = "QuestRows"
	root.BackgroundTransparency = 1
	root.Size = UDim2.new(1, -11, 0, 23)
	root.Parent = folder.Box
	local header = text(root, 11, false)
	header.Size = UDim2.new(1, 0, 0, 20)
	return { folder = folder, root = root, header = header, pool = {} }
end
local function card(col, index, click)
	local holder = Instance.new(if click then "TextButton" else "Frame")
	holder.Name = "QuestRow" .. index
	if click then
		holder.Text = ""
		holder.AutoButtonColor = false
		holder.Activated:Connect(function()
			click(index)
		end)
	end
	holder.BorderSizePixel = 0
	holder.BackgroundColor3 = Utils.ObjectColor
	Utils.AddCorner(holder, 9)
	holder.Parent = col.root
	local title = text(holder, 12, true)
	title.TextWrapped = true
	title.TextTruncate = Enum.TextTruncate.None
	title.Position = UDim2.fromOffset(9, 5)
	local percent = text(holder, 11, true)
	percent.Position = UDim2.new(1, -54, 0, 5)
	percent.Size = UDim2.fromOffset(45, 16)
	percent.TextXAlignment = Enum.TextXAlignment.Right
	local sub = text(holder, 11, false)
	sub.Position = UDim2.new(0, 9, 1, -29)
	sub.Size = UDim2.new(1, -18, 0, 15)
	local track = Instance.new("Frame")
	track.BorderSizePixel = 0
	track.BackgroundColor3 = Utils.BackgroundColor
	track.Size = UDim2.new(1, -18, 0, 4)
	track.Position = UDim2.new(0, 9, 1, -10)
	Utils.AddCorner(track, 2)
	track.Parent = holder
	local bar = track:Clone()
	bar.Size = UDim2.fromScale(0, 1)
	bar.Position = UDim2.fromScale(0, 0)
	Utils.BindMainColor(bar)
	bar.Parent = track
	local marker = Instance.new("Frame")
	marker.Size = UDim2.new(0, 3, 1, -12)
	marker.Position = UDim2.fromOffset(0, 6)
	marker.BorderSizePixel = 0
	Utils.AddCorner(marker, 2)
	Utils.BindMainColor(marker)
	marker.Parent = holder
	local item = { holder = holder, title = title, percent = percent, sub = sub, fill = bar, marker = marker }
	col.pool[index] = item
	return item
end
local function render(col, list, selected, click)
	local y = 23
	local width = math.max(65, col.root.AbsoluteSize.X / require("@s/library/features/scale").Of(col.root) - 68)
	for i, row in list do
		local c = col.pool[i] or card(col, i, click)
		local active = click ~= nil and row.id == selected
		c.marker.Visible = active
		c.holder.Visible = true
		c.holder.BackgroundTransparency = if click and not active then 0.38 else 0
		local title = Prefs.Text(row.title)
		if c.title.Text ~= title or c.width ~= width then
			c.width = width
			c.title.Text = title
			local size = Services.TextService:GetTextSize(title, 12, c.title.Font, Vector2.new(width, 10000))
			c.height = math.max(17, math.ceil(size.Y) + 3)
			c.title.Size = UDim2.new(1, -66, 0, c.height)
		end
		local h = c.height + 37
		c.holder.Position = UDim2.fromOffset(0, y)
		c.holder.Size = UDim2.new(1, 0, 0, h)
		y += h + 5
		c.percent.Text = Model.Percent(row.fraction)
		c.percent.TextColor3 = if row.fraction == 1 then Color3.fromHex("73E5AC") else Utils.Text
		if click then
			local npc = if row.npc ~= "" then Prefs.Text(row.npc) .. "  ·  " else ""
			c.sub.Text = npc .. (if #row.goals > 0 then row.done .. " / " .. #row.goals else "—")
		else
			c.sub.Text = if row.current
				then format(row.current) .. " / " .. format(row.total)
				elseif row.fraction == 1 then Prefs.Text("Completed")
				else Model.Percent(row.fraction)
		end
		local fraction = row.fraction or 0
		if c.fraction ~= fraction then
			c.fraction = fraction
			Motion.Play(c.fill, Motion.Enter, { Size = UDim2.fromScale(fraction, 1) })
		end
	end
	for i = #list + 1, #col.pool do
		col.pool[i].holder.Visible = false
	end
	if col.root.Size.Y.Offset ~= y then
		col.root.Size = UDim2.new(1, -11, 0, y)
		col.folder.SetChildHeight(col.root, y)
	end
end
return function(folders)
	local left, right = column(folders[1]), column(folders[2])
	local rows, selected
	local function draw()
		local picked
		for _, row in rows or {} do
			if row.id == selected then
				picked = row
				break
			end
		end
		picked = picked or (rows and rows[1])
		selected = picked and picked.id
		left.header.Text = if not rows
			then Prefs.Text("Loading quests")
			elseif #rows == 0 then Prefs.Text("No active quests")
			else Prefs.Text("Active quests") .. "  ·  " .. #rows
		right.header.Text = if not picked
			then "—"
			elseif #picked.goals == 0 then Prefs.Text("Progress unavailable")
			else picked.title
		render(left, rows or {}, selected, function(i)
			if not rows or not rows[i] then
				return
			end
			selected = rows[i].id
			draw()
			local page = right.folder.Instance.Parent
			if page and page:IsA("ScrollingFrame") then
				local offset = if page == left.folder.Instance.Parent
					then right.folder.Instance.AbsolutePosition.Y - page.AbsolutePosition.Y + page.CanvasPosition.Y
					else 0
				page.CanvasPosition = Vector2.new(0, math.max(0, offset))
			end
		end)
		render(right, if picked then picked.goals else {})
	end
	local function refresh()
		local data = R.Cache()
		rows = Model.Read(data, R, function(fn, isTasks)
			return R.SecureCall(fn, if isTasks then RS.Quests else RS.Gui.QuestMenu.QuestMenuData, data)
		end)
		draw()
	end
	local dirty = true
	local function resize()
		dirty = true
	end
	left.root:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	right.root:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	Prefs.Watch(left.root, resize)
	Tasks.Add("QuestPanel", function()
		local deadline = 0
		while State.Active and left.root.Parent do
			if State.SelectedTab and State.SelectedTab.Name == "Quests" and left.folder.Instance.Visible then
				if os.clock() >= deadline or dirty then
					local reload = os.clock() >= deadline
					dirty = false
					local ok, err = pcall(if reload then refresh else draw)
					if not ok then
                    rows=nil
                    pcall(draw)
						require("@s/core/diagnostics").Record("QuestPanel", err)
						left.header.Text = Prefs.Text("Progress unavailable")
					end
					if reload then
						deadline = os.clock() + (if Config.State.perf_slow then 4 else 1.5)
					end
				end
			else
				deadline = 0
			end
			task.wait(0.35)
		end
	end)
end

const Config = require("@s/core/config")
const Icons = require("@s/library/icons").Planters
const Utils = require("@s/library/utils")
const Prefs = require("@s/library/preferences")

return function(parent: Instance, id: string)
	const row = Instance.new("Frame")
	row.Name = id
	row.BackgroundTransparency = 1
	row.Size = UDim2.new(1, -11, 0, 43)
	const icon = Instance.new("ImageLabel")
	icon.BackgroundTransparency = 1
	icon.Position = UDim2.fromOffset(1, 5)
	icon.Size = UDim2.fromOffset(28, 28)
	icon.ScaleType = Enum.ScaleType.Fit
	icon.Visible = false
	icon.Parent = row

	const function label(y: number, size: number, color: Color3)
		const node = Instance.new("TextLabel")
		node.BackgroundTransparency = 1
		node.Font = Enum.Font.BuilderSansMedium
		node.TextXAlignment = Enum.TextXAlignment.Left
		node.TextTruncate = Enum.TextTruncate.AtEnd
		node.Position = UDim2.fromOffset(36, y)
		node.Size = UDim2.new(1, -92, 0, 17)
		node.TextColor3 = color
		node.TextSize = size
		node.Text = ""
		node.Parent = row
		return node
	end
	const title = label(2, 13, Utils.Text)
	const field = label(18, 11, Utils.Muted)
	field.Size = UDim2.new(1, -38, 0, 16)
	const growth = label(2, 12, Utils.Ice)
	growth.Position = UDim2.new(1, -55, 0, 2)
	growth.Size = UDim2.fromOffset(54, 17)
	growth.TextXAlignment = Enum.TextXAlignment.Right
	growth.Font = Enum.Font.BuilderSansBold

	const track = Instance.new("Frame")
	track.Position = UDim2.fromOffset(36, 36)
	track.Size = UDim2.new(1, -38, 0, 3)
	track.BackgroundColor3 = Utils.ObjectLightColor
	track.BorderSizePixel = 0
	track.Visible = false
	Utils.AddCorner(track, 2)
	track.Parent = row
	const fill = Instance.new("Frame")
	fill.BorderSizePixel = 0
	fill.BackgroundColor3 = Utils.Ice
	Utils.AddCorner(fill, 2)
	fill.Parent = track
	local name, zone = "", ""
	const function refresh()
		icon.Image = Icons[name] or ""
		icon.Visible = icon.Image ~= ""
		title.Text = if name == "" then Prefs.Text("Empty slot") else name
		field.Text = Prefs.Text(zone)
	end
	Prefs.Watch(row, refresh)
	Config.BindUpdate(row, id .. "_name", function(value)
		name = tostring(value)
		refresh()
	end)
	Config.BindUpdate(row, id .. "_field", function(value)
		zone = tostring(value)
		refresh()
	end)
	Config.BindUpdate(row, id, function(value)
		growth.Text = tostring(value)
		const pct = tonumber(growth.Text:match("[%d.]+") or "")
		track.Visible = pct ~= nil
		fill.Size = UDim2.fromScale(math.clamp((pct or 0) / 100, 0, 1), 1)
		fill.BackgroundColor3 = if pct and pct >= 100 then Color3.fromHex("73E5AC") else Utils.Ice
	end)
	row.Parent = parent
end

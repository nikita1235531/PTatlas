const Prefs = require("@s/library/preferences")
const Metrics = require("@s/library/features/metrics")
const Config = require("@s/core/config")
const Utils = require("@s/library/utils")
const Player = require("@s/services").LocalPlayer
const Logo = require("@s/library/elements/logo")

return function(bar: Frame)
	const pill = Instance.new("Frame")
	pill.Name = "MiniStats"
	pill.BackgroundTransparency = 1
	pill.Size = UDim2.new(1,-66,1,0)
	pill.Visible = false
	pill.Parent = bar

	const avatar = Instance.new("ImageLabel")
	avatar.Name = "UniverseProfile"
	avatar.Size = UDim2.fromOffset(36,36)
	avatar.Position = UDim2.fromOffset(7,7)
	avatar.BackgroundColor3 = Utils.ObjectLightColor
	avatar.BorderSizePixel = 0
	avatar.Image = `rbxthumb://type=AvatarHeadShot&id={Player.UserId}&w=150&h=150`
	Utils.AddCorner(avatar, 18)
	avatar.Parent = pill
	const fallback = Logo(pill, 34)
	fallback.Position = UDim2.fromOffset(8,8)
	const function showAvatar()
		avatar.Visible = avatar.IsLoaded and not Config.State.anonymous
		fallback.Visible = not avatar.Visible
	end
	avatar:GetPropertyChangedSignal("IsLoaded"):Connect(showAvatar)
	avatar.Destroying:Once(Config.Subscribe("anonymous", showAvatar))
	showAvatar()

	const function line(y: number, size: number, bold: boolean)
		const label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Font = if bold then Enum.Font.BuilderSansBold else Enum.Font.BuilderSansMedium
		label.TextColor3 = if bold then Color3.new(1,1,1) else Utils.Muted
		label.TextSize = size
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextTruncate = Enum.TextTruncate.AtEnd
		label.Position = UDim2.fromOffset(52,y)
		label.Size = UDim2.new(1,-116,0,17)
		label.Parent = pill
		return label
	end
	const earned = line(7,13,true)
	earned.TextColor3 = Utils.Ice
	const rate = line(25,10,false)
	earned.Text = "Universe"
	rate.Text = "—"
	const dots: {Frame} = {}
	for i = 1, 7 do
		const dot = Instance.new("Frame")
		dot.BorderSizePixel = 0
		dot.BackgroundColor3 = if i == 7 then Utils.Pink else Utils.Ice
		dot.BackgroundTransparency = 0.75
		dot.Size = UDim2.fromOffset(4,4)
		dot.Position = UDim2.new(1,-62 + i * 6,0,14)
		Utils.AddCorner(dot, 1)
		dot.Parent = pill
		dots[i] = dot
	end
	const bag = line(24,10,true)
	bag.Position = UDim2.new(1,-58,0,24)
	bag.Size = UDim2.fromOffset(44,17)
	bag.TextXAlignment = Enum.TextXAlignment.Center
	bag.Text = "—"
	Metrics.Bind(pill, function(_, hourly, total, fraction)
		earned.Text = total .. "  " .. Prefs.Text("honey")
		rate.Text = hourly .. " " .. Prefs.Text("/ h")
		bag.Text = if fraction < 0 then "—" else `{math.round(100*fraction)}%`
		for i, dot in dots do
			dot.BackgroundTransparency = if i <= math.round(fraction * 7) then 0 else 0.75
		end
	end)
	return pill
end

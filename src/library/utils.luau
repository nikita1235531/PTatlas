const INDICATOR = "https://www.roblox.com/Thumbs/Asset.ashx?width=420&height=420&assetId=4731371541"
const SETTINGS_ICON = "rbxassetid://10734950309"
const INDENT_ICON = "rbxassetid://10709812485"

local MAIN_COLOR = Color3.fromHex("5864DC")
const ORIGINAL_COLOR = MAIN_COLOR

const BACKGROUND_COLOR = Color3.fromHex("0E1019")
const MODAL_BACKGROUND_COLOR = Color3.fromHex("181B2A")
const TABS_BACK_COLOR = Color3.fromHex("10121E")
const MODAL_TABS_BACK_COLOR = Color3.fromHex("202437")
const FOLDER_COLOR = Color3.fromHex("191D2D")
const OBJECT_COLOR = Color3.fromHex("23283C")
const OBJECT_LIGHT_COLOR = Color3.fromHex("343D5C")

const function AddCorner(parent: Instance, radius: number)
	const corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
	return corner
end

const function AddBorder(parent: Instance, color: Color3)
	const border = Instance.new("UIStroke")
	border.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	border.Color = color
	border.Parent = parent
	return border
end

const function AddListLayout(parent: Instance, padding: number)
	const layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, padding)
	layout.Parent = parent
	return layout
end

export type PaddingValues = {
	Top: number?,
	Bottom: number?,
	Left: number?,
	Right: number?,
}

-- stylua: ignore
--- `values`: Optional `Top`, `Bottom`, `Left` and `Right` offsets in pixels.
const function AddPadding(parent: Instance, values: PaddingValues)
	const padding = Instance.new("UIPadding")
	if values.Top then    padding.PaddingTop = UDim.new(0, values.Top) end
	if values.Bottom then padding.PaddingBottom = UDim.new(0, values.Bottom) end
	if values.Left then   padding.PaddingLeft = UDim.new(0, values.Left) end
	if values.Right then  padding.PaddingRight = UDim.new(0, values.Right) end
	padding.Parent = parent
	return padding
end

-- stylua: ignore
const function CenteredPosition(viewport: Vector2, size: Vector2): UDim2
	return UDim2.fromOffset(
		math.max(8, (viewport.X - size.X) / 2),
		math.max(8, (viewport.Y - size.Y) / 2)
	)
end

const accent_backgrounds: {
	[GuiObject]: boolean?,
} = setmetatable({}, { __mode = "k" })

const function BindMainColor(instance: GuiObject)
	instance.BackgroundColor3 = MAIN_COLOR
	accent_backgrounds[instance] = true

	instance.Destroying:Once(function()
		accent_backgrounds[instance] = nil
	end)
end

const function SetMainColor(color: Color3)
	if color ~= MAIN_COLOR then
		MAIN_COLOR = color

		for instance in accent_backgrounds do
			instance.BackgroundColor3 = color
		end
	end
end

return {
	Lilac = Color3.fromHex("B7B6FF"),
	Line = Color3.fromHex("414965"),
	Ice = Color3.fromHex("92DAFF"),
	Pink = Color3.fromHex("C1A5FF"),
	Indicator = INDICATOR,
	SettingsIcon = SETTINGS_ICON,
	IndentIcon = INDENT_ICON,

	OriginalColor = ORIGINAL_COLOR,
	BackgroundColor = BACKGROUND_COLOR,
	ModalBackgroundColor = MODAL_BACKGROUND_COLOR,
	TabsBackColor = TABS_BACK_COLOR,
	ModalTabsBackColor = MODAL_TABS_BACK_COLOR,
	FolderColor = FOLDER_COLOR,
	ObjectColor = OBJECT_COLOR,
	ObjectLightColor = OBJECT_LIGHT_COLOR,

	MainColor = function()
		return MAIN_COLOR
	end,

	SetMainColor = SetMainColor,
	BindMainColor = BindMainColor,

	AddBorder = AddBorder,
	Muted = Color3.fromHex("ABB4CE"),
	Text = Color3.fromHex("EDF0FC"),
	AddCorner = AddCorner,
	AddListLayout = AddListLayout,
	AddPadding = AddPadding,
	CenteredPosition = CenteredPosition,

	Tween10 = TweenInfo.new(0.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	Tween12 = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	Tween16 = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	LayoutTween = TweenInfo.new(0.29, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
}

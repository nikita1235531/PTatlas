const Prefs = require("@s/library/preferences")
const Types = require("@s/types")
const State = require("@s/state")

const Motion = require("@s/library/motion")

const ShowIf = require("@s/library/show_if")
const Utils = require("@s/library/utils")
const AddCorner = Utils.AddCorner
const AddPadding = Utils.AddPadding
const AddListLayout = Utils.AddListLayout

local folder_instance: Frame
const function clone_folder()
	if not folder_instance then
		const folder = Instance.new("Frame")
		folder_instance = folder

		folder.BackgroundColor3 = Utils.BackgroundColor
		folder.BackgroundTransparency = 0.42
		folder.BorderSizePixel = 0
		folder.ClipsDescendants = true
		folder.Size = UDim2.new(1, 0, 0, 23)
		AddCorner(folder, 10)
		const outline = Utils.AddBorder(folder, Utils.Muted)
		outline.Transparency = 0.8

		const header = Instance.new("TextButton")
		header.AutoButtonColor = false
		header.Text = ""
		header.BackgroundTransparency = 1
		header.BorderSizePixel = 0
		header.ClipsDescendants = true
		header.Size = UDim2.new(1, 0, 0, 23)
		AddCorner(header, 10)
		header.Parent = folder

		const title = Instance.new("TextLabel")
		title.BackgroundTransparency = 1
		title.BorderSizePixel = 0
		title.TextTruncate = Enum.TextTruncate.AtEnd
		title.RichText = true
		AddPadding(title, { Left = 5, Right = 5 })
		title.Font = Enum.Font.BuilderSansBold
		title.TextColor3 = Color3.fromRGB(235, 235, 235)
		title.TextSize = 12
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.Position = UDim2.fromOffset(7, 1)
		title.Size = UDim2.new(1, -38, 0, 20)
		title.Parent = header

		const indicator = Instance.new("ImageLabel")
		indicator.BackgroundTransparency = 1
		indicator.BorderSizePixel = 0
		indicator.Image = Utils.Indicator
		indicator.Rotation = 180
		indicator.Position = UDim2.new(1, -21, 0, 5)
		indicator.Size = UDim2.fromOffset(12, 12)
		indicator.ImageTransparency = 0.3
		indicator.ImageColor3 = Utils.Muted
		indicator.Parent = header

		const box = Instance.new("Frame")
		box.Name = "Box"
		box.BackgroundTransparency = 1
		box.ClipsDescendants = true
		box.Position = UDim2.fromOffset(0, 21)
		box.Size = UDim2.new(1, 0, 1, -21)
		box.Visible = false
		AddCorner(box, 4)
		AddListLayout(box, 3)
		AddPadding(box, { Top = 4, Left = 11 })
		box.Parent = folder

		-- A single non-interactive overlay fades rows without changing their
		-- individual transparencies or rasterizing long lists in a CanvasGroup.
		const fade = Instance.new("Frame")
		fade.Name = "Fade"
		fade.Interactable = false
		fade.BorderSizePixel = 0
		fade.Position = UDim2.fromOffset(2, 22)
		fade.Size = UDim2.new(1, -4, 1, -23)
		fade.Visible = false
		fade.ZIndex = 3
		AddCorner(fade, 8)
		fade.Parent = folder
	end

	return (folder_instance :: Frame & {
		read UICorner: UICorner,
		read Fade: Frame,
		read UIStroke: UIStroke,
		read Box: Frame & {
			read UICorner: UICorner,
			read UIListLayout: UIListLayout,
			read UIPadding: UIPadding,
		},
		read TextButton: TextButton & {
			read UICorner: UICorner,
			read TextLabel: TextLabel,
			read ImageLabel: ImageLabel,
		},
	}):Clone()
end

return function(
	tab: Types.Tab?,
	title: string,
	left_parent: Instance,
	right_parent: Instance?,
	options: Types.FolderOptions?
)
	const instance = clone_folder()
	const box = instance.Box
	const padding = box.UIPadding
	const layout = box.UIListLayout

	const header = instance.TextButton
	const fade = instance.Fade
	const indicator = header.ImageLabel

	const right = if options then options.Right else nil
	const enabled = if options then options.Enabled else nil
	const enabled_when_desktop = if options then options.Enabled_D else nil

	local activeCount = 0
	const function SetCount(count: number)
		activeCount = count
		const escaped_title = Prefs.Text(title):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
		header.TextLabel.Text = if count > 0
			then `{escaped_title}  <font color="#DADADA" size="10">{count} {Prefs.Text("on")}</font>`
			else escaped_title
	end
	Prefs.Watch(header, function() SetCount(activeCount) end)
	instance.Parent = if State.Desktop and right then right_parent else left_parent

	local is_open = false
	const pushed_heights: { [GuiObject]: number? } = {}
	setmetatable(pushed_heights, { __mode = "k" })

	local target_height = 23
	const function tween_size(height: number)
		if height == target_height then return end
		target_height = height
		Motion.Play(instance, Utils.LayoutTween, { Size = UDim2.new(1, 0, 0, height) })
	end

	local refresh_folder: () -> ()

	const rows = ShowIf.Track(box, function()
		refresh_folder()
	end)

	const function get_open_height(): number
		local height = 21 + 10 + padding.PaddingTop.Offset + padding.PaddingBottom.Offset
		local visible_count = 0

		for _, child in box:GetChildren() do
			if child:IsA("GuiObject") then
				const target = rows.GetTargetHeight(child)
				if target ~= nil then
					height += pushed_heights[child] or target
					visible_count += 1
				end
			end
		end

		if visible_count > 1 then
			height += (visible_count - 1) * layout.Padding.Offset
		end

		return height
	end

	-- When config loads and all showifs change at once
	local refresh_pending = false

	refresh_folder = function()
		-- stylua: ignore
		if refresh_pending then return end
		refresh_pending = true

		task.defer(function()
			refresh_pending = false

			if is_open and instance.Parent then
				const height = get_open_height()
				rows.ApplyPending(true)
				tween_size(height)
			else
				rows.ApplyPending(false)
			end
		end)
	end

	const function SetChildHeight(child: GuiObject, height: number?)
		rows.FinishTransition(child)
		pushed_heights[child] = height
		refresh_folder()
	end

	const function SetLayout(desktop: boolean?)
		instance.Parent = if desktop and right then right_parent else left_parent
	end

	const function SetOpen(open: boolean)
		-- stylua: ignore
		if is_open == open then return end
		is_open = open
		box.Interactable = open
		if open then box.Visible = true end
		tween_size(if open then get_open_height() else 23)
		Motion.Play(instance, Utils.LayoutTween, { BackgroundTransparency = if open then 0 else 0.42 })
		Motion.Play(indicator, Utils.LayoutTween, { Rotation = if open then 90 else 180 })

		-- Reverse from the current opacity on a second click. An unrelated
		-- height update must not cancel the fade or hide the reopened rows.
		fade.BackgroundColor3 = instance.BackgroundColor3
		fade.Visible = Motion.Enabled()
		const tween = Motion.Create(fade, Utils.LayoutTween, { BackgroundTransparency = if open then 1 else 0 })
		tween.Completed:Once(function(state)
			if state == Enum.PlaybackState.Completed and is_open == open then
				fade.Visible = false
				box.Visible = open
			end
		end)
		tween:Play()
	end

	const function hover(active: boolean)
		Motion.Play(instance.UIStroke, Utils.Tween16, { Transparency = if active then 0.42 else 0.8 })
		Motion.Play(indicator, Utils.Tween16, { ImageColor3 = if active then Utils.Ice else Utils.Muted })
	end
	header.MouseEnter:Connect(function() hover(true) end)
	header.MouseLeave:Connect(function() hover(false) end)
	header.Activated:Connect(function()
		SetOpen(not is_open)
	end)

	if enabled or enabled_when_desktop and State.Desktop then
		SetOpen(true)
	end

	local hidden = false
	local filtered = false
	local on_availability_changed: (() -> ())?

	const function OnAvailabilityChanged(callback: () -> ())
		on_availability_changed = callback
	end

	const function IsHidden(): boolean
		return hidden
	end

	const function SetFiltered(is_filtered: boolean)
		filtered = is_filtered
		instance.Visible = not hidden and not filtered
	end

	ShowIf.Bind(instance, options and options.ShowIf, function(visible)
		const changed = hidden == visible
		hidden = not visible
		instance.Visible = not hidden and not filtered

		if changed and on_availability_changed then
			on_availability_changed()
		end
	end)

	export type Folder2 = {
		read Instance: Frame,
		read Box: Frame,
		read IsHidden: () -> boolean,
		read OnAvailabilityChanged: (callback: () -> ()) -> (),
		read SetFiltered: (is_filtered: boolean) -> (),
		read SetLayout: (desktop: boolean?) -> (),
		read SetCount: (number) -> (),
		read SetOpen: (open: boolean) -> (),
		read SetChildHeight: (child: GuiObject, height: number) -> (),
	}

	const Folder: Folder2 = {
		Instance = instance,
		Box = box,
		IsHidden = IsHidden,
		OnAvailabilityChanged = OnAvailabilityChanged,
		SetFiltered = SetFiltered,
		SetLayout = SetLayout,
		SetCount = SetCount,
		SetOpen = SetOpen,
		SetChildHeight = SetChildHeight,
	}

	if tab then
		table.insert(tab.Folders, Folder)
	end
	return Folder
end

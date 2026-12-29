const Types = require("@s/types")
const CreateModal = require("@s/library/elements/modal")
const CreateButton = require("@s/library/elements/button")

export type Row = {
	read Text: string,
	--- Text of a button under it.
	read Button: string?,
	read Click: (() -> ())?,
	--- What the button asks first, so that it needs a second click.
	read Sure: string?,
}

const SURE_SECONDS = 4

const open: { [string]: Frame? } = {}

const function add_row(box: Instance, row: Row, order: number, refresh: () -> ())
	const label = Instance.new("TextLabel")
	label.AutomaticSize = Enum.AutomaticSize.Y
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamMedium
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextSize = 13
	label.TextWrapped = true
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Size = UDim2.new(1, 0, 0, 17)
	label.Text = row.Text
	label.LayoutOrder = order
	label.Parent = box

	const click = row.Click
	if row.Button and click then
		const button = CreateButton(box, row.Button)
		button.LayoutOrder = order
		local sure_until = if row.Sure then 0 else math.huge
		button.Activated:Connect(function()
			if row.Sure and os.clock() > sure_until then
				sure_until = os.clock() + SURE_SECONDS
				button.Text = row.Sure
				button.AutomaticSize = Enum.AutomaticSize.X
				return
			end
			click()
			refresh()
		end)
	end
end

const LIVE_SECONDS = 0.5

--- Opens (or closes) a window with lines of text. `get_rows` runs again after a button was used, and when the
--- answer of `version` changes.
return function(library: Types.UI, title: string, get_rows: () -> { Row }, version: (() -> string)?, keep_open: boolean?)
	const old = open[title]
	if keep_open and old and old.Parent then
		return
	end
	open[title] = nil
	if old and old.Parent then
		old:Destroy()
		return
	end

	const modal = CreateModal(library.Screen, library.Main, title)
	open[title] = modal.Instance
	const box = modal.Box
	box.TextBox:Destroy()

	const function refresh()
		for _, child in box:GetChildren() do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		for i, row in get_rows() do
			add_row(box, row, i, refresh)
		end
	end
	refresh()

	if version then
		task.spawn(function()
			local shown = version()
			while modal.Instance.Parent do
				task.wait(LIVE_SECONDS)
				const now = version()
				if now ~= shown and modal.Instance.Parent then
					shown = now
					refresh()
				end
			end
		end)
	end
end

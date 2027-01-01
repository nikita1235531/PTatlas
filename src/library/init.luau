const Prefs = require("@s/library/preferences")
const Types = require("@s/types")
const State = require("@s/state")

const Services = require("@s/services")
const CoreGui = Services.CoreGui
const UserInputService = Services.UserInputService
const WaitWhile = Services.WaitWhile

const Listeners = require("@s/core/listeners")
const Tasks = require("@s/core/tasks")
const Hooks = require("@s/listeners/state").List
const CloseWebsocket = require("@s/integrations/websocket").Close

const Utils = require("@s/library/utils")
const AddCorner = Utils.AddCorner

const CreateBarButton = require("@s/library/elements/button_bar")
const CreateNotification = require("@s/library/features/notification")
const CreateConsole = require("@s/library/features/console")
const Highlight = require("@s/library/features/search/highlight")
const CreateSearch = require("@s/library/features/search")
const CreateMobileToggle = require("@s/library/features/mobile_toggle")

const CreateShell = require("@s/library/features/shell")
const RenderSchema = require("@s/library/render_schema")

return function(title_text: string): Types.UI
	if _G.atlas then
		_G.atlas:Destroy()

		WaitWhile(function()
			return _G.atlas ~= nil
		end, 3)
	end

	const screen = Instance.new("ScreenGui")
	screen.DisplayOrder = -1
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.ScreenInsets = Enum.ScreenInsets.None
	screen.Parent = if not _G.dev and gethui then gethui() else CoreGui
	_G.atlas = screen

	const tabs: { Types.Tab? } = {}

	export type UIMainFrame = Frame & {
		read Bar: Types.BarInstance,
	}

	const main = Instance.new("Frame") :: UIMainFrame
	main.Active = true
	main.BackgroundColor3 = Utils.TabsBackColor
	main.BackgroundTransparency = 0.02
	Utils.AddBorder(main, Color3.fromHex("3C435F"))
	main.BorderSizePixel = 0
	main.ClipsDescendants = true
	AddCorner(main, 17)
	main.Parent = screen

	const function update_layout_mode(size: Vector2, sidebar: number)
		const new_desktop = size.X - sidebar >= 606 and size.Y >= 350

		if new_desktop ~= State.Desktop then
			State.Desktop = new_desktop

			const selected = State.SelectedTab
			const tab = if selected then tabs[selected.Index] else nil

			if tab then
				tab.SetLayout(new_desktop)
			end
		end
	end

	const shell = CreateShell(main, screen, title_text, update_layout_mode)
	const SetMobileToggle = CreateMobileToggle(screen, main)
	require("@s/library/features/shift_lock")(shell.CameraMode)

	State.Notify = CreateNotification(screen)
	local search: Types.Search?
	const quick = require("@s/library/features/quick_menu")(screen,shell,function()
		if tabs[2] then tabs[2].Select() end
	end,function()
		if search and not search.IsOpen() then search.Toggle() end
	end)

	const console = CreateConsole(screen, main)
	State.Console = console

	-- stylua: ignore
	Listeners.Add("keybinds", UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if input.KeyCode == Enum.KeyCode.Escape and (quick.Close() or quick.Widgets.Finish() or shell.Appearance.Close()) then return end
		if input.KeyCode == Enum.KeyCode.F4 and not processed and not UserInputService:GetFocusedTextBox()
			and not UserInputService:IsKeyDown(Enum.KeyCode.LeftAlt) and not UserInputService:IsKeyDown(Enum.KeyCode.RightAlt) then
			quick.Toggle()
			return
		end
		if input.KeyCode == Enum.KeyCode.F6 and not processed and not UserInputService:GetFocusedTextBox() then
			quick.Close()
			quick.Widgets.Finish()
			if not shell.Appearance.Close() then
				shell.Open()
				shell.Appearance.Toggle()
			end
			return
		end
		if quick.Widgets.Editing() or quick.IsOpen() then return end
		if input.KeyCode == Enum.KeyCode.P then
			if not processed and not UserInputService:GetFocusedTextBox() then
				shell.ToggleMenu()
			end
			return
		end
		if input.KeyCode == Enum.KeyCode.F7 and not UserInputService:GetFocusedTextBox() then
			shell.ToggleMini()
			return
		end
		if input.KeyCode == Enum.KeyCode.F8 and not UserInputService:GetFocusedTextBox() then
			shell.ToggleCursor()
			return
		end
		if input.KeyCode == Enum.KeyCode.Semicolon then
			if UserInputService:GetFocusedTextBox() then
				return
			end

			main.Visible = not main.Visible
			return
		end

		if search then
			if input.KeyCode == Enum.KeyCode.Escape and search.IsOpen() then
				search.Close()
				return
			end

			if (input.KeyCode == Enum.KeyCode.F or input.KeyCode == Enum.KeyCode.K) and (
				UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
				or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
			) then
				const focused = UserInputService:GetFocusedTextBox()
				if not focused or focused == search.TextBox then
					shell.Open()
					search.Toggle()
				end
			end
		end
	end))

	screen.Destroying:Connect(function()
		State.Active = false
		State.Context.Cancelled, State.Context.Cancelled2 = true, true
		pcall(function() require("@s/movement/pathfinding/route_tween").Cancel() end)
		if State.Humanoid then
			pcall(function() State.Humanoid:Move(Vector3.zero, false) end)
		end
		pcall(CloseWebsocket)

		Listeners.DisconnectAll()
		Tasks.CancelAll()

		if _G.dev then
			require("@s/movement/pathfinding/draw_route").Destroy()
		end

		const gyro = State.Gyro
		const root = State.Root

		if gyro then
			gyro:Destroy()
			State.Gyro = nil
		end

		WaitWhile(function()
			return root ~= nil and root.Parent ~= nil and root.AssemblyLinearVelocity.Magnitude > 0.1
		end, 2)

		for hook in Hooks do
			pcall(restorefunction,hook)
		end

		if _G.atlas == screen then
			_G.atlas = nil
		end
	end)

	export type UI = {
		read Screen: ScreenGui,
		read Main: UIMainFrame,
		read TabButtons: ScrollingFrame,
		read Content: Frame,
		read SetSection: (string, boolean) -> (),
		read Navigation: Frame,
		read AttachHUD: (Frame, GuiObject) -> (),
		read OpenSearch: () -> (),
		read Tabs: { Types.Tab? },
		read SetTitle: (string?) -> (),
		read SetMobileToggle: (boolean) -> (),
		read Load: (self: UI, schema: Types.Schema) -> (),
	}

	const Load: index<UI, "Load"> = function(self, schema)
		search = CreateSearch(self)
		shell.Search.Activated:Connect(search.Toggle)
		const search_items = RenderSchema(self, schema)
		require("@s/library/features/intro")(main)
		table.insert(search_items, {
			Title = "Free cursor · F8",
			Path = "Shift Lock",
			Kind = "Button",
			IsAvailable = function()
				return shell.Cursor.Visible
			end,
			NavigateTo = function()
				const home = self.Tabs[2]
				if home then
					home.Select()
				end
				shell.Open()
				Highlight(shell.Cursor)
			end,
		})
		search.SetItems(search_items)
		const console_btn = CreateBarButton(shell.Tabs, "    >_     Console", UDim2.new())
		Prefs.Bind(console_btn, "    >_     Console")
		console_btn.Font = Enum.Font.BuilderSansMedium
		console_btn.TextColor3 = Utils.Muted
		console_btn.TextXAlignment = Enum.TextXAlignment.Left
		console_btn.BackgroundTransparency = 1
		console_btn.ClipsDescendants = true
		console_btn.Size = UDim2.new(1, 0, 0, 26)
		console_btn.Activated:Connect(console.Toggle)
	end

	return {
		Screen = screen,
		Main = main,
		TabButtons = shell.Tabs,
		Content = shell.Content,
		SetSection = shell.SetSection,
		Navigation = shell.Navigation,
		AttachHUD = quick.Widgets.Attach,
		OpenSearch = function()
			if search and not search.IsOpen() then search.Toggle() end
		end,
		Tabs = tabs,

		SetTitle = shell.SetTitle,
		SetMobileToggle = SetMobileToggle,
		Load = Load,
	}
end

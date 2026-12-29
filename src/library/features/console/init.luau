const SetupWindow = require("@s/library/elements/window")
const Prefabs = require("@s/library/features/console/prefabs")
const CreateOutput = require("@s/library/features/console/output")

const Bounds = require("@s/library/elements/bounds")
const GAP = 8

export type Console = {
	read Toggle: (InputObject?, number?) -> (),
	read Log: (...unknown) -> (),
	read Warn: (...unknown) -> (),
	read Error: (...unknown) -> (),
	read Table: (...unknown) -> (),
	read Status: (ignore: boolean?, ...unknown) -> (),
}

return function(parent: ScreenGui, main_window: GuiObject): Console
	const console = Prefabs.CreateConsole()
	const main = console.Main

	const size = Vector2.new(450, main_window.Size.Y.Offset)
	const window = SetupWindow(main, "Universe Console", parent, size, Vector2.new(300, 180))

	const restore=require("@s/library/features/remember")(main,window,parent,"console")
	const output = CreateOutput(console.Box, console.Layout)
	console.CopyButton.Activated:Connect(output.Copy)
	console.ClearButton.Activated:Connect(output.Clear)

	const function Toggle()
		if main.Visible then
			main.Visible = false
		elseif restore() then
			main.Visible=true
		else
			window.SetSize(window.GetExpandedSize().X, main_window.Size.Y.Offset)
			const size = window.GetPhysicalSize()
			const viewport = parent.AbsoluteSize
			const right = main_window.AbsolutePosition.X + main_window.AbsoluteSize.X + GAP
			const x, y = Bounds(right, main_window.AbsolutePosition.Y, size.X, size.Y, viewport.X, viewport.Y, GAP)
			main.Position = UDim2.fromOffset(x, y)
			main.Visible = true
		end
	end

	const Console: Console = {
		Toggle = Toggle,

		Log = output.Log,
		Warn = output.Warn,
		Error = output.Error,
		Table = output.Table,
		Status = output.Status,
	}

	main.Parent = parent
	return Console
end

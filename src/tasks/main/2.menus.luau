const Types = require("@s/types")
const Manager = require("@s/core/manager")
const StateConfig = require("@s/core/config").State
const Field = require("@s/movement/field")
const Quests = require("@s/features/quests")

const State = require("@s/state")
const Context = State.Context

const Services = require("@s/services")
const RunService = Services.RunService
const Player = Services.LocalPlayer

const MemoryMatch = require("@s/features/memory_match")
const MinigameLayer = Player.PlayerGui.ScreenGui.MinigameLayer

const Dialog = Player.PlayerGui.ScreenGui.NPC
const Options = Dialog.OptionFrame

const SecureCall = require("@s/remotes/secure_call")
const Mask = Player.PlayerGui.Camera.Controllers.NPC

const DIALOG_STALL_TIMEOUT = 10
const STALL_COOLDOWN = 15

local next_dialog, next_match = 0, 0

const function DoDialog(): boolean
	local stick=os.clock()<(State.StickDialogUntil or 0)
	local rbc=StateConfig.rbc_enabled and os.clock()<(State.RoboDialogUntil or 0)
	local cancel = not rbc
	local first = rbc
	local last_text = Dialog.TextBox.Text
	local last_options = Options.Visible
	local last_change = os.clock()

	while Dialog.Visible and RunService.Heartbeat:Wait() do
		if Context.Cancelled then
			return false
		end

		const text = Dialog.TextBox.Text
		const options_visible = Options.Visible

		if text ~= last_text or options_visible ~= last_options then
			last_text = text
			last_options = options_visible
			last_change = os.clock()
		elseif os.clock() - last_change >= DIALOG_STALL_TIMEOUT then
			const console = assert(State.Console)
			console.Warn("NPC dialog stalled")
			return false
		end

		if Options.Visible and stick then
            if not StateConfig.stick_bug or not StateConfig.work_stick or os.clock()>=State.StickDialogUntil then return false end
            return require("@s/features/game_panel").Exact(Options,{"use free entry to start the challenge.","use free entry to start the challenge"})
        elseif Options.Visible and rbc then
			if not StateConfig.rbc_enabled or os.clock()>=State.RoboDialogUntil then return false end
			if not require("@s/features/game_panel").Exact(Options,{"start challenge","start robo bear challenge","use 1 robo pass","start robo bear challenge (1 robo pass)"}) then return false end
			State.RoboDialogUntil=0
			return true
		elseif Options.Visible then
			local option = Options.Option1
			local found_cancel = false

			if cancel then
				for _, v in Options:GetChildren() do
					if v:IsA("TextButton") and v.Visible and string.find(v.Text, "Cancel", 1, true) then
						found_cancel = true
						option = v
						break
					end
				end
			elseif first and string.find(option.Text, "Present", 1, true) and Options.Option2.Visible then
				option = Options.Option2
			end

			if not first and not found_cancel then
				const new_option = if Options.Option3.Visible
					then Options.Option3
					elseif Options.Option2.Visible then Options.Option2
					else nil

				if new_option then
					option = new_option
				end
			end

			const conns = getconnections(option.MouseButton1Click)
			for _, conn in conns do
				const fn = conn.Function
				if fn then
					SecureCall(fn, Mask)
				end
			end
		else
			const conns = getconnections(Dialog.ButtonOverlay.MouseButton1Click)
			for _, conn in conns do
				const fn = conn.Function
				if fn then
					SecureCall(fn, Mask)
				end
			end
		end
	end

	return true
end

Manager.Add("menus", function(context)
	--[[ const pos = State.Root.Position
	if
		min
		and max
		and pos.X >= min.X
		and pos.X <= max.X
		and pos.Y >= min.Y
		and pos.Y <= max.Y
		and pos.Z >= min.Z
		and pos.Z <= max.Z
		and antchallenge(context, min, max)
	then
		return true
	end ]]

	if Dialog.Visible then
		if os.clock() >= next_dialog then
			Quests.Reset()
			const ok = DoDialog()

			if Context.Cancelled then
				return false
			end

			task.wait(0.25)
			if not ok then
				next_dialog = os.clock() + STALL_COOLDOWN
			end
		end
	else
		next_dialog = 0
	end

	if MinigameLayer.Visible then
		local has_match = false

		for _, match_game in MinigameLayer:GetChildren() do
			if not match_game:IsA("GuiObject") or not match_game.Visible then
				continue
			end

			const grids = match_game:FindFirstChild("GuiGrid")
			const chances = match_game:FindFirstChild("ChancesFrame")
			const chances_label = if chances then chances:FindFirstChild("CountLabel") else nil

			if
				grids
				and chances_label
				and match_game.Position.Y.Scale ~= 1
				and chances_label:IsA("TextLabel")
				and chances_label.Text ~= "0"
			then
				for _, grid in grids:GetChildren() do
					if grid.Name=="MemoryMatchGuiSlot" or grid:FindFirstChild("MemoryMatchGuiSlot",true) then
						has_match = true

						if os.clock() >= next_match then
							const ok = MemoryMatch()

							if not ok and not Context.Cancelled then
								next_match = os.clock() + 2
								return false
							end

							--in case there are other menus after like quests
							return false
						end
						-- Keep the scheduler on the open board during retry.
						return false
					end
				end
			end
		end

		if not has_match then
			next_match = 0
		end
	end

	return true
end)
Manager.EnabledTasks.menus = true

return {
	Dialog = Dialog,
	DoDialog = DoDialog,
}

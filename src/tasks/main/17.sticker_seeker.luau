const Types = require("@s/types")
const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State

const State = require("@s/state")
const Context = State.Context
const Remotes = require("@s/remotes")
const Services = require("@s/services")
const WaitWhile = Services.WaitWhile
const Player = Services.LocalPlayer
const ReplicatedStorage: any = Services.ReplicatedStorage

const Reach = require("@s/features/reach")
const Tools = require("@s/features/tools")
const Fight = require("@s/features/fight")

const NAME = "Sticker-Seeker"
const CHECK_SECONDS = 5
const RETRY_SECONDS = 300
const REQUIRED_BEES = 20



local next_check = 0

type Phase = "Start" | "Finish" | "Active"

const function get_phase(data: Types.ClientStatCache): Phase
	const QuestModule = (require :: any)(ReplicatedStorage.Quests)
	const progress = QuestModule:Progress(NAME, data)
	if not progress then
		return "Start"
	end
	for _, step in progress do
		if step[2] < step[3] then
			return "Active"
		end
	end
	return "Finish"
end

const Collect = require("@s/features/collect")
const Movement = require("@s/movement")
const Pathing = require("@s/movement/pathfinding")
const CLICK_RANGE = 0.7

local retry = setmetatable({}, {__mode="k"})
type Target = {Pos: Vector3, Exists: () -> boolean}
const function click(part: BasePart): boolean
	const sticker_script = ReplicatedStorage.Stickers.HiddenStickers
	const detector = part:FindFirstChildOfClass("ClickDetector")
	for _, connection in if detector then getconnections(detector.MouseClick) else {} do
		const fn = connection.Function
		if fn then
			Remotes.SecureCall(fn, sticker_script)
		end
	end

	return WaitWhile(function()
		return part.Parent ~= nil and not Context.Cancelled
	end, 3) and part.Parent == nil
end

--- Goes only as far as needed to click it.
const function get_sticker(target: Target, part: BasePart): boolean
	const detector = part:FindFirstChildOfClass("ClickDetector")
	const range = (if detector then detector.MaxActivationDistance else 0) * CLICK_RANGE
	if (State.Root.Position - target.Pos).Magnitude <= range then
		return click(part)
	end
	const stand = Collect.StandFor(target.Pos)
	if not stand or (stand - target.Pos).Magnitude > range then
		if not Reach(target.Pos, "hidden sticker") then
			return false
		end
	elseif (State.Root.Position - target.Pos).Magnitude > range then
		const path =
			Pathing.GetPath(State.Root.Position, stand, StateConfig.cannon, StateConfig.jump_shortcuts)
		for i, point in path or {} do
			if point.Label == "" and (point.Position - target.Pos).Magnitude < range then
				--the rest of the route is not needed
				while path and #path > i do
					table.remove(path)
				end
				break
			end
		end

		const last = if path then path[#path] else nil
		if path and last then
			if not Movement.Move(last.Position, "hidden sticker", path) then
				return false
			end
		elseif not Reach(stand, "hidden sticker") then
			return false
		end
	end

	if Context.Cancelled or (State.Root.Position - target.Pos).Magnitude > range then return false end
	for _ = 1, 2 do
		if not target.Exists() or click(part) then
			return true
		elseif Context.Cancelled then
			return false
		end
	end
	return false
end


local function nearestSticker()
	local folder = workspace:FindFirstChild("HiddenStickers")
	local best, distance = nil, math.huge
	for _, part in if folder then folder:GetChildren() else {} do
		local detector = part:FindFirstChildOfClass("ClickDetector")
		if part:IsA("BasePart") and detector and detector.MaxActivationDistance > 0 and os.clock() >= (retry[part] or 0) then
			local gap = (part.Position-State.Root.Position).Magnitude
			if gap < distance then best, distance = part, gap end
		end
	end
	return best
end

Manager.Add("sticker_seeker", function()
	if os.clock() < next_check then
		return true
	end
	next_check = os.clock() + CHECK_SECONDS

	const data = Remotes.Cache()
	if Fight.InRobo() or State.Bees < REQUIRED_BEES then
		return true
	end

	const phase = get_phase(data)
	if phase == "Active" then
		if not Tools.CanWear(NAME,data) then return true end
		if not Tools.Wear(NAME,data) then next_check = os.clock()+30 return true end
		local part = nearestSticker()
		if not part then return true end
		retry[part] = os.clock()+45
		get_sticker({Pos=part.Position, Exists=function() return part.Parent ~= nil end},part)
		return false
	end

	const machine = workspace.Toys:FindFirstChild("Sticker-Seeker Quest Machine")
	const platform = if machine then machine:FindFirstChild("Platform") else nil
	if not machine or not platform or not platform:IsA("BasePart") then
		return true
	end
	if not Tools.CanWear(NAME, data) then
		next_check = os.clock() + RETRY_SECONDS
		assert(State.Console).Warn("Buy the Sticker-Seeker first to do its quests")
		return true
	end

	assert(State.Console).Status(nil, if phase == "Start" then "Starting" else "Claiming", "the Sticker-Seeker quest")
	--the machine only works with the tool in hand
	if not Tools.Wear(NAME, data) or not Reach(platform.Position, "Sticker-Seeker Quest Machine") then
		if not Context.Cancelled then
			next_check = os.clock() + RETRY_SECONDS
		end
		return false
	end

	Remotes.Button("Toys", nil, Player, machine)
	const changed = WaitWhile(function()
		return not Context.Cancelled and get_phase(Remotes.Cache()) == phase
	end, 6)

	if changed and not Context.Cancelled then
		assert(State.Console).Log(if phase == "Start" then "Started" else "Claimed", "the Sticker-Seeker quest")
		next_check = 0
	elseif not Context.Cancelled then
		next_check = os.clock() + RETRY_SECONDS
	end
	return false
end, nil, { "Passive" })

const function refresh()
	next_check = 0
	const enabled = StateConfig.quest_enabled and StateConfig.quest_stickerseeker
	Manager.Cancel("sticker_seeker", enabled, State.Task1, "Cancelled", true)
end

refresh()
Config.Subscribe("quest_enabled", refresh)
Config.Subscribe("quest_stickerseeker", refresh)
return nil

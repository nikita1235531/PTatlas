const Types = require("@s/types")
const Sprouts = require("@s/listeners/state").Items.Sprout

const State = require("@s/state")
const Context = State.Context
const StateConfig = require("@s/core/config").State

const Remotes = require("@s/remotes")
const Movement = require("@s/movement")
const Field = require("@s/movement/field")
const Farm = require("@s/tasks").Farm

const Services = require("@s/services")
const Player = Services.LocalPlayer
const Lighting = Services.Lighting
const Heartbeat = Services.RunService.Heartbeat
const WaitWhile = Services.WaitWhile

export type Toy = {
	Instance: Instance,
	Position: Vector3,
}

const toy_cooldowns: { [string]: number } = {}
const toy_playtime_cooldowns: { [string]: number } = {}

const bee_reqs: { [string]: number? } = {
	Samovar = 10,
	["Snow Machine"] = 10,
	["Treat Dispenser"] = 10,
	["Memory Match"] = 10,

	["Sprout Summoner"] = 15,
	["Mythic Meteor Shower"] = 15,
	["Mega Memory Match"] = 15,
	["Beesmas Feast"] = 15,
	["Strawberry Dispenser"] = 15,
	["Honeyday Candles"] = 15,

	["Glue Dispenser"] = 20,
	["Free Ant Pass Dispenser"] = 20,

	["Sticker Printer"] = 25,
	["Onett's Lid Art"] = 30,
	["Night Memory Match"] = 30,
	["Free Robo Pass Dispenser"] = 30,

	["Extreme Memory Match"] = 35,
	["Coconut Dispenser"] = 35,
}

const toy_loot: { [string]: boolean? } = {
	["Honey Wreath"] = true,
	["Beesmas Feast"] = true,
	["Honeyday Candles"] = true,
	Samovar = true,
	["Onett's Lid Art"] = true,
}

const function nightOpen(): boolean
	return Lighting.ClockTime >= 19 or Lighting.ClockTime <= 5
end

const function checks(name: string, data: Types.ClientStatCache): boolean
	const bee_req = bee_reqs[name]
	if bee_req and State.Bees < bee_req then
		return false
	elseif name == "Coconut Dispenser" and Remotes.IsMobReady("CoconutCrab") then
		return false
	elseif
		name == "Night Memory Match"
		and not nightOpen()
	then
		return false
	elseif
		(name == "Mythic Meteor Shower" or name == "Free Royal Jelly Dispenser" or name == "Gummy Beacon")
		and not StateConfig.cannon
	then
		return false
	end

	local gate_name: string?
	if name == "Strawberry Dispenser" or name == "Honeyday Candles" then
		gate_name = "Red HQ"
	elseif name == "Blueberry Dispenser" then
		gate_name = "Blue HQ"
	end
	if gate_name and not Remotes.IsGateOpen(gate_name, data) then
		return false
	end

	return true
end

const function get_printer_egg(data: Types.ClientStatCache): string?
	for egg in StateConfig.printer_eggs do
		const key = egg:gsub(" Egg", ""):gsub(" ", "")
		const amount = data.Eggs[key] or 0

		if require("@s/features/economy").Egg(StateConfig,egg,amount) then
			return egg
		end
	end
	return nil
end

const function GetCooldown(name: string, toy: Instance, data: Types.ClientStatCache, travelling: boolean?): number
	if name == "Honey Wreath" and not Remotes.MeetsRequirements(toy,data) then return 30 end
	if not checks(name, data) or name == "Glue Dispenser" and (data.Eggs.Gumdrops or 0) <= 0 then
		return 30
	end

	const now = workspace:GetServerTimeNow()
	if name == "Sticker Printer" then
		const last = data.SystemTimes.StickerPrinter
		if last and now - last < 3600 then
			return 3600 - (now - last)
		end

		if not get_printer_egg(data) then
			return 30
		end
	else
		local cooldown = toy_cooldowns[name]
		local playtime_cooldown = if not cooldown then toy_playtime_cooldowns[name] else nil

		if not cooldown and not playtime_cooldown then
			const cooldown2 = toy:FindFirstChild("Cooldown")
			const playtime_cooldown2 = if not cooldown then toy:FindFirstChild("PlaytimeCooldown") else nil

			if cooldown2 and cooldown2:IsA("NumberValue") then
				const val = cooldown2.Value
				cooldown = val
				toy_cooldowns[name] = val
			elseif playtime_cooldown2 and playtime_cooldown2:IsA("NumberValue") then
				const val = playtime_cooldown2.Value
				playtime_cooldown = val
				toy_playtime_cooldowns[name] = val
			elseif name == "Night Memory Match" and Remotes.MemoryMatchGameTypes and Remotes.MemoryMatchGameTypes.Night then
				-- The pad may stream in before its Cooldown value. Check the game definition.
				cooldown = Remotes.MemoryMatchGameTypes.Night.Cooldown
				if type(cooldown)~="number" or cooldown<=0 then return 2 end
			else
				return 300
			end
		end

		if not cooldown and not playtime_cooldown then
			return 300
		end

		const last = data.ToyTimes and data.ToyTimes[name]
		if cooldown and last and math.floor(now) - last < cooldown then
			return cooldown - (math.floor(now) - last)
		end

		if playtime_cooldown then
			const playtime = Remotes.StatTools.GetTotalPlaytime(data, true)
			if not playtime then
				return 30
			end

			const playtimes = data.ToyPlaytimes
			const elapsed = playtime - (playtimes and playtimes[name] or 0)

			if elapsed < playtime_cooldown then
				return playtime_cooldown - elapsed
			end
		end
	end

	-- ButtonText may not be available until the player reaches the platform.
	if travelling and name == "Night Memory Match" then return 0 end
	const text, color = Remotes.Button("Toys", true, Player, toy)
	return if text and color ~= "Red" then 0 else 30
end

const function collect_loot(name: string): boolean
	-- stylua: ignore
	const field = if name == "Snow Machine" then "Blue Flower Field"
		elseif name == "Honeystorm" then "Clover Field"
		else nil

	if field then
		Field.Set(field)
	end

	const options: Types.Context = {
		Loot = true,
		Loot2 = name ~= "Snow Machine",
		IgnoreMask = true,
		IgnoreMats = true,
		IgnoreConvert = true,
		IgnoreSprinklers = true,
		IgnoreStatus = true,
	}

	if not field then
		options.Origin = State.Root.Position
		options.Range = 25

		options.IgnoreField = true
		options.IgnoreFlower = true
		options.IgnorePrio = true
		options.IgnoreHeight = name ~= "Onett's Lid Art"
	end

	--todo snowflake priority.sprout["6087969886"] = true

	const old = table.clone(Context)
	const end_time = os.clock() + (if field then 35 else 5)

	while not Context.Cancelled and State.Active and StateConfig.autofarm and os.clock() < end_time do
		Farm(options)
		Heartbeat:Wait()
	end

	if Context.Cancelled then
		return false
	end

	table.clear(Context)

	for key, value in old do
		Context[key] = value
	end

	return true
end

const function wait_for_loot(name: string)
	const started = tick()
	local scene

	WaitWhile(function()
		const scenes = debug.getupvalue(Remotes.CameraCutScenes, 3)
		const active = if type(scenes) == "table" then scenes[1] else nil

		if active and not active.Completed and active.StartTick >= started - 1 then
			if name ~= "Beesmas Feast" or active.ShowDur == 0.41 then
				scene = active
				return false
			end
		end

		return not Context.Cancelled
	end, if name == "Beesmas Feast" then 10 else 5)

	if scene then
		WaitWhile(function()
			return not Context.Cancelled and not scene.Completed
		end, 5)
	end
end

const function matchVisible(): boolean
	const layer = Player.PlayerGui.ScreenGui.MinigameLayer
	if layer.Visible then
		for _, gui in layer:GetChildren() do
			if gui:IsA("GuiObject") and gui.Visible and gui:FindFirstChild("GuiGrid") and gui:FindFirstChild("ChancesFrame") then
				return true
			end
		end
	end
	return false
end

-- Resume a cancelled pickup pass before checking the toy cooldown. Never
-- press the button again just to recover the remaining drops.
local stockingJob
local function resumeStockings()
	local job = stockingJob
	if not job then return true end
	if not StateConfig.stockings or not StateConfig.toys_enabled or os.clock()-job.sent>=32 then
		stockingJob = nil
		return true
	end
	local done = require("@s/features/planter_loot").Drops(Context,"stockings",job.pos,job.sent,job)
	if done then stockingJob = nil end
	return done
end

const function DoToy(name: string, toy: Toy, waypoints: Types.Path?): (boolean, boolean?)
	const console = assert(State.Console)
	console.Status(true, "Doing", name)

	if name == "Honey Wreath" then
		if not StateConfig.honey_wreath or GetCooldown(name,toy.Instance,Remotes.Cache())>0 then return true end
		if StateConfig.convert_honey_mask_wreath and not State.Character:FindFirstChild("Honey Mask") then
			if not require("@s/features/equipment").Equip("Honey Mask") then return false end
		end
		if Context.Cancelled or not StateConfig.autofarm or not StateConfig.honey_wreath then return false end
	end
	local destination = toy.Position
	if name == "Night Memory Match" and StateConfig.route_tween then
		local pad = toy.Instance:FindFirstChild("Platform")
		if not pad or not pad:IsA("BasePart") then return false end
		destination = pad.Position + Vector3.yAxis * (pad.Size.Y / 2 + 0.25)
	end
	if not Movement.Move(destination, name, waypoints, true) then
		return false
	end

	if name == "Night Memory Match" then
		if Context.Cancelled or not StateConfig.autofarm or not StateConfig.memorymatch_night
			or not StateConfig.toys_enabled or not nightOpen() then return false end
		if (State.Root.Position - destination).Magnitude > 9 then return false end
	end
	const data = Remotes.Cache()
	const instance = toy.Instance

	if name=="Honey Wreath" and (Context.Cancelled or not StateConfig.autofarm or not StateConfig.honey_wreath) then return false end
	if name=="Night Memory Match" then
		-- Landing and button readiness can be several replication frames apart.
		local available=false
		WaitWhile(function()
			if Context.Cancelled or Context.Cancelled2 or not StateConfig.autofarm or not nightOpen() then return false end
			available=GetCooldown(name,instance,Remotes.Cache())<=0
			return not available
		end,2)
		if not available or not StateConfig.toys_enabled or not StateConfig.memorymatch_night
			or (State.Root.Position-destination).Magnitude>9 then return false end
	elseif GetCooldown(name, instance, data)>0 then
		return true
	end

	if name == "Sticker Printer" then
		const egg = get_printer_egg(data)
		const animator = Remotes.StickerPrinterAnimator

		if egg and not animator.IsAnimating then
			console.Status(nil, "Doing", name, `({egg})`)
			Remotes.Event.StickerPrinterActivate(egg)

			WaitWhile(function()
				return not Context.Cancelled and not animator.IsAnimating
			end, 5)
		end

		return not Context.Cancelled
	end

	const sprouts = name == "Sprout Summoner" and StateConfig.sprouts_enabled
	const sprouts_before: { [Instance]: boolean } = {}

	if sprouts then
		for sprout in Sprouts do
			sprouts_before[sprout] = true
		end
	end

	console.Status(nil, "Doing", name)
	const sent=os.clock()
	Remotes.Button("Toys", false, Player, instance)

	if name=="Stockings" then
		stockingJob={kind="stockings",pos=toy.Position,sent=sent,started=os.clock(),attempts={},retry={}}
	end
	local matchOpened = false
	const activated = WaitWhile(function()
		if Context.Cancelled then
			return false
		end

		if name == "Night Memory Match" and matchVisible() then
			matchOpened = true
			return false
		end
		const _, color = Remotes.Button("Toys", true, Player, instance)
		return color ~= "Red"
	end, 5)

	if Context.Cancelled then
		return false
	end

	if name == "Night Memory Match" then
		-- Hand control to menus without counting a successful launch as a failed route.
		if activated and not matchOpened then
			WaitWhile(function()
				return not Context.Cancelled and not matchVisible()
			end, 2)
		end
		return false, not Context.Cancelled and (matchOpened or matchVisible())
	end

	if name=="Stockings" then
		-- The reward may have spawned even when the button color did not replicate.
		local done=resumeStockings()
		return done and (activated or GetCooldown(name,instance,Remotes.Cache())>0)
	end
	if not activated then
		if name == "Glue Dispenser" or name == "Honey Wreath" then return false end
		--todo add a cooldown for individual toys
		return true
	end

	if name=="Honey Wreath" then
		return require("@s/features/planter_loot").Drops(Context,"wreath",toy.Position,sent)
	end
	if toy_loot[name] then
		wait_for_loot(name)
		return not Context.Cancelled and collect_loot(name)
	elseif name == "Snow Machine" or name == "Honeystorm" then
		return collect_loot(name)
	elseif name:find("Memory Match", 1, true) then
		WaitWhile(function()
			return not Context.Cancelled
		end, 2)

		-- menus task will handle it
		return false
	elseif sprouts then
		const activated2 = WaitWhile(function()
			if Context.Cancelled then
				return false
			end

			for sprout in Sprouts do
				if not sprouts_before[sprout] then
					return false
				end
			end

			return true
		end, 2)

		return activated2 and not Context.Cancelled
	end
	--[[ if name == "Free Robo Pass Dispenser" then
		configs.rbcstart()
	elseif name == "Free Ant Pass Dispenser" then
		configs.antchallenge()
	end ]]

	return true
end

local retryWreath=0
local function fieldWreath(percent: number): boolean
	if os.clock()<retryWreath or not StateConfig.autofarm or not StateConfig.toys_enabled or not StateConfig.honey_wreath
		or Context.Cancelled or Context.Cancelled2 or Context.Loot or Context.Puff
		or not State.FieldName or Field.Find(State.Root.Position)~=State.FieldName then return false end
	local name="Honey Wreath"
	local toy=workspace.Toys:FindFirstChild(name)
	local platform=toy and toy:FindFirstChild("Platform")
	if not platform or not platform:IsA("BasePart") or GetCooldown(name,toy,Remotes.Cache())>0 then
		retryWreath=os.clock()+2
		return false
	end
	-- Keep farming past a lower conversion threshold until the bag is full.
	if percent<100 then return true end
	local done=DoToy(name,{Instance=toy,Position=platform.Position})
	retryWreath=os.clock()+(if done then 5 else 30)
	return true
end

return {
	ResumeStockings = resumeStockings,
	NightOpen = nightOpen,
	FieldWreath = fieldWreath,
	DoToy = DoToy,
	GetCooldown = GetCooldown,
}

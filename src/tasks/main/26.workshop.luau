local Config = require("@s/core/config")
local cfg = Config.State
local Manager = require("@s/core/manager")
local State = require("@s/state")
local R = require("@s/remotes")
local player = require("@s/services").LocalPlayer
local Move = require("@s/movement").Move
local Shop = require("@s/movement/shops")
local H = require("@s/features/hive")
local B = require("@s/features/blender")
local Gear = require("@s/features/beequips")
local W = require("@s/features/workshop")
local Runes = require("@s/features/runes")
local Gui = require("@s/features/game_panel")
local Toys = require("@s/features/toys")
local Text = require("@s/library/preferences").Text
local RS = game:GetService("ReplicatedStorage")
local Progress = require("@s/features/progression")
local jobs = {}
local due = {}
local function show(key, message)
	local fn = Config.GetUpdateEvent(key .. "_status")
	if fn then
		fn(Text(message))
	end
end
local function set(key, value, message)
	jobs[key] = value
	due[key] = 0
	show(key, message or (if value then "Queued" else "Stopped"))
end
Config.OnChange("profile_changing", function()
	local previous = jobs
	jobs = {}
	for key in previous do
		due[key] = 0
		show(key, "Stopped")
	end
end)
local function button(id, fn)
	Config.OnChange(id, function(_, _, loaded)
		if not loaded then
			fn()
		end
	end)
end
for _, key in { "blend", "work", "roll", "gear", "stack", "shop" } do
	button(key .. "_stop", function()
		set(key, nil)
	end)
end
button("blend_run", function()
	local list = W.Queue(cfg)
	if #list == 0 then
		set("blend", nil, "Select recipe")
		return
	end
	if jobs.blend then
		return
	end
	if R.Cache().BlenderState then
		set("blend", nil, "Blender occupied")
		return
	end
	set("blend", list)
end)
button("work_run", function()
	local job =
		{ mode = cfg.work_mode, x = cfg.work_col, y = cfg.work_row, level = cfg.work_level, left = cfg.work_limit }
	if job.mode == "Royal Jelly" then
		for _, bee in require(RS.AutoJellyTools).GetTargetableBeeTypes() do
			if bee.Name:lower() == cfg.work_target:lower():gsub(" bee$", "") then
				job.target = bee.Name
				break
			end
		end
		if not job.target then
			set("work", nil, "Check target bee")
			return
		end
	end
	local cache = R.Cache()
	local cell = cache and cache.Honeycomb and H.Get(cache, job.x, job.y)
	if not cell then
		set("work", nil, "Empty cell")
		return
	end
	job.expected = cell.Bee.Type
	set("work", job)
end)
button("roll_run", function()
	set("roll", { name = cfg.work_generator, left = cfg.work_rolls })
end)
button("shard_once", function()
	set("rune", { field = cfg.work_field })
end)
button("shop_once", function()
	if not cfg.dapper or not next(cfg.shop_targets) then
		set("shop", nil, "Check offers and switch")
		return
	end
	set(
		"shop",
		{ remaining = cfg.shop_limit, allowed = table.clone(cfg.shop_targets), slots = cfg.dapper_slots, used = {} }
	)
end)
button("stack_once", function()
	if not cfg.stacker then
		set("stack", nil, "Enable Sticker Stacker")
		return
	end
	set(
		"stack",
		{
			remaining = cfg.stack_limit,
			tickets = cfg.stacker_tickets,
			allowed = table.clone(cfg.stacker_stickers or {}),
		}
	)
end)
button("promo_run", function()
	local list = {}
	for code in cfg.promo_list:gmatch("[^,%s]+") do
		if not table.find(list, code) and #list < 30 then
			table.insert(list, code)
		end
	end
	set("promo", if #list > 0 then list else nil)
end)
button("gear_run", function()
	local budget = tonumber(cfg.progress_budget)
	if not budget or budget <= 0 or budget >= math.huge or budget ~= budget then
		set("gear", nil, "Check honey budget")
		return
	end
	set("gear", { allowed = table.clone(cfg.progress_gear), left = budget })
end)
local function platform(name)
	local toy = workspace.Toys:FindFirstChild(name)
	local p = toy and toy:FindFirstChild("Platform")
	return p and p.Position, toy
end
local function alive()
	return State.Active
		and cfg.autofarm
		and not State.Context.Cancelled
		and not State.Context.Cancelled2
		and State.Humanoid
		and State.Humanoid.Health > 0
		and State.Root
		and State.Root.Parent
		and not R.InRoboRound()
end
local function reach(pos, name, key, job)
	if not pos or not alive() then
		return false
	end
	local root = State.Root
	if (root.Position - pos).Magnitude > 8 and not Move(pos, name) then
		return false
	end
	return alive() and State.Root == root and (root.Position - pos).Magnitude <= 12 and jobs[key] == job
end
local run = {}
function run.work(job, data)
	if not data.Honeycomb or H.InChallenge(data) then
		return true
	end
	local pos = player.SpawnPos.Value.Position
	if not reach(pos, "Hive", "work", job) then
		return
	end
	data = R.Cache()
	local cell = H.Get(data, job.x, job.y)
	if not cell or cell.Bee.Type ~= job.expected then
		set("work", nil, "Cell changed")
		return
	end
	if job.mode == "Gifted Basic" then
		for _, c in H.Cells(data) do
			if c.Bee.Type == "Basic" and H.IsGifted(c.Bee) then
				set("work", nil, "Target reached")
				return
			end
		end
	end
	local bee = cell.Bee
	local item, why = W.Feed(job, bee, H.RarityOf(bee.Type), H.IsGifted(bee), H.WearsBeequip(bee))
	if not item then
		set("work", nil, why)
		return
	end
	if (item == "RoyalJelly" or item == "Basic") and H.GameRollsAlone(data) then
		set("work", nil, "Disable game Auto-Jelly")
		return
	end
	local n = 1
	if item == "Treat" then
		n = H.ToLevelUp(cell, item)
	end
	if item == "Bitterberry" then
		local _, _, info = R.Event.GetBondToLevel(job.x, job.y, item)
		if type(info) ~= "table" then
			set("work", nil, "Check radiation")
			return
		end
		if not info.Radioactive then
			if job.neon then
				set("work", nil, "Check radiation")
				return
			end
			item = "Neonberry"
			job.neon = true
		else
			n = 10
		end
	end
	n = math.min(n, job.left, W.Available(cfg, R.Cache().Eggs, item))
	if n < 1 then
		set("work", nil, "Reserve reached")
		return
	end
	if not alive() or jobs.work ~= job or H.InChallenge(R.Cache()) then
		return
	end
	local fresh = R.Cache()
	local current = fresh.Honeycomb and H.Get(fresh, job.x, job.y)
	if not current or current.Bee ~= bee or current.Bee.Type ~= job.expected then
		set("work", nil, "Cell changed")
		return
	end
	job.left -= n
	local ok = H.Use(cell, item, n, item == "Bitterberry")
	if jobs.work ~= job then
		return
	end
	local after = H.Get(R.Cache(), job.x, job.y)
	if not ok or not after then
		set("work", nil, "Check hive")
		return
	end
	job.expected = after.Bee.Type
	show("work", job.expected .. " · " .. job.left)
	if job.left == 0 then
		set("work", nil, "Limit reached")
	end
end
function run.blend(job, data)
	if
		data.BlenderState
		and (
			not job.active
			or data.BlenderState.Recipe ~= job.active.Recipe
			or data.BlenderState.Count ~= job.active.Count
			or data.BlenderState.StartTime ~= job.active.StartTime
		)
	then
		set("blend", nil, "Blender occupied")
		return
	end
	if B.IsBusy(data) then
		show("blend", "Blending")
		return true
	end
	if not reach(platform("Blender"), "Blender", "blend", job) then
		return
	end
	data = R.Cache()
	if data.BlenderState then
		if
			not job.active
			or data.BlenderState.Recipe ~= job.active.Recipe
			or data.BlenderState.Count ~= job.active.Count
			or data.BlenderState.StartTime ~= job.active.StartTime
			or not B.IsDone(data)
		then
			return
		end
		if not alive() or jobs.blend ~= job then
			return
		end
		local old = data.BlenderState
		if R.Event.BlenderCommand("StopOrder") == false then
			set("blend", nil, "Check Blender")
			return
		end
		if data.BlenderState == old then
			data.BlenderState = nil
		end
		if jobs.blend == job and #job == 0 then
			set("blend", nil, "Collected")
		end
		return
	end
	local order = job[1]
	if not order then
		set("blend", nil, "Done")
		return
	end
	local recipe = require(RS.BlenderRecipes).Get(order.Recipe)
	if
		not recipe
		or B.CanMake(order.Recipe, data, cfg.supply_reserve) < order.Count
		or not W.CanCraft(cfg, data.Eggs, recipe.Ingredients, order.Count)
	then
		set("blend", nil, "Check ingredients and reserves")
		return
	end
	if not alive() or jobs.blend ~= job or R.Cache().BlenderState then
		return
	end
	table.remove(job, 1)
	local placed = R.Event.BlenderCommand("PlaceOrder", order)
	if
		type(placed) ~= "table"
		or placed.Recipe ~= order.Recipe
		or placed.Count ~= order.Count
		or type(placed.StartTime) ~= "number"
	then
		set("blend", nil, "Check Blender")
		return
	end
	job.active = table.clone(placed)
	data.BlenderState = placed
	show("blend", order.Recipe .. " ×" .. order.Count)
end
function run.shop(job, data)
	if not cfg.dapper or not R.IsGateOpen("Dapper Shop", data) then
		set("shop", nil, "Shop unavailable")
		return
	end
	local function offer()
		local allowed = {}
		for name, on in job.allowed do
			if on and cfg.shop_targets[name] then
				allowed[name] = true
			end
		end
		return Gear.FindOffer(allowed, math.min(job.slots, cfg.dapper_slots), job.used)
	end
	local bundle, name = offer()
	if not bundle then
		show("shop", "Check offers and switch")
		return true
	end
	if not reach(Shop.DapperBeequipShop, "Dapper Bear Shop", "shop", job) then
		return
	end
	local fresh, kind = offer()
	if not cfg.dapper or fresh ~= bundle or kind ~= name then
		set("shop", nil, "Offer changed")
		return
	end
	if jobs.shop ~= job or not alive() then
		return
	end
	job.used[bundle] = true
	job.remaining -= 1
	local bought = R.Event.ItemPackageEvent("Purchase", { Category = "Bundle", Type = bundle })
	if jobs.shop ~= job then
		return
	end
	if not bought or job.remaining <= 0 then
		jobs.shop = nil
	end
	show("shop", if bought then name .. " · " .. job.remaining else "Purchase failed")
end
function run.stack(job, data)
	local api = require(RS.StickerStack)
	if not cfg.stacker then
		set("stack", nil)
		return
	end
	if not api.IsOffCooldown(data) then
		show("stack", "Check cooldown")
		return true
	end
	if not reach(platform("Sticker Stack"), "Sticker Stack", "stack", job) then
		return
	end
	data = R.Cache()
	local function activate(item, name)
		if jobs.stack ~= job or not alive() or not cfg.stacker then
			return
		end
		job.remaining -= 1
		if job.remaining <= 0 then
			jobs.stack = nil
		end
		R.Event.StickerStackActivate(item)
		show("stack", name .. " · " .. job.remaining)
	end
	if not cfg.stacker or not api.IsOffCooldown(data) then
		show("stack", "Check cooldown")
		return
	end
	for _, file in api.GetDonatableStickerFiles(data) do
		local def = file:GetTypeDef()
		if
			def.CosmeticType == "Sticker"
			and job.allowed[def.Name]
			and cfg.stacker_stickers[def.Name]
			and not file:IsPlaced()
		then
			activate(file, def.Name)
			return
		end
	end
	if job.tickets and cfg.stacker_tickets and W.Available(cfg, data.Eggs, "Ticket") >= api.BOOST_TICKET_COST then
		activate("Tickets", "Tickets")
	else
		set("stack", nil, "No eligible sticker")
	end
end
function run.gear(job, data)
	local item = Progress.Find(data, job.allowed)
	if not item then
		set("gear", nil, "Done")
		return
	end
	local name, shop, kind = table.unpack(item)
	local package = { Category = kind, Type = name, Amount = 1 }
	local api = require(RS.ItemPackages)
	local function price()
		local current = R.Cache()
		if not cfg.progress_gear[name] or Progress.Owns(current, name) then
			return
		end
		local cost = api.GetCost(package, current)
		local req = api.PurchaseRequirements(package, current) or {}
		if
			Progress.Affordable(cost, player.CoreStats.Honey.Value, job.left, req)
			and (#req == 0 or R.StatTools.CheckReqs(current, req))
		then
			return cost.Amount
		end
	end
	if not price() then
		set("gear", nil, "Check price or requirements")
		return
	end
	if not reach(Shop[shop], name, "gear", job) then
		return
	end
	local amount = price()
	if not amount or not alive() or jobs.gear ~= job then
		return
	end
	job.left -= amount
	if not R.Event.ItemPackageEvent("Purchase", package) then
		set("gear", nil, "Purchase failed")
		return
	end
	task.wait(1.5)
	if jobs.gear ~= job then
		return
	end
	if not Progress.Owns(R.Cache(), name) then
		set("gear", nil, "Check inventory")
		return
	end
	show("gear", name .. " · " .. job.left)
end
function run.promo(job)
	local code = table.remove(job, 1)
	if #job == 0 then
		jobs.promo = nil
	end
	R.Event.PromoCodeEvent(code)
	show("promo", code .. " · " .. #job)
end
local function ready(name, toy)
	local busy = toy:FindFirstChild("Busy")
	return not (busy and busy.Value) and Toys.GetCooldown(name, toy, R.Cache()) <= 0
end
function run.roll(job, data)
	local name = job.name .. " Amulet Generator"
	local pos, toy = platform(name)
	if not pos or not toy:FindFirstChild("CostAmount") then
		set("roll", nil, "Generator unavailable")
		return
	end
	if not ready(name, toy) then
		show("roll", "Check cooldown")
		return true
	end
	if not reach(pos, name, "roll", job) or not ready(name, toy) then
		return
	end
	data = R.Cache()
	local cost = toy.CostAmount.Value
	if job.name == "Moon" then
		if W.Available(cfg, data.Eggs, "MoonCharm") < cost then
			set("roll", nil, "Reserve reached")
			return
		end
	elseif
		player.CoreStats.Honey.Value < cost
		or not toy:FindFirstChild("GiftedReq")
		or not R.StatTools.CheckReqs(data, { { Type = "Discover Gifted Types", Amount = toy.GiftedReq.Value } })
	then
		set("roll", nil, "Check honey and gifted types")
		return
	end
	if jobs.roll ~= job or not alive() then
		return
	end
	job.left -= 1
	if job.left == 0 then
		jobs.roll = nil
	end
	R.Button("Toys", false, player, toy)
	show("roll", name .. " · " .. job.left)
end
function run.rune(job, data)
	local zone = workspace.FlowerZones:FindFirstChild(job.field)
	if not zone or Runes.GetAnomaly(job.field) or W.Available(cfg, data.Eggs, "RuneShards") < 1 then
		set("rune", nil, "Check field and reserves")
		return
	end
	if not reach(zone.Position, job.field, "rune", job) then
		return
	end
	jobs.rune = nil
	if not Runes.GetAnomaly(job.field) and W.Available(cfg, R.Cache().Eggs, "RuneShards") > 0 then
		R.Event.PlayerActivesCommand({ Name = "Rune Shards" })
		show("rune", "Confirm in game")
	end
end
local function eligible(r)
	return cfg.work_runes
		and (cfg.work_fields or {})[r.Field]
		and r.Usable
		and not Runes.GetAnomaly(r.Field)
		and (r.Fits and r.Left <= 0 or not r.Fits and cfg.work_shape and r.ChangeLeft == 0)
end
local retry = {}
function run.auto()
	for _, r in Runes.List() do
		if eligible(r) and os.clock() >= (retry[r.ID] or 0) then
			retry[r.ID] = os.clock() + 60
			if reach(r.CFrame.Position, r.Field, "auto", nil) then
				for _, fresh in Runes.List() do
					if fresh.ID == r.ID and eligible(fresh) then
						Runes.Press(fresh)
						show("rune", r.Field)
						break
					end
				end
			end
			return
		end
	end
	return true
end
function run.snow()
	local pos, toy = platform("Snowbear")
	if not pos or not ready("Snowbear", toy) then
		return true
	end
	if reach(pos, "Snowbear", "snow", nil) and cfg.work_snow and cfg.snowbear and ready("Snowbear", toy) then
		R.Button("Toys", false, player, toy)
	end
end
function run.stick()
	local items = require("@s/listeners/state").Items
	local npc = R.NPCData["Stick Bug"]
	local model = npc and npc.Model
	local pad = model and model:FindFirstChild("Platform")
	local dialog = require("@s/tasks/main/2.menus").Dialog
	local function free()
		return cfg.work_stick
			and cfg.stick_bug
			and not next(items.StickBug)
			and not dialog.Visible
			and R.StatTools.CheckReqs(R.Cache(), {
				{ Type = "Have Flags", Flags = { "StickBugTranslated" } },
				{ Type = "System Cooldown", Tag = "StickBugFreeEntry", Length = 129600 },
			})
	end
	if not pad or not free() then
		return true
	end
	if reach(pad.Position, "Stick Bug", "stick", nil) and free() then
		State.StickDialogUntil = os.clock() + 15
		R.Button("NPCs", nil, player, model)
	end
end
local intervals = { work = 1, gear = 8, blend = 10, roll = 15, promo = 3, auto = 10, snow = 60, stick = 90 }
local nextCheck = 0
Manager.Add("workshop", function()
	local now = os.clock()
	if now < nextCheck then
		return true
	end
	nextCheck = now + 0.5
	if
		not next(jobs)
		and not cfg.work_runes
		and not (cfg.work_snow and cfg.snowbear)
		and not (cfg.work_stick and cfg.stick_bug)
	then
		return true
	end
	if not alive() or Gui.Find({ "AmuletPrompt", "AmuletGui", "AmuletFrame", "QuestionBox" }) then
		return true
	end
	for _, key in { "work", "blend", "shop", "stack", "roll", "rune", "promo", "gear", "auto", "snow", "stick" } do
		local job = jobs[key]
		if
			now >= (due[key] or 0)
			and (
				job
				or key == "auto" and cfg.work_runes
				or key == "stick" and cfg.work_stick and cfg.stick_bug
				or key == "snow" and cfg.work_snow and cfg.snowbear
			)
		then
			due[key] = now + (intervals[key] or 30)
			local ok, result = pcall(run[key], job, R.Cache())
			if not ok then
				if job and jobs[key] == job then
					set(key, nil, "Check Diagnostics")
				end
				require("@s/core/diagnostics").Record("Workshop " .. key, result)
				due[key] = now + 60
			end
			if result ~= true then
				return false
			end
		end
	end
	return true
end)
Manager.EnabledTasks.workshop = true
return true

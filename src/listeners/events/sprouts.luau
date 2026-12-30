const State = require("@s/state")
const Context = State.Context

const StateConfig = require("@s/core/config").State
const Listeners = require("@s/core/listeners")
const FindField = require("@s/movement/field").Find

const Manager = require("@s/core/manager")
const EnabledTasks = Manager.EnabledTasks

const Items = require("@s/listeners/state").Items
const Sprouts = Items.Sprout

const rarities = {
	["Sage green"] = 1, -- Basic
	["Light grey metallic"] = 2, -- Rare
	["Medium blue"] = 3, -- Moon
	Alder = 4, -- Gummy

	-- "CGA brown" = Epic
	-- "Electric blue" = Legendary
	-- "Bright green" = Festive
}

export type SproutRarities = "Basic" | "Rare" | "Moon" | "Gummy" | "Epic+"
const rarities_name: { [number]: SproutRarities } = {
	"Basic",
	"Rare",
	"Moon",
	"Gummy",
	"Epic+",
}

const function added(instance: Instance)
	if instance.Name ~= "Sprout" or not instance:IsA("MeshPart") then
		return
	end

	const pos = instance.Position
	const field = FindField(pos)

	if not field then
		return
	end

	EnabledTasks.sprouts = true
	const rarity = rarities[instance.BrickColor.Name] or 5

	Sprouts[instance] = {
		Rarity = rarity,
		RarityName = rarities_name[rarity],

		Pos = pos,
		Field = field,
	}

	const t1 = State.Task1
	if Items.SproutLooting or not t1 or not StateConfig.sprouts_enabled
		or StateConfig.sprouts_fields_bl[field] or StateConfig.sprouts_rarity_bl[rarities_name[rarity]] then
		return
	end

	Manager.CancelTask1("sprouts")
end

const function removed(instance: Instance)
	if instance.Name == "Sprout" then
		if Context.SproutTarget == instance then Context.Cancelled2 = true end
		Sprouts[instance] = nil
	end
end

return function()
	const enabled = StateConfig.sprouts_enabled or StateConfig.sprouts_plant

	if enabled and not Listeners.Get("sprouts1") then
		const sprouts = workspace:FindFirstChild("Sprouts")

		if sprouts then
			Listeners.Add("sprouts1", sprouts.ChildAdded:Connect(added))
			Listeners.Add("sprouts2", sprouts.ChildRemoved:Connect(removed))

			for _, instance in sprouts:GetChildren() do
				added(instance)
			end
		end
	elseif not enabled then
		table.clear(Sprouts)
		EnabledTasks.sprouts = nil

		Listeners.Disconnect("sprouts1")
		Listeners.Disconnect("sprouts2")
	end

	Items.SproutCurrentRarity = nil
	Items.SproutLooting = nil

	if StateConfig.sprouts_plant then
		EnabledTasks.sprouts = true
	end

	const t1 = State.Task1
	Manager.Cancel("sprouts", EnabledTasks.sprouts, t1, "Cancelled")

	if not enabled and t1 and t1.Name == "sprouts" then
		Context.Cancelled = true
	end
end

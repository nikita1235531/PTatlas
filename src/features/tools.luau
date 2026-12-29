const Types = require("@s/types")
const State = require("@s/state")
const Remotes = require("@s/remotes")
const Shops = require("@s/movement/shops")
const Reach = require("@s/features/reach")

export type Tools = { Worn: string? }

--where a collector is equipped
const shops: { [string]: Vector3? } = {
	Scooper = Shops.BasicShop,
	Rake = Shops.BasicShop,
	Clippers = Shops.BasicShop,
	Magnet = Shops.BasicShop,
	Vacuum = Shops.BasicShop,
	["Super-Scooper"] = Shops.ProShop,
	Pulsar = Shops.ProShop,
	["Electro-Magnet"] = Shops.ProShop,
	Scissors = Shops.ProShop,
	["Honey Dipper"] = Shops.ProShop,
	["Bubble Wand"] = Shops.BlueHQ,
	["Tide Popper"] = Shops.BlueHQ,
	Scythe = Shops.RedHQ,
	["Dark Scythe"] = Shops.RedHQ,
	["Golden Rake"] = Shops.Mountaintop,
	["Spark Staff"] = Shops.Mountaintop,
	["Porcelain Dipper"] = Shops.Mountaintop,
	Gummyballer = Shops.GummyBearShop,
	["Petal Wand"] = Shops["Petal Shop"],
}

const current: Tools = { Worn = nil }
local old_tool: string?

const function shop_of(name: string): Vector3?
	if name == "Sticker-Seeker" then
		--sold right next to its quest machine
		const machine = workspace.Toys:FindFirstChild("Sticker-Seeker Quest Machine")
		const platform = if machine then machine:FindFirstChild("ShopPlatform") else nil
		return if platform and platform:IsA("BasePart") then platform.Position else nil
	end
	return shops[name]
end

const function equipped(data: Types.ClientStatCache): string?
	for _, name in data.Collectors do
		if State.Character:FindFirstChild(name) then
			return name
		end
	end
	return nil
end

const function wear(name: string): boolean
	const shop = shop_of(name)
	if not shop or not Reach(shop, name) then
		return false
	end
	const done = Remotes.Event.ItemPackageEvent("Equip", { Type = name, Category = "Collector" })
	task.wait(0.25)
	return done == true
end

const function CanWear(name: string, data: Types.ClientStatCache): boolean
	return shop_of(name) ~= nil and table.find(data.Collectors, name) ~= nil
end

--- Takes a tool, and remembers the one that was used before.
const function Wear(name: string, data: Types.ClientStatCache): boolean
	if not State.Character:FindFirstChild(name) then
		old_tool = old_tool or equipped(data)
		if not wear(name) then
			return false
		end
	end
	current.Worn = name
	return true
end

const function GiveBack()
	const tool, worn = old_tool, current.Worn
	if not worn then
		return
	end

	if not tool or tool == worn or not State.Character:FindFirstChild(worn) or not shop_of(tool) or wear(tool) then
		old_tool = nil
		current.Worn = nil
	end
end

return {
	State = current,
	CanWear = CanWear,
	Wear = Wear,
	GiveBack = GiveBack,
}

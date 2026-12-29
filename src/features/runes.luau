-- Adapted from MadbukScripts/BSSX 0164491, AGPL-3.0. See THIRD_PARTY.md.
const Services = require("@s/services")
const ReplicatedStorage: any = Services.ReplicatedStorage
const Player = Services.LocalPlayer
const Remotes = require("@s/remotes")

const MAX_NAMES = 3

export type Rune = {
	read ID: number,
	read Model: Model,
	read CFrame: CFrame,
	read Field: string,
	--- Seconds until it can be used again.
	read Left: number,
	--- Seconds until its shape can be changed, nil while the hive already fits.
	read ChangeLeft: number?,
	read Usable: boolean,
	read Fits: boolean,
	read Shape: string,
}

const function load(folder: Instance, name: string): any
	const module = folder:FindFirstChild(name)
	const ok, result = pcall(function()
		return if module then (require :: any)(module) else nil
	end)
	return if ok then result else nil
end

const Shared = load(ReplicatedStorage, "Runes")
const Client = load(ReplicatedStorage, "LocalRunes")
const Button = load(ReplicatedStorage.Activatables, "Runes")
const Anomalies: { [string]: string } = if Shared then Shared.Config.ANOMALIES else {}

--- The same table the game uses for its own button.
const function records(): { [Model]: any }
	if not Client then
		return {}
	end
	const found = debug.getupvalue(Client.GetButtonText, 1)
	return if type(found) == "table" then found else {}
end

--- Every rune is on a wall right next to its field.
const function NearestField(pos: Vector3): string?
	local best: string?
	local best_distance = math.huge
	for name in Anomalies do
		const zone = workspace.FlowerZones:FindFirstChild(name) :: BasePart?
		const distance = if zone then (zone.Position - pos).Magnitude else math.huge
		if distance < best_distance then
			best, best_distance = name, distance
		end
	end
	return best
end

const function field_of(entry: any): string?
	if type(entry.Field) == "string" and Anomalies[entry.Field] then
		return entry.Field
	end

	return NearestField(entry.CFrame.Position)
end

const function List(): { Rune }
	const list: { Rune } = {}
	if not Shared then
		return list
	end

	for model, record in records() do
		const entry = record.Entry
		const field = if entry and model.Parent then field_of(entry) else nil
		if not field then
			continue
		end

		const fits = Remotes.SecureCall(Client.FindCombo, ReplicatedStorage.Activatables, Player, model) ~= nil
		table.insert(list, {
			ID = record.ID,
			Model = model,
			CFrame = entry.CFrame,
			Field = field,
			Left = Shared.GetCooldownLeft(entry.LastUsed, entry.Cooldown),
			ChangeLeft = if fits then nil else Shared.GetChangeLeft(entry.SilentSince),
			Usable = not (record.Hold or record.Sunk or entry.Busy or entry.Closed),
			Fits = fits,
			Shape = entry.Shape,
		})
	end
	return list
end

--- Same as pressing the button next to it. The game starts the anomaly, or changes the shape when the hive does not fit.
const function Press(rune: Rune)
	if Button then
		Remotes.SecureCall(Button.ButtonEffect, ReplicatedStorage.Activatables, Player, rune.Model)
	end
end

--- Hive combos that open a rune of this shape.
const function DescribeShape(shape: string): string
	const names = {}
	const combos = if Shared then Shared.GetCombosOfShape(shape) else {}
	for _, combo in combos do
		if #names < MAX_NAMES then
			table.insert(names, tostring(combo.DisplayName or combo.Name))
		end
	end

	const _, commas = string.gsub(shape, ",", "")
	const more = #combos - #names
	return `{commas + 1} bees, like {table.concat(names, ", ")}{if more > 0 then ` (+{more} more)` else ""}`
end

--- The running minigame of a field.
const function GetAnomaly(field: string): Instance?
	const name = Anomalies[field]
	return if name then workspace.Happenings:FindFirstChild(name) else nil
end

return {
	Fields = Anomalies,
	List = List,
	Press = Press,
	DescribeShape = DescribeShape,
	GetAnomaly = GetAnomaly,
	NearestField = NearestField,
}

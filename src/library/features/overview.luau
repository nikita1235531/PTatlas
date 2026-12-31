const Prefs = require("@s/library/preferences")
-- Read the same public timer and growth labels that are displayed in the world.
-- A streamed-out spawner is different from an available boss.
const Config = require("@s/core/config")
const State = require("@s/state")
const Player = require("@s/services").LocalPlayer
const FindField = require("@s/movement/field").Find

const BOSSES = {
	{ "Tunnel Bear", "TunnelBear" },
	{ "Commando Chick", "Commando Chick" },
	{ "King Beetle", "King Beetle Cave" },
	{ "Coconut Crab", "CoconutCrab" },
	{ "Stump Snail", "StumpSnail" },
}

const readTimer = require("@s/features/boss_timer")
const function timer(spawners: Instance?, name: string): string
	const ready, value = readTimer(spawners and spawners:FindFirstChild(name))
	if ready == nil then return "—" end
	if ready then return Prefs.Text("Ready") end
	-- A bare countdown already contains colons. Strip only a textual prefix.
    local raw=value:match("^%s*(.-)%s*$")
    if raw=="" then return "—" end
    return raw:match("^[^:]*[^%d%s:][^:]*:%s*(.+)$") or raw
end

const function publish(id: string, value: string | number)
	const update = Config.GetUpdateEvent(id)
	if update then
		update(value)
	end
end

const function refresh()
	const selected = State.SelectedTab
	if not selected then
		return
	end
	const page = selected.Name
	if page == "Planters" and State.RefreshPlanterTimers then State.RefreshPlanterTimers() end
	if page == "Home" then
		const stats = Player.CoreStats
		const capacity = stats.Capacity.Value
		publish("home_backpack", if capacity > 0 then math.clamp(stats.Pollen.Value / capacity, 0, 1) else -1)
		const field = FindField(State.Root.Position)
		publish("home_field", field or Prefs.Text("Outside field"))
		publish(
			"home_status",
			if not Config.State.autofarm then Prefs.Text("Idle") elseif State.Status == "farm" then Prefs.Text("Gathering") else Prefs.Text("Active")
		)
	end
	if page == "Home" or page == "Combat" then
		const spawners = workspace:FindFirstChild("MonsterSpawners")
		for index, boss in BOSSES do
			const value = timer(spawners, boss[2])
			publish(`home_boss_{index}`, value)
			publish(`boss_timer_{index}`, `{Prefs.Text(boss[1])}: {value}`)
		end
	end
	if page == "Home" or page == "Planters" or page == "AI" or page == "3D Map" then
		const folder = workspace:FindFirstChild("Planters")
		local count = 0
		State.VisiblePots={}
		if folder then
			for _, bulb in folder:GetChildren() do
				if not bulb:IsA("BasePart") then
					continue
				end
				const attach = bulb:FindFirstChild("Gui Attach")
				const gui = attach and attach:FindFirstChild("Planter Gui")
				const bar = gui and gui:FindFirstChild("Bar")
				const label = bar and bar:FindFirstChild("TextLabel")
				if not label or not label:IsA("TextLabel") then
					continue
				end
				const name, growth = label.Text:match("^(.-)%s*%(([0-9.]+%%)%)")
				if not name or not growth then
					continue
				end
				count += 1
				const field = FindField(bulb.Position) or ""
				table.insert(State.VisiblePots,{pos=bulb.Position,field=field,name=name,percent=tonumber(growth:match("[%d.]+")) or 0})
				publish(`home_pot_{count}`, name)
				publish(`home_zone_{count}`, field)
				publish(`home_growth_{count}`, growth)
				publish(`planter_growth_{count}_name`, name)
				publish(`planter_growth_{count}_field`, field)
				publish(`planter_growth_{count}`, growth)
				if count == 3 then
					break
				end
			end
		end
		for i = count + 1, 3 do
			publish(`home_pot_{i}`, if folder then "" else "—")
			publish(`home_zone_{i}`, "")
			publish(`home_growth_{i}`, "")
			publish(`planter_growth_{i}_name`, "")
			publish(`planter_growth_{i}_field`, "")
			publish(`planter_growth_{i}`, "—")
		end
	end
end

return { Bosses = BOSSES, Refresh = refresh }

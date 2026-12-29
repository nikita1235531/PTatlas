const Types = require("@s/types")
const StateConfig = require("@s/core/config").State
const Items = require("@s/listeners/state").Items

const State = require("@s/state")
const Context = State.Context

const Manager = require("@s/core/manager")
const EnabledTasks = Manager.EnabledTasks

const Player = require("@s/services").LocalPlayer
const Listeners = require("@s/core/listeners")
const FindField = require("@s/movement/field").Find

const Mobs = Items.Mob
const tracked_bosses: { [Instance]: BossKey? } = {}
const watches: { [Instance]: string? } = {}
local nextWatch = 0
type BossKey = "CocoCrab" | "KingBeetle" | "StumpSnail" | "TunnelBear"

const boss_keys: { read [string]: BossKey? } = {
	["Coconut Crab (Lvl 12)"] = "CocoCrab",
	["King Beetle (Lvl 7)"] = "KingBeetle",
	["Stump Snail (Lvl 6)"] = "StumpSnail",
	["Tunnel Bear (Lvl 9)"] = "TunnelBear",
}
const partial_buckets: { read [string]: Types.MonsterBucket? } = {
	Stick = Items.StickBug,
	["Defense Totem"] = Items.StickBug,
	Snowbear = Items.Snowbear,
	["Windy Bee"] = Items.WindyMob,
	["Commando Chick"] = Items.Commando,
}

const function find_bucket(name: string): Types.MonsterBucket?
	for search, bucket in partial_buckets do
		if string.find(name, search, 1, true) then
			return bucket
		end
	end

	return nil
end

const function set_boss(key: BossKey, model: Model?)
	Items[key] = model

	if key == "StumpSnail" then
		EnabledTasks.avoidsnail = if model then true else nil
	end
end

const function spawned(model: Model)
	Items.NewBoss = model
	Items.BossRevision += 1
end

const function added(instance: Instance)
	if not instance:IsA("Model") then
		return
	end

	const name = instance.Name
	if name:match("^Mondo Chick") then
		Items.Mondo = instance
		spawned(instance)
		EnabledTasks.avoidmondo = true

		if State.Task2 and not StateConfig.boss_rush then
			Context.Cancelled2 = true
		end

		return
	end

	const key = boss_keys[name]
	if key then
		if watches[instance] or not instance.Parent or not State.Active then return end
		nextWatch += 1
		const watch = "bossTarget" .. nextWatch
		watches[instance] = watch
		local bound: ObjectValue? = nil
		const function clear()
			if Items[key] == instance then set_boss(key, nil) end
			if Items.NewBoss == instance then Items.NewBoss = nil end
		end
		const function bind(target)
			if not target:IsA("ObjectValue") then return end
			bound = target
			const function refresh()
				if target ~= bound then return end
				if not State.Active or not instance.Parent or watches[instance] ~= watch then return end
				const value = target.Value
				if value and (value == Player or value == State.Character) then
					if Items[key] == instance then return end
					tracked_bosses[instance] = key
					set_boss(key, instance)
					spawned(instance)
				else
					clear()
				end
			end
			Listeners.Add(watch, target:GetPropertyChangedSignal("Value"):Connect(refresh))
			refresh()
		end
		Listeners.Add(watch .. "Child", instance.ChildAdded:Connect(function(child)
			if child.Name == "Target" then bind(child) end
		end))
		Listeners.Add(watch .. "Removed", instance.ChildRemoved:Connect(function(child)
			if child ~= bound then return end
			bound = nil
			Listeners.Disconnect(watch)
			clear()
		end))
		const target = instance:FindFirstChild("Target")
		if target then bind(target) end
		return
	end

	const bucket = find_bucket(name)
	if bucket then
		bucket[instance] = true
		spawned(instance)
		return
	end

	const vicious = string.find(name, "Vicious", 1, true) ~= nil
	const aphid = not vicious and string.find(name, "Aphid", 1, true) ~= nil

	if vicious or aphid then
		if aphid and not StateConfig.aphid then
			return
		end

		const root = instance:WaitForChild("HumanoidRootPart", 2)
		if not root or not root:IsA("BasePart") or not instance.Parent or not State.Active then
			return
		end

		const field = FindField(root.Position)
		if not field then
			return
		end

		if vicious then
			Items.Vicious = {
				Instance = instance,
				Gifted = string.find(name, "Gifted Vicious", 1, true) ~= nil,
				Lvl = tonumber(string.match(name, "%d+")) or 1,
				Field = field,
				Root = root,
			}

			Items.ViciousTargets[instance]=Items.Vicious
			EnabledTasks.vicious = StateConfig.vicious
			spawned(instance)
			EnabledTasks.avoidvicious = true
		else
			Items.Aphid[instance] = { Field = field, Root = root }
			EnabledTasks.avoidaphid = true
		end
	else
		Mobs[instance] = true
		const t1 = State.Task1

		if t1 and t1.Name == "antchallenge" then
			Context.Cancelled = true
		end

		if
			StateConfig.avoid_mobs
			and (
				string.find(name, "Ladybug", 1, true)
				or string.find(name, "Rhino", 1, true)
				or name == "Spider (Lvl 4)"
				or string.find(name, "Mantis", 1, true)
				or string.find(name, "Scorpion", 1, true)
				or name == "Werewolf (Lvl 7)"
			)
		then
			const target = instance:WaitForChild("Target", 2)
			if target and target:IsA("ObjectValue") and instance.Parent and State.Active then
				const value = target.Value

				if value and value.Name == Player.Name then
					Manager.Cancel("avoidmobs", true, State.Task2, "Cancelled2", true)
				end
			end
		end
	end
end

const function removed(instance: Instance)
	const watch = watches[instance]
	if watch then
		Listeners.Disconnect(watch)
		Listeners.Disconnect(watch .. "Child")
		Listeners.Disconnect(watch .. "Removed")
		watches[instance] = nil
	end
	if Items.NewBoss == instance then Items.NewBoss = nil end
	const key = tracked_bosses[instance]
	const vicious = Items.Vicious
	if Items.ViciousTargets then Items.ViciousTargets[instance]=nil end

	if key then
		tracked_bosses[instance] = nil
		if Items[key] == instance then set_boss(key, nil) end
	elseif Items.Mondo == instance then
		Items.Mondo = nil
		EnabledTasks.avoidmondo = nil
	elseif vicious and vicious.Instance == instance then
		local _,remaining=next(Items.ViciousTargets)
        Items.Vicious=remaining
        EnabledTasks.avoidvicious=if remaining then true else nil
        EnabledTasks.vicious=if remaining then StateConfig.vicious else nil
	elseif Items.Aphid[instance] then
		Items.Aphid[instance] = nil
		if not next(Items.Aphid) then
			EnabledTasks.avoidaphid = nil
		end
	elseif Mobs[instance] then
		Mobs[instance] = nil
	elseif instance:IsA("Model") then
		const bucket = find_bucket(instance.Name)

		if bucket then
			bucket[instance] = nil
		end
	end
end

const monsters = workspace.Monsters
Listeners.Add("monsters1", monsters.ChildAdded:Connect(added))
Listeners.Add("monsters2", monsters.ChildRemoved:Connect(removed))

for _, instance in monsters:GetChildren() do
	task.spawn(added, instance)
end

return true

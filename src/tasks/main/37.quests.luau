const Types = require("@s/types")
const Manager = require("@s/core/manager")
const State = require("@s/state")

const Config = require("@s/core/config")
const StateConfig = Config.State

const Quests = require("@s/features/quests")
const StateQuests = Quests.State
const QuestTasks = StateQuests.Tasks

const Field = require("@s/movement/field")
const FieldNames = Field.FieldNames

const Items = require("@s/listeners/state").Items
const IsMobReady = require("@s/remotes").IsMobReady
const PetalFields = require("@s/utils/constants/petal_fields")

const field_fallbacks: { [string]: { string }? } = {
	["Stump Field"] = { "Pine Tree Forest", "Bamboo Field" },
	["Coconut Field"] = { "Spider Field" },
}

const function field_available(field: string): boolean
	return FieldNames[field] == true
		and (field ~= "Stump Field" or not IsMobReady("StumpSnail"))
		and (field ~= "Coconut Field" or not IsMobReady("CoconutCrab"))
		and (field ~= "Mountain Top Field" or not Items.Mondo)
end

const function find_available(list: { string }?): string?
	if list then
		for _, field in list do
			if field_available(field) then
				return field
			end
		end
	end

	return nil
end

const function get_best_field(color: string): string?
	local field: string
	local list: { string }

	if color == "Blue" then
		field, list = StateConfig.quest_best_blue_field, Field.ListBlue()
	elseif color == "Red" then
		field, list = StateConfig.quest_best_red_field, Field.ListRed()
	elseif color == "White" then
		field, list = StateConfig.quest_best_white_field, Field.ListWhite()
	else
		return nil
	end

	if not FieldNames[field] then
		field = list[#list]
	end

	if not field then
		return nil
	end

	return if field_available(field) then field else find_available(field_fallbacks[field])
end

const function get_quest_field(quest: Types.QuestData): string?
	const field = quest.Field
	if field then
		return if field_available(field) then field else nil
	end

	const color = quest.Color
	if not color then
		return nil
	end

	if quest.Type ~= "Petals" then
		return get_best_field(color)
	end

	return find_available(if color == "Any" then { StateConfig.field, "Dandelion Field" } else PetalFields[color])
end

const function get_target(quest: Types.QuestData): string
	if quest.Type == "Duped" then
		return "duped tokens"
	elseif quest.Type == "Goo" then
		return "goo"
	end

	const name = if quest.Type == "Petals" then "petals" else "pollen"
	return if quest.Color then `{string.lower(quest.Color)} {name}` else name
end

local function combined_field(q)
	if q.Field then return get_quest_field(q) end
	if StateConfig.quest_combine and (q.Type=="Farm" or q.Type=="Goo") then
		local color=q.Color
		local group=if color=="Blue" then Field.ListBlue() elseif color=="Red" then Field.ListRed() elseif color=="White" then Field.ListWhite() else nil
		for _,other in StateQuests.List do
			if other.Field and (color=="Any" or group and table.find(group,other.Field)) and field_available(other.Field) then
				return other.Field
			end
		end
	end
	if q.Color=="Any" and field_available(StateConfig.field) then return StateConfig.field end
	return get_quest_field(q)
end

Quests.State.ResolveField = combined_field

Manager.Add("quests", function(context)
	Quests.Refresh()
	table.clear(QuestTasks)

	local group = require("@s/features/opportunities").Quests(StateQuests.List, combined_field,
		if StateConfig.quest_bear_priority then StateConfig.quest_preferred else nil, StateConfig.quest_combine)
	local update = Config.GetUpdateEvent("quest_batch")
	if group then
		local field = group.field
		if field ~= State.FieldName then Field.Set(field, true, true) end
		local current = group.rows[1]
		if StateConfig.quest_bear_priority then
			for _, q in group.rows do if q.NPC == StateConfig.quest_preferred then current=q break end end
		end
		if update then update(field .. " · " .. (current.NPC or current.Title) .. " ×" .. (if StateConfig.quest_combine then #group.rows else 1)) end
		for _,quest in group.rows do
			if not StateConfig.quest_combine and quest~=current then continue end
		if quest.Type == "Duped" then
			QuestTasks.DupedTokens = true
		elseif quest.Type == "Petals" then
			QuestTasks.Petals = true
			QuestTasks.Blooms = StateConfig.quest_near_blooms or nil
		elseif quest.Type == "Goo" and StateConfig.quest_goo_method == "Gumdrops" then
			context.Gumdrops = true
			Manager.EnabledTasks.materials = true
		end

		end
		local quest=current
		StateQuests.Current = quest
		const console = assert(State.Console)
		console.Status(true, `Auto Quest: Collecting {get_target(quest)} in {field} ({quest.Title})`)
		return "farm"
	end

	if update then update("") end
	StateQuests.Current = nil
	return true
end)

const FlowersToggle = require("@s/listeners/events/flowers")
Config.OnChange("quest_ants", FlowersToggle)
FlowersToggle()

const BloomsToggle = require("@s/listeners/functions/blooms")
Config.OnChange("quest_near_blooms", BloomsToggle)
BloomsToggle()

const function refresh()
	Quests.Reset()
	Manager.Cancel("quests", StateConfig.quest_enabled, State.Task1, "Cancelled", true)
end

for _, name in
	{
		"quest_enabled",
		"quest_best_blue_field",
		"quest_best_red_field",
		"quest_best_white_field",
		"quest_goo_method",
		"quest_xmas",
		"quest_xmas_prio",
		"quest_pollen",
		"quest_goo",
		"quest_petals",
	}
do
	Config.OnChange(name, refresh)
end

refresh()
return nil

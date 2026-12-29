--where the pollen of a color is farmed
const StateConfig = require("@s/core/config").State
const Field = require("@s/movement/field")
const FieldNames = Field.FieldNames
const Items = require("@s/listeners/state").Items
const IsMobReady = require("@s/remotes").IsMobReady

const field_fallbacks: { [string]: { string }? } = {
	["Stump Field"] = { "Pine Tree Forest", "Bamboo Field" },
	["Coconut Field"] = { "Spider Field" },
}

const function IsAvailable(field: string): boolean
	return FieldNames[field] == true
		and (field ~= "Stump Field" or not IsMobReady("StumpSnail"))
		and (field ~= "Coconut Field" or not IsMobReady("CoconutCrab"))
		and (field ~= "Mountain Top Field" or not Items.Mondo)
end

const function FindAvailable(list: { string }?): string?
	if list then
		for _, field in list do
			if IsAvailable(field) then
				return field
			end
		end
	end

	return nil
end

const function Best(color: string): string?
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

	return if IsAvailable(field) then field else FindAvailable(field_fallbacks[field])
end

return {
	IsAvailable = IsAvailable,
	FindAvailable = FindAvailable,
	Best = Best,
}

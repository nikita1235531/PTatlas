-- Adapted from BSSX planters_core. Only the recipe availability check is needed here.
const MAX_PLANTED = 3
const function can_plant(world, type_name: string, field: string): boolean
	if
		#world.Planted >= MAX_PLANTED
		or not world.Defs[type_name]
		or not world.Fields[field]
		or world.Blocked[`{type_name}|{field}`]
		or (world.Inventory[type_name] or 0) < 1
	then
		return false
	end

	for _, planted in world.Planted do
		if planted.Type == type_name or planted.Field == field then
			return false
		end
	end
	return true
end

return { CanPlant = can_plant }

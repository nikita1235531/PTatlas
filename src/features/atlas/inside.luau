return function(context, state, pos)
	local area = state.FarmArea
	if not area or context.Loot or context.IgnoreField or area.field ~= state.FieldName then return true end
	return math.abs(pos.X - area.center.X) <= area.size.X / 2
		and math.abs(pos.Z - area.center.Z) <= area.size.Z / 2
end

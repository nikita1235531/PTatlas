const Types = require("@s/types")

export type BalloonData = {
	read Body: BasePart,
	Seen: number?,
	Refresh: number?,
	Weight: number?,
	Field: string?,
}

export type BalloonsState = {
	Balloon: { [Instance]: BalloonData? },
}

return function(items: Types.ItemsState)
	items.Balloon = {}
end

const Types = require("@s/types")

export type BalloonData = {
	read Body: BasePart,
	Seen: number?,
	PollenSample: number?,
	PollenTime: number?,
	PollenRate: number?,
	FillAt: number?,
	EndsAt: number?,
	SamplePos: Vector3?,
	SampleTime: number?,
	Motion: Vector3?,
	Anchor: Vector3?,
	Refresh: number?,
	Weight: number?,
	Field: string?,
}

export type BalloonsState = {
	BalloonRevision: number?,
	Balloon: { [Instance]: BalloonData? },
}

return function(items: Types.ItemsState)
	items.Balloon = {}
end

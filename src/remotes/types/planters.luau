const Types = require("@s/types")

export type Planter = {
	read ActorID: number,
	read IsMine: boolean,
	read IsSmoking: boolean?,
	read Smoking: boolean?,
	read Type: Types.PlanterTypeName,
	read Pos: Vector3,
	read GrowthPercent: number,
	read Puffshroom: boolean,
	read BulbPart: BasePart & {
		read PuffshroomSpores: ParticleEmitter,
	},
	read Active: boolean?,
	Collected: boolean?,
}

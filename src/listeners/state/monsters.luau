const Types = require("@s/types")

export type MonsterEventData = {
	read Action: string,
	read MonsterType: string,
	read Amount: number?,
	read KillTime: number?,
	read Spawner: string?,
}

export type MonsterBucket = {
	[Instance]: boolean?,
}

export type ViciousData = {
	read Instance: Model,
	read Field: string,
	read Gifted: boolean,
	read Lvl: number,
	read Root: BasePart,
}

export type AphidData = {
	read Field: string,
	read Root: BasePart,
}

export type MonstersState = {
	BossRevision: number,
	NewBoss: Model?,
	Mondo: Model?,
	Vicious: ViciousData?,
    ViciousTargets: {[Model]: ViciousData},

	CocoCrab: Model?,
	KingBeetle: Model?,
	StumpSnail: Model?,
	TunnelBear: Model?,

	LastKill: { [string]: number },
	KillTime: { [string]: number },
	Mob: MonsterBucket,

	Aphid: { [Instance]: AphidData? },
	StickBug: MonsterBucket,
	Snowbear: MonsterBucket,
	WindyMob: MonsterBucket,
	Commando: MonsterBucket,
}

return function(items: Types.ItemsState)
	items.BossRevision = 0
	items.LastKill = {}
	items.KillTime = {}
	items.Mob = {}

	items.Aphid = {}
	items.StickBug = {}
    items.ViciousTargets = {}
	items.Snowbear = {}
	items.WindyMob = {}
	items.Commando = {}
end

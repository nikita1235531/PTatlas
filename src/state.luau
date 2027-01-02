const Types = require("@s/types")
const Player = require("@s/services").LocalPlayer
const Listeners = require("@s/core/listeners")

export type _G = {
	atlas: ScreenGui?,
	loading: boolean?,

	read dev: boolean?,
	read hive: number?,
	read disable_hive: boolean?,
}

export type RootPart = BasePart & {
	read RootAttachment: Attachment,
}

export type SelectedProfile = {
	UserId: string?,
	Username: string,
	Autoload: string,
}

export type AvoidMap = {
	[Vector3 | BasePart]: number?,
}

export type TaskSkipCondition =
	"ComboField"
	| "Loot"
	| "NoWait"
	| "IgnoreConvert"
	| "IgnoreSprinklers"
	| "IgnoreField"
	| "IgnoreFlower"
	| "IgnorePrio"
	| "IgnoreMask"
	| "IgnoreMats"
	| "IgnoreAvoidMobs"
	| "IgnoreStatus"
	| "Passive"
	| "Avoid"
	| "Origin"
	| "Range"

export type TaskCancelKey = "Cancelled" | "Cancelled2"

export type Context = {
	[TaskSkipCondition | TaskCancelKey]: boolean?,
	Priority: number?,

	Gumdrops: boolean?,
	IgnoreHeight: boolean?,
	OneSprinkler: boolean?,
	XFlame: boolean?,
	CenterFarm: boolean?,
	BalloonFarm: boolean?,
	BalloonGroup: { Vector3 }?,
	SproutTarget: Instance?,
	Puff: boolean?,
	Range: number?,
	Origin: Vector3?,
	Loot2: boolean?,
	DropOrigin: Vector3?,
	Avoid: AvoidMap?,

	Precise: {
		ID: number,
		Action: string,
		Pos: Vector3,
	}?,

	X: number?,
	Y: number?,
	Z: number?,
	OriginX: number?,
	OriginZ: number?,

	RangeSquared: number?,
	DistSquared: number?,

	CheckOverlap: boolean?,
	Pos: Vector3?,

	Bucket: Types.TokenBucket?,
	ID: number?,
}

export type State = {
	read Context: Types.Context,
	Active: boolean,
	StormFlight: boolean,
	WaitForRespawn: () -> boolean,
	Bees: number,

	Character: Model,
	Humanoid: Humanoid,
	Root: RootPart,

	ActiveConfig: string,
	SelectedConfig: string,
	SelectedProfile: SelectedProfile,

	Desktop: boolean?,
	RefreshPlanterTimers: (() -> { [any]: any }?)?,
	SelectedTab: { Name: string, Index: number }?,

	Task1: Types.Task?,
	FireflyWaitUntil: number?,
	Task2: Types.Task?,
	Status: string?,

	Field: BasePart?,
	FieldPosition: Vector3?,
	FieldName: string?,
	FieldSize: Vector3?,

	FarmingField: BasePart?,
	FarmingFieldName: string?,
	SprinklersField: string?,

	StopDig: boolean?,
	Gyro: BodyGyro?,

	Console: Types.Console?,
	WrappedPickup: ((Types.Token) -> ())?,
	Notify: Types.Notify?,
}

const character = Player.Character or Player.CharacterAdded:Wait() :: Model
const humanoid = character:WaitForChild("Humanoid") :: Humanoid
const root = character:WaitForChild("HumanoidRootPart") :: RootPart

local State: State
local function waitForRespawn(): boolean
	local deadline = os.clock() + 30
	repeat
		if State.Character == Player.Character and State.Humanoid.Health > 0 and State.Root.Parent then return true end
		task.wait(0.1)
	until os.clock() >= deadline
	require("@s/core/diagnostics").Record("Respawn", "Timeout")
	return false
end

State = {
	WaitForRespawn = waitForRespawn,
	Context = {},
	Active = true,
	StormFlight = false,
	Bees = 0,

	Character = character,
	Humanoid = humanoid,
	Root = root,

	ActiveConfig = "default",
	SelectedConfig = "default",
	SelectedProfile = {
		UserId = tostring(Player.UserId),
		Username = Player.Name,
		Autoload = "default",
	},
}

const function died()
	State.SprinklersField = nil
	State.StopDig = nil
	State.Context.Cancelled2 = true
	State.Context.Cancelled = true
end

const function set_state(character: Model)
	const humanoid = character:WaitForChild("Humanoid") :: Humanoid
	const root = character:WaitForChild("HumanoidRootPart") :: RootPart
	if Player.Character ~= character then return end
	Listeners.Add("died", humanoid.Died:Connect(died))

	State.Character = character
	State.Humanoid = humanoid
	State.Root = root
end

Listeners.Add("died", humanoid.Died:Connect(died))
Listeners.Add("character", Player.CharacterAdded:Connect(set_state))
Listeners.Add("removing", Player.CharacterRemoving:Connect(function(old)
	if State.Character == old then died() end
end))
if Player.Character and Player.Character ~= State.Character then task.spawn(set_state, Player.Character) end
return State

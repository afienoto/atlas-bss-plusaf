const Types = require("@s/types")
const NewConfirm = require("@s/features/red_core").NewConfirm

--FX
export type ShowerEventData = {
	read Target: Player?,
	read Pos: Vector3,
	read Delay: number?,
	read Dur: number?,
}

export type ShowerData = {
	read Start: number,
	read End: number,
	Field: string?,
}

export type PetalEventData = {
	read ZoneName: string,
	read GoalPos: Vector3,
	read Duration: number,
	read Color: string?,
}

export type LobEventData = {
	read Caught: number?,
	--- The lob whose flight the server changed: from Pos on with Velocity and Gravity
	read Bounce: number?,
	read Pos: Vector3?,
	read Velocity: Vector3?,
	read Gravity: number?,

	read ID: number?,
	read Start: Vector3?,
	read Goal: Vector3?,
	read FlightTime: number?,
	read StartTime: number?,
	read PeakHeight: number?,
	read FloorY: number?,
	read TopY: number?,
	read Size: number?,
	read Icon: string?,
	read IconColor: Color3?,
	read Item: unknown,
	--- The edges it bounces off, and how often it bounces off them and the ground
	read Walls: unknown,
	read WallBounces: number?,
	read GroundBounces: number?,
}

export type LobData = {
	End: number,
	read Name: string,
	read Pos: Vector3,
	read Radius: number,
	Walls: unknown,
	WallBounces: number?,
	Bounces: number,
	Floor: number,
	Top: number?,
	Landings: { Types.LobLanding },
	Field: string?,
}

export type BubbleEventData = {
	read Action: string?,
	read ID: number,
	read Pos: Vector3,
	read Gold: boolean?,
	read Dur: number?,
}

export type BubbleData = {
	Field: string?,
	read Position: Vector3,
	read End: number,
	Gold: boolean?,
}

export type CogSawEventData = {
	read Pos1: Vector3,
	read Pos2: Vector3,
	read EndTime: number,
}

export type CogSawData = {
	read Start: Vector3,
	read EndPos: Vector3,
	read End: number,
}

export type CoconutEventData = {
	read Target: Player?,
	read Friendly: boolean?,
	read Radius: number,
	read Pos: Vector3,
	read FallDuration: number,
	read Dur: number,

	read Combo: boolean?,
	read Points: number?,
}

export type CoconutData = {
	read Start: number,
	read End: number,
	Field: string?,
}

export type ComboCoconutData = {
	read End: number,
	read Points: number,
	Field: string?,
}

export type TargetEventData = {
	read Action: string,
	read Player: Player?,
	read Pos: Vector3,
	read ID: number,
	read FEID: number,
	read Mark: boolean?,
}

export type TargetData = {
	read Field: string,
	read Position: Vector3,
	read End: number,
	read Mark: boolean?,
	Touched: boolean?,
}

export type FlameEventData = {
	read A: string,
	read PID: number,
	read P: Vector3,
	read T: number,
	read D: boolean?,
}

export type FlameData = {
	read Position: Vector3,
	Active: boolean,
	Dark: boolean?,
	End: number,
	Field: string?,
}

--Events
export type GuidingStarData = {
	Field: string?,
}

export type FuzzbombData = {
	read Plane: BasePart,
	Field: string?,
}

export type ParticlesState = {
	Avoid: Types.AvoidMap,
	Shower: { [Vector3]: ShowerData? },
	Lob: { [number]: Types.LobData? },
	Bubble: { [number]: BubbleData? },
	CogSaw: { [CogSawData]: boolean? },
	Flame: { [Vector3]: FlameData? },

	CrabCoconut: { [Vector3]: CoconutData? },
	ComboCoconut: { [Vector3]: ComboCoconutData? },
	Coconut: { [Vector3]: CoconutData? },

	Precise: { [number]: TargetData? },
	PreciseGroup: { [number]: number? },
	--- Usual seconds between two groups of targets
	PreciseGap: number?,
	--- How long the game shows a target
	PreciseSeconds: number?,
	--- Which targets the server confirmed, see red_core
	PreciseConfirm: {
		read Reached: (id: any, now: number) -> (),
		read Touched: (id: any, now: number) -> (),
		read Waiting: (id: any, now: number) -> boolean,
		read Forget: (id: any) -> (),
		read Stay: () -> number,
		read Sure: () -> number,
	},

	Guiding: { [Instance]: GuidingStarData? },
	Fuzzbomb: { [Instance]: FuzzbombData? },
}

return function(items: Types.ItemsState)
	items.Avoid = {}

	--FX
	items.Shower = {}
	items.Lob = {}
	items.Bubble = {}
	items.CogSaw = {}
	items.Flame = {}

	items.CrabCoconut = {}
	items.ComboCoconut = {}
	items.Coconut = {}

	items.Precise = {}
	items.PreciseGroup = {}
	items.PreciseConfirm = NewConfirm()

	--Events
	items.Guiding = {}
	items.Fuzzbomb = {}
end

-- What the red farming tasks share.
const Types = require("@s/types")
const State = require("@s/state")
const StateConfig = require("@s/core/config").State
const Items = require("@s/listeners/state").Items
const Remotes = require("@s/remotes")
const RBC = require("@s/features/rbc")
const Core = require("@s/features/red_core")

const GetField = require("@s/tasks/farm/get_field")
const CheckRange = require("@s/tasks/farm/check_range")
const Hit = require("@s/utils/hit")

const FLAME_RANGE = 15
--- Beyond this many flames a few more make no difference, but looking at all of them costs time
const MOST_FLAMES = 24

--- Collect Precise targets now, by the farming setting or the one for the Robo Bear Challenge
const function WantsPrecise(): boolean
	if StateConfig.precise then
		return true
	elseif not StateConfig.rbc_precise then
		return false
	end
	const challenge = RBC.Active(Remotes.Cache())
	return challenge ~= nil and challenge.Round >= StateConfig.rbc_precise_min
end

const function NeedsPrecision(): boolean
	const started, combo = Remotes.GetBuffInfo("Precision")
	return Core.NeedsPrecision(started, combo, workspace:GetServerTimeNow(), Items.PreciseGap)
end

const function CanSpareForMark(): boolean
	const started, combo = Remotes.GetBuffInfo("Precision")
	return Core.CanSpareForMark(started, combo, workspace:GetServerTimeNow(), Items.PreciseGap)
end

--- The next target of the best way through all of them
const function NextTarget(context: Types.Context, field: string): (number?, Vector3?)
	const root = State.Root.Position
	const now = os.clock()
	const targets: { Core.RouteTarget } = {}
	const open: { [number]: number } = {}

	for id, target in Items.Precise do
		if target.Touched or target.Field ~= field or Items.PreciseConfirm.Waiting(id, now) then
			continue
		end
		const pos = target.Position
		const group = Items.PreciseGroup[id] or 0
		open[group] = (open[group] or 0) + 1
		if context.XFlame and not CheckRange(pos, context.Origin, context.Range) then
			continue
		end
		table.insert(targets, { ID = id, Group = group, X = pos.X, Z = pos.Z, Left = target.End - now })
	end
	if #targets == 0 then
		return nil, nil
	end

	const avoid = context.Avoid
	const blocked = if avoid
		then function(from_x: number, from_z: number, to_x: number, to_z: number): boolean
			return Hit(avoid, Vector3.new(from_x, root.Y, from_z), Vector3.new(to_x, root.Y, to_z))
		end
		else nil

	const route = Core.Route(root.X, root.Z, State.Humanoid.WalkSpeed, targets, open, blocked)
	const id = route[1]
	const target = if id then Items.Precise[id] else nil
	return id, if target then target.Position else nil
end

--- Where the most flames are in reach, or nil without any
const function FlameSpot(context: Types.Context): Vector3?
	const field, field_pos, field_size = State.FieldName, State.FieldPosition, State.FieldSize
	if not field or not field_pos or not field_size then
		return nil
	end

	const points: { Core.FlatPoint } = {}
	const bucket = Items.Flame
	for pos, data in bucket do
		if GetField(pos, data, bucket, pos) == field and CheckRange(pos, context.Origin, context.Range) then
			table.insert(points, { X = pos.X, Z = pos.Z })
			if #points == MOST_FLAMES then
				break
			end
		end
	end

	const start = State.Root.Position
	const half_x, half_z = field_size.X / 2, field_size.Z / 2
	const spot = Core.BestSpot(points, FLAME_RANGE, function(x, z)
		return math.abs(x - field_pos.X) <= half_x
			and math.abs(z - field_pos.Z) <= half_z
			and not (context.Avoid and Hit(context.Avoid, start, Vector3.new(x, start.Y, z)))
	end)
	return if spot then Vector3.new(spot.X, 0, spot.Z) else nil
end

return {
	WantsPrecise = WantsPrecise,
	NeedsPrecision = NeedsPrecision,
	CanSpareForMark = CanSpareForMark,
	NextTarget = NextTarget,
	FlameSpot = FlameSpot,
}

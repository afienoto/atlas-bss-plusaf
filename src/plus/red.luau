-- Which Precise target to walk to, and when Precision needs one.
const Types = require("@s/types")
const State = require("@s/state")
const StateConfig = require("@s/core/config").State
const Remotes = require("@s/plus/remotes")
const RBC = require("@s/plus/rbc")
const Core = require("@s/plus/red_core")
const Targets = require("@s/plus/precise")
const Items = require("@s/listeners/state").Items

const CheckRange = require("@s/tasks/farm/utils/check_range")
const Hit = require("@s/tasks/farm/utils/hit")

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
	return Core.NeedsPrecision(started, combo, workspace:GetServerTimeNow(), Targets.Gap())
end

const function CanSpareForMark(): boolean
	const started, combo = Remotes.GetBuffInfo("Precision")
	return Core.CanSpareForMark(started, combo, workspace:GetServerTimeNow(), Targets.Gap())
end

--- The next target of the best way through all of them
const function NextTarget(context: Types.Context, field: string): (number?, Vector3?)
	const root = State.Root.Position
	const now = os.clock()
	const targets: { Core.RouteTarget } = {}
	const open: { [number]: number } = {}

	for id, target in Items.Precise do
		if target.Touched or target.Field ~= field or Targets.Confirm.Waiting(id, now) then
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

return {
	WantsPrecise = WantsPrecise,
	NeedsPrecision = NeedsPrecision,
	CanSpareForMark = CanSpareForMark,
	NextTarget = NextTarget,
}

const Manager = require("@s/core/manager")
const State = require("@s/state")
const StateConfig = require("@s/core/config").State
const Anomalies = require("@s/features/beesmas/anomalies")
const FarmParticle = require("@s/movement").FarmParticle
const Hit = require("@s/utils/hit")

--- In the field of an anomaly only pollen from the right place counts: near a Bramble or a Bamboo Shoot, or in the
--- good light. So everything is collected from there.
Manager.Add("anomaly_spot", function(context)
	const field = State.FieldName
	const spot = if field then Anomalies.Spot(field) else nil
	if not spot then
		return true
	end

	const pos = State.Root.Position
	const middle = Vector3.new(spot.X, pos.Y, spot.Z)
	const dx, dz = spot.X - pos.X, spot.Z - pos.Z
	const range = spot.Range
	context.Origin, context.Range = middle, range

	if dx * dx + dz * dz <= range * range or context.Avoid and Hit(context.Avoid, pos, middle) then
		return true
	end
	--well inside, so the next flower does not lead out of it again
	return FarmParticle(middle, math.max(range * 0.6, 2))
end, true, { "Loot", "Range", "Origin" }, assert(Manager.Priorities.markstand) - 1)

const function refresh()
	Manager.EnabledTasks.anomaly_spot = StateConfig.anomaly_spot or nil
end
refresh()
require("@s/core/config").OnChange("anomaly_spot", refresh)
return nil

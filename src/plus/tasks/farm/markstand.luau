const Types = require("@s/types")
const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State
const State = require("@s/state")
const Items = require("@s/listeners/state").Items
const GetBuffInfo = require("@s/plus/remotes").GetBuffInfo
const GetField = require("@s/listeners/get_item_field")
const FarmParticle = require("@s/movement").FarmParticle
const Hit = require("@s/tasks/farm/utils/hit")

--- The star comes with the 30th Boost Token
const SCORCHING_TOKENS = 30
--- Stay clear of the edge, tokens are picked up a bit further out
const EDGE = 2

--- Until the Scorching Star comes, only collect what is inside a Precise Mark
Manager.Add("markstand", function(context)
	const field = State.FieldName
	if
		not field
		or context.XFlame
		or GetBuffInfo("Scorching Star Aura")
		or Items.Scorching and Items.Scorching >= SCORCHING_TOKENS
	then
		return true
	end

	const pos = State.Root.Position
	local best: Types.MarkData?
	local best_distance = math.huge
	for id in Items.PreciseMark do
		const mark = Items.Mark[id]
		if not mark or GetField(mark.Position, mark, Items.Mark, id) ~= field then
			continue
		end
		const dx, dz = mark.Position.X - pos.X, mark.Position.Z - pos.Z
		const distance = dx * dx + dz * dz
		if distance < best_distance then
			best = mark
			best_distance = distance
		end
	end
	if not best then
		return true
	end

	const radius = math.max(best.Radius - EDGE, 2)
	context.Origin = best.Position
	context.Range = radius

	if best_distance <= radius * radius or context.Avoid and Hit(context.Avoid, pos, best.Position) then
		return true
	end
	return FarmParticle(best.Position, math.max(radius * 0.6, 2))
end, { "NoFarm", "Range", "Origin" })

const function refresh()
	Manager.EnabledTasks.markstand = StateConfig.precise_mark_stand or nil
end
refresh()
Config.Subscribe("precise_mark_stand", refresh)
return nil

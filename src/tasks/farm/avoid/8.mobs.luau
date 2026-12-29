-- Goes on farming while a mob is after the player, but out of its reach, until the bees are done with it.
const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State
const State = require("@s/state")
const Items = require("@s/listeners/state").Items
const Field = require("@s/movement/field")
const Chasing = require("@s/features/chasing")
const Escape = require("@s/features/bee_escape")

Manager.Add("avoidmobs", function(context)
	const field = State.FieldName
	if not field or not next(Items.Mob) or Field.Find(State.Root.Position) ~= field then
		return true
	end
	const mobs = Chasing()
	if not mobs then
		return true
	end

	--paths and tokens after this one lead around them
	const avoid = context.Avoid or {}
	context.Avoid = avoid
	for root, radius in mobs do
		avoid[root] = math.max(avoid[root] or 0, radius)
	end

	const direction = Escape(State.Root.Position, field, avoid)
	if direction then
		State.Humanoid:Move(direction, false)
		return false
	end
	return true
end, true, { "IgnoreField", "IgnoreAvoidMobs" })

const function refresh()
	Manager.EnabledTasks.avoidmobs = StateConfig.avoid_mobs or nil
end
refresh()
Config.OnChange("avoid_mobs", refresh)
return nil

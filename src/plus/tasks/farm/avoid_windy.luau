const Types = require("@s/types")
const Manager = require("@s/core/manager")
const State = require("@s/state")
const StateConfig = require("@s/core/config").State
const Items = require("@s/listeners/state").Items
const FindField = require("@s/movement/field").Find
const KeepAway = require("@s/plus/keep_away").Away

--- Its hit reaches 4.5 studs, but it jumps
const RADIUS = 14

--- A Windy Bee that is not fought, or comes in the middle of a boost, still hits. So the farming goes on further away
--- from it. A death would also end every stack of a boost.
Manager.Add("avoid_windy", function(context)
	const field = State.FieldName
	if not StateConfig.avoid_mobs or not field or next(Items.WindyMob) == nil then
		return true
	end
	if context.Dodge then
		return true
	end
	const here = FindField(State.Root.Position) == field
	for model in Items.WindyMob do
		const root = model:FindFirstChild("HumanoidRootPart")
		if not model.Parent or not root or not root:IsA("BasePart") or FindField(root.Position) ~= field then
			continue
		end
		const avoid: Types.AvoidMap = context.Avoid or {}
		if avoid[root] then
			--the fight does this itself
			continue
		elseif here and not KeepAway(root, RADIUS) then
			return false
		end
		avoid[root] = RADIUS
		context.Avoid = avoid
	end
	return true
end, { "NoField" })
Manager.EnabledTasks.avoid_windy = true
return nil

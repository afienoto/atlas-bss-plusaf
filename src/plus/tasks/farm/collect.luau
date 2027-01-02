const Manager = require("@s/core/manager")
const State = require("@s/state")
const StateConfig = require("@s/core/config").State
const Red = require("@s/plus/red")
const Plan = require("@s/plus/farm_plan")
const AnyLob = require("@s/plus/quest_wants").AnyLob

--- Targets, falling things, lobs, tokens and what lies around, in one way. The tasks after this one do what is left.
Manager.Add("collect", function(context)
	const field = State.FieldName
	if not field then
		return false
	elseif not context.Planned then
		return true
	end
	const ok, walked = Plan.Run(context, field, {
		Targets = Red.WantsPrecise(),
		Tokens = context.PlannedTokens,
		Lobs = StateConfig.lobs or AnyLob(),
		Rest = true,
	})
	return if ok and walked then "again" else ok
end)
Manager.EnabledTasks.collect = true
return nil

const Manager = require("@s/core/manager")
const StateConfig = require("@s/core/config").State
const InCharge = require("@s/plus/farm_plan").InCharge

--- Says which of the following tasks are not needed, because "collect" does all of it in one way
Manager.Add("plan", function(context)
	const precise = context.Precise
	if InCharge(context) and not (precise and precise.Action == "Purple") then
		context.Planned = true
		--inside of balloons and marks there is a task for the tokens
		context.PlannedTokens = not StateConfig.balloons and not StateConfig.marks
	end
	return true
end)
Manager.EnabledTasks.plan = true
return nil

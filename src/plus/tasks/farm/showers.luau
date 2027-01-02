const Manager = require("@s/core/manager")
const State = require("@s/state")
const Red = require("@s/plus/red")
const Plan = require("@s/plus/farm_plan")
const Hint = require("@s/plus/showers").Hint

const Bucket = require("@s/listeners/state").Items.Shower

--- Falling stars, with the Precise targets that are on the way
Manager.Add("showers", function(context)
	if not next(Bucket) and not Hint() then
		Manager.EnabledTasks.showers = nil
		return true
	end

	const field = State.FieldName
	if not field then
		return false
	end
	const ok, walked = Plan.Run(context, field, { Targets = Red.WantsPrecise() })
	return if ok and walked then "again" else ok
end, { "NoFarm", "NoWait", "Planned" })
return nil

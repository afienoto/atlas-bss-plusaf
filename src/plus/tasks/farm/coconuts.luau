const Manager = require("@s/core/manager")
const State = require("@s/state")
const Red = require("@s/plus/red")
const Plan = require("@s/plus/farm_plan")
const Coconuts = require("@s/plus/coconuts")

const Bucket = require("@s/listeners/state").Items.Coconut

--- Falling coconuts, in the moment they come down. What is on the way is collected before that.
Manager.Add("coconuts", function(context)
	if not next(Bucket) then
		Manager.EnabledTasks.coconuts = nil
		return true
	end

	const field = State.FieldName
	if not field then
		return false
	elseif not Coconuts.Wanted() then
		return true
	end
	const ok, walked = Plan.Run(context, field, { Targets = Red.WantsPrecise() })
	return if ok and walked then "again" else ok
end, { "NoFarm", "NoWait", "Planned" })
return nil

const Manager = require("@s/core/manager")
const State = require("@s/state")
const Red = require("@s/plus/red")
const Plan = require("@s/plus/farm_plan")
const Coconuts = require("@s/plus/coconuts")

const Bucket = require("@s/listeners/state").Items.ComboCoconut

--- Combo Coconuts fall again and again when they are caught, and the first time only in their blue middle
Manager.Add("combo", function(context)
	if not next(Bucket) then
		Manager.EnabledTasks.combo = nil
		return true
	end

	const field = State.FieldName
	if not field then
		return false
	elseif not Coconuts.ComboWanted() then
		return true
	end
	const ok, walked = Plan.Run(context, field, Red.WantsPrecise())
	return if ok and walked then "again" else ok
end, { "NoFarm", "NoWait" })
return nil

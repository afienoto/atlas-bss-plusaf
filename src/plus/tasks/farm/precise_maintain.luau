const Manager = require("@s/core/manager")

--- Atlas walks to targets before anything else while Precision needs them. Here they are worth more in the plan then,
--- so what is on the way is not left behind.
Manager.Add("precise_maintain", function()
	Manager.EnabledTasks.precise_maintain = nil
	return true
end, { "NoFarm" })
return nil

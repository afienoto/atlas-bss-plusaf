const Manager = require("@s/core/manager")
const StateConfig = require("@s/core/config").State
const Star = require("@s/features/stars")

Manager.Add("interrupt", function(context)
	if Star() then
		context.Passive = true
	end
	return true
end)

Manager.EnabledTasks.interrupt = StateConfig.scorching or StateConfig.pop_star or StateConfig.gummy_star or nil
return nil

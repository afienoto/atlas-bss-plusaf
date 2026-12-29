const Tasks = require("@s/core/tasks")
const StateConfig = require("@s/core/config").State
const Updates = require("@s/features/updates")

const HOUR = 3600

Tasks.Add("updates", function()
	--the start is busy enough
	task.wait(20)
	while true do
		if StateConfig.update_check then
			Updates.Check()
		end
		task.wait(HOUR)
	end
end)
return true

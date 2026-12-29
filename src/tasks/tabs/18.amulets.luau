const Tasks = require("@s/core/tasks")
const Amulets = require("@s/features/amulets")

--- The window ignores clicks for half a second after it opens
const DELAY = 1

Tasks.Add("amulets", function()
	while true do
		task.wait(1)
		if Amulets.Offer() then
			task.wait(DELAY)
			Amulets.Answer()
			task.wait(2)
		end
	end
end)
return true

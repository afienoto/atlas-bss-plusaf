const Tasks = require("@s/core/tasks")
const TabOpen = require("@s/library/tab_open")
const GetUpdateEvent = require("@s/core/config").GetUpdateEvent

const GetPlanters = require("@s/remotes").GetPlanters
const GetPlanterText = require("@s/features/planters/timer")

const updates = {
	GetUpdateEvent("planter_timer1"),
	GetUpdateEvent("planter_timer2"),
	GetUpdateEvent("planter_timer3"),
}

Tasks.Add("planter_timers", function()
	while true do
		if not TabOpen("Planters") then
			task.wait(0.5)
			continue
		end
		const planters = GetPlanters()

		for index, update in updates do
			const planter = planters[index]
			update(if planter then GetPlanterText(planter) else `Planter {index}: 0?`)
		end

		task.wait(1)
	end
end)

return true

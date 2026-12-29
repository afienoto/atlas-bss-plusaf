-- Stops farming after a chosen time, for a phone that is left alone at night.
const Tasks = require("@s/core/tasks")
const Config = require("@s/core/config")
const StateConfig = Config.State
const State = require("@s/state")

Tasks.Add("stop_timer", function()
	local farmed = 0
	local last = os.clock()
	while true do
		task.wait(5)
		const now = os.clock()
		const passed = now - last
		last = now
		if not StateConfig.autofarm then
			--starting again is a new count
			farmed = 0
			continue
		end
		farmed += passed

		const hours = StateConfig.stop_after
		if hours > 0 and farmed >= hours * 3600 then
			farmed = 0
			Config.Set("autofarm", false)
			State.Context.Cancelled = true
			const console = assert(State.Console)
			console.Log(`Stopped after {hours} hours, like you chose on Home`)
			const notify = State.Notify
			if notify then
				notify("Stop Timer", `Stopped after {hours} hours`, { Type = "info", Persistent = true })
			end
		end
	end
end)
return true

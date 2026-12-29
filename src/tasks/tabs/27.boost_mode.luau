-- Runs the boost the player started, and shows on Home what it does or would use.
const Tasks = require("@s/core/tasks")
const Config = require("@s/core/config")
const Errors = require("@s/core/errors")
const TabOpen = require("@s/library/tab_open")
const Mode = require("@s/features/boost_mode")

const STEP_SECONDS = 0.5
const LINES = 4

const function show()
	const lines = Mode.Lines(Config.State.boost_level)
	for i = 1, LINES do
		const update = Config.GetUpdateEvent(`boost_line{i}`)
		if update then
			update(lines[i] or "")
		end
	end
end

Tasks.Add("boost_mode", function()
	while true do
		const ok, message = pcall(Mode.Step)
		if not ok then
			Errors.Record("boost mode", tostring(message))
		end
		if TabOpen("Home") then
			const fine, problem = pcall(show)
			if not fine then
				Errors.Record("boost lines", tostring(problem))
			end
		end
		task.wait(STEP_SECONDS)
	end
end)
return true

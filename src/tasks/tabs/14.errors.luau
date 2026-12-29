const Tasks = require("@s/core/tasks")
const Errors = require("@s/core/errors")
const TabOpen = require("@s/library/tab_open")
const GetUpdateEvent = require("@s/core/config").GetUpdateEvent

Tasks.Add("errors_label", function()
	while true do
		const update = GetUpdateEvent("errors_count")
		if update and TabOpen("Settings") then
			const count = Errors.Count()
			update(if count == 0 then "No errors" else `{count} different errors since the start`)
		end
		task.wait(1)
	end
end)

return true

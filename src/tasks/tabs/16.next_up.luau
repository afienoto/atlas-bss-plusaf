const Tasks = require("@s/core/tasks")
const GetUpdateEvent = require("@s/core/config").GetUpdateEvent
const TabOpen = require("@s/library/tab_open")
const FormatTime = require("@s/utils/format").FormatTime
const NextUp = require("@s/features/next_up")

const LINES = 5

const function set_label(id: string, text: string)
	const update = GetUpdateEvent(id)
	if update then
		update(text)
	end
end

Tasks.Add("next_up_labels", function()
	while true do
		if TabOpen("Home") then
			const ok, ready, coming = pcall(NextUp)
			if ok then
				set_label("next_ready", if #ready > 0 then `Ready: {table.concat(ready, ", ")}` else "Nothing is ready")
				for i = 1, LINES do
					const item = coming[i]
					set_label(`next_up{i}`, if item then `{FormatTime(item.Left)}  {item.Name}` else "")
				end
			end
			--every look asks the game about all toys
			task.wait(2)
		end
		task.wait(1)
	end
end)

return true

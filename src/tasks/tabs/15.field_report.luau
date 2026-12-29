const Tasks = require("@s/core/tasks")
const Config = require("@s/core/config")
const TabOpen = require("@s/library/tab_open")
const FormatNum = require("@s/utils/format").FormatNum
const Report = require("@s/features/field_report")

const LINES = 5

const function update_labels()
	const lines = Report.Lines()
	for i = 1, LINES do
		const update = Config.GetUpdateEvent(`field_report{i}`)
		const line = lines[i]
		if update then
			update(
				if line
					then `{i}. {line.Name}: {FormatNum(line.Rate)}/min{if line.Known then "" else " (still measuring)"}`
					elseif i == 1 then "Farm for a minute to see the first field"
					else ""
			)
		end
	end
end

Tasks.Add("field_report_labels", function()
	while true do
		if TabOpen("Farming") then
			update_labels()
		end
		task.wait(1)
	end
end)

Config.OnChange("field_report_clear", function()
	Report.Clear()
	update_labels()
end)

return true

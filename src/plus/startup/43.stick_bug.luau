-- When the free Stick Bug Challenge is ready, in the Combat tab.
const Tasks = require("@s/core/tasks")
const Config = require("@s/core/config")
const TabOpen = require("@s/plus/tab_open")
const StickBug = require("@s/plus/stick_bug")
const FormatTime = require("@s/utils/format").FormatTime

const function text(): string
	const left = StickBug.Left()
	if left then
		return `A challenge runs: {FormatTime(left)} left`
	end
	const free = StickBug.FreeEntry()
	return if not free
		then "Free challenge: needs his Translator"
		elseif free <= 0 then "Free challenge: ready"
		else `Free challenge: {FormatTime(free)}`
end

Tasks.Add("stick_label", function()
	while true do
		const update = Config.GetUpdateEvent("stick_line")
		if update and TabOpen("Combat") then
			pcall(function()
				update(text())
			end)
		end
		task.wait(1)
	end
end)

return true

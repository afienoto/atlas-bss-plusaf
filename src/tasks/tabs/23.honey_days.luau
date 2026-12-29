-- How much honey was made on every day, kept between sessions on this device.
const Tasks = require("@s/core/tasks")
const State = require("@s/state")
const Config = require("@s/core/config")
const Format = require("@s/utils/format")
const Core = require("@s/features/honey_days_core")

const Services = require("@s/services")
const HttpService = Services.HttpService
const Player = Services.LocalPlayer

const PATH = `atlas/_honey_{Player.UserId}.json`
const SAVE_SECONDS = 60
const LINES = 7

const days: Core.Days = {}
do
	const ok, saved = pcall(function()
		return if isfile(PATH) then HttpService:JSONDecode(readfile(PATH)) else nil
	end)
	for day, honey in if ok and type(saved) == "table" then saved else {} do
		if type(day) == "string" and string.find(day, "^%d+%-%d+%-%d+$") and tonumber(honey) then
			Core.Add(days, day, tonumber(honey) :: number)
		end
	end
end

const function save()
	pcall(function()
		if not isfolder("atlas") then
			makefolder("atlas")
		end
		writefile(PATH, HttpService:JSONEncode(days))
	end)
end

const function show()
	const list = Core.Latest(days, LINES)
	const today = Config.GetUpdateEvent("home_today")
	if today then
		today(`Today: {Format.FormatNum(days[os.date("%Y-%m-%d") :: string] or 0)}`)
	end
	for i = 1, LINES do
		const set = Config.GetUpdateEvent(`honey_day{i}`)
		const line = list[i]
		if set then
			set(if line then `{line.Day}: {Format.FormatNum(line.Honey)}` elseif i == 1 then "Nothing yet" else "")
		end
	end
end

Tasks.Add("honey_days", function()
	const honey = Player.CoreStats.Honey
	local last = honey.Value
	local saved_at = os.clock()
	local dirty = false
	while true do
		const now = honey.Value
		--spending is not a loss of what was made
		if now > last then
			Core.Add(days, os.date("%Y-%m-%d") :: string, now - last)
			dirty = true
		end
		last = now

		const tab = State.SelectedTab
		if tab and tab.Name == "Home" then
			show()
		end
		if dirty and os.clock() - saved_at >= SAVE_SECONDS then
			saved_at = os.clock()
			dirty = false
			save()
		end
		task.wait(2)
	end
end)
return true

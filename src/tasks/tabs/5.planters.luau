const Tasks = require("@s/core/tasks")
const TabOpen = require("@s/library/tab_open")
const Config = require("@s/core/config")
const StateConfig = Config.State
const State = require("@s/state")

const Planters = require("@s/features/planters")
const Tracker = require("@s/features/planters/tracker")
const PlanterText = require("@s/features/planters/timer")
const Nectar = require("@s/features/planters/nectar")
const Nectars = require("@s/utils/constants/planters/nectars")

const SAMPLE_INTERVAL = 5
const LINES = 3

const function set_label(id: string, text: string)
	const update = Config.GetUpdateEvent(id)
	if update then
		update(text)
	end
end

const function update_labels()
	const list = Tracker.List()
	for i = 1, LINES do
		const info = list[i]
		set_label(`planter_timer{i}`, if info then PlanterText(info) else `Planter {i}: empty`)
		set_label(
			`planter_info{i}`,
			if info then `{info.Nectar or "No"} nectar{if info.Smoking then ", smoking" else ""}` else ""
		)
	end

	const coming = Nectar.Coming()
	for _, name in Nectars do
		const hours = Planters.GetNectarHours(name)
		const more = coming[name] or 0
		const text = if more > 0 then string.format(", %.1f h growing", more) else ""
		set_label(`nectar_{string.lower(name)}`, `{name}: {string.format("%.1f", hours)} h{text}`)
	end

	local next_text = ""
	if StateConfig.planters_enabled and StateConfig.planters_method == "Nectar" then
		const planter, field, nectar = Nectar.Next()
		next_text = if planter then `Next: {planter} in {field} ({nectar})` else "Next: nothing to plant now"
	end
	set_label("planter_next", next_text)
end

const announced: { [number]: boolean? } = {}

const function announce()
	for _, info in Tracker.List() do
		if info.Left > 0 then
			announced[info.ID] = nil
		elseif not announced[info.ID] then
			announced[info.ID] = true
			const notify = State.Notify
			if notify then
				notify("Planter Ready", `{info.Name} in {info.Field}`, { Type = "success", Duration = 10 })
			end
		end
	end
end

Tasks.Add("planter_tracker", function()
	while true do
		Tracker.Sample()
		if StateConfig.planters_notify then
			announce()
		end
		task.wait(SAMPLE_INTERVAL)
	end
end)

Tasks.Add("planter_timers", function()
	while true do
		if TabOpen("Planters") then
			--a planter can disappear while it is read
			pcall(update_labels)
			task.wait(1)
		else
			task.wait(0.5)
		end
	end
end)

return true

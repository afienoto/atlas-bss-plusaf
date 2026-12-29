-- The short lines on Home: what is done now, the best advice for the hive and the closest combo.
const Tasks = require("@s/core/tasks")
const Config = require("@s/core/config")
const State = require("@s/state")
const TabOpen = require("@s/library/tab_open")
const Hive = require("@s/features/hive")
const Combos = require("@s/features/beesmas/combos")
const Describe = require("@s/features/beesmas/combos_core").Describe

const HIVE_SECONDS = 30

const function set_label(id: string, text: string)
	const update = Config.GetUpdateEvent(id)
	if update then
		update(text)
	end
end

const function read_hive()
	const ok, summary, advice = pcall(Hive.Read)
	if not ok then
		set_label("home_tip", "Your hive could not be read")
		return
	end
	set_label("home_tip", if advice[1] then `{summary.Color} hive. {advice[1]}` else `{summary.Color} hive, looks good`)

	const fine, combos = pcall(Combos.Summarize)
	const plan = if fine and combos then combos.Suggested[1] else nil
	set_label("home_combo", if plan then `Best combo: {Describe(plan)}` else "")
end

Tasks.Add("home_lines", function()
	local next_hive = 0
	while true do
		if TabOpen("Home") then
			const running = Config.State.autofarm
			set_label("home_status", if running then `Now: {State.StatusText or "starting"}` else "Stopped")
			if os.clock() >= next_hive then
				next_hive = os.clock() + HIVE_SECONDS
				read_hive()
			end
		end
		task.wait(0.5)
	end
end)
return true

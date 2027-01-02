-- The short lines on Home: what is done now, the best advice for the hive and the closest combo.
const Tasks = require("@s/core/tasks")
const Config = require("@s/core/config")
const Errands = require("@s/plus/errands")
const State = require("@s/state")
const TabOpen = require("@s/plus/tab_open")
const Hive = require("@s/plus/hive")
const FarmCheck = require("@s/plus/farm_check")
const Combos = require("@s/plus/beesmas/combos")
const Describe = require("@s/plus/beesmas/combos_core").Describe
const History = require("@s/plus/boost_history")

const BOOST_LINES = 4

const HIVE_SECONDS, CHECK_SECONDS = 30, 5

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

	const known, name, progress = pcall(Hive.ReadGoal, Config.State.hive_goal)
	set_label("home_goal", if known then `{name}: {progress.Have} of {progress.Total} bees, more on Hive` else "")

	const fine, combos = pcall(Combos.Summarize, false)
	const plan = if fine and combos then combos.Suggested[1] else nil
	set_label("home_combo", if plan then `Best combo: {Describe(plan)}` else "")
end

const function show_boosts()
	const boosts = History.List()
	for i = 1, if #boosts > 0 then BOOST_LINES else 0 do
		set_label(`boost_last{i}`, if boosts[i] then History.Line(boosts[i], true) else "")
	end
end

const function show_check()
	const ok, numbers, advice = pcall(FarmCheck.Read)
	if not ok then
		return
	end
	set_label("check_line1", numbers[1] or "")
	set_label("check_line2", numbers[2] or "")
	const wait = FarmCheck.Wait()
	set_label(
		"check_line3",
		if not advice
			then `Advice in {math.ceil(wait / 60)} minutes of farming`
			elseif #advice == 0 then "Nothing stands out, it goes well"
			else `{#advice} things can be better`
	)
end

Tasks.Add("home_lines", function()
	local next_hive = 0
	local next_check = 0
	while true do
		if TabOpen("Farming") then
			set_label("errands_line", Errands.Describe())
		end
		if TabOpen("Home") then
			set_label("home_errands", if Config.State.autofarm then Errands.Describe() else "")
			const running = Config.State.autofarm
			set_label("home_config", `Config: {State.ActiveConfig}`)
			set_label("home_status", if running then `Now: {State.StatusText or "starting"}` else "Stopped")
			if os.clock() >= next_check then
				next_check = os.clock() + CHECK_SECONDS
				show_check()
				show_boosts()
			end
			if os.clock() >= next_hive then
				next_hive = os.clock() + HIVE_SECONDS
				read_hive()
			end
		end
		task.wait(0.5)
	end
end)
return true

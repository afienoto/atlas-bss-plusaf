const Tasks = require("@s/core/tasks")
const Config = require("@s/core/config")
const State = require("@s/state")
const TabOpen = require("@s/library/tab_open")
const Hive = require("@s/features/hive")
const Combos = require("@s/features/beesmas/combos")
const Describe = require("@s/features/beesmas/combos_core").Describe

const ADVICE_LINES = 6
const INTERVAL = 5

const function set_label(id: string, text: string)
	const update = Config.GetUpdateEvent(id)
	if update then
		update(text)
	end
end

const function read(): ({ string }, string)
	const summary, advice = Hive.Read()
	const colors = summary.Colors
	set_label("hive_color", `{summary.Color} hive: {colors.Red} red, {colors.Blue} blue, {colors.White} white bees`)
	set_label(
		"hive_levels",
		`Levels: average {string.format("%.1f", summary.Average)}, from {summary.Lowest} to {summary.Highest}`
	)
	set_label("hive_gifted", `Gifted: {summary.Gifted} of {summary.Bees}, mutated: {summary.Mutated}`)

	local active = "Hive Combos are not in the game now"
	const ok, combos = pcall(Combos.Summarize)
	if ok and combos then
		active = if #combos.Active > 0 then `Combos: {table.concat(combos.Active, ", ")}` else "No Hive Combo active"
		const plan = combos.Suggested[1]
		if plan then
			table.insert(advice, `Best Hive Combo to build: {Describe(plan)}`)
		end
	end
	set_label("hive_combos", active)
	return advice, summary.Color
end

const function update()
	const advice = read()
	for i = 1, ADVICE_LINES do
		const text = advice[i]
		set_label(
			`hive_advice{i}`,
			if text then `{i}. {text}` elseif i == 1 then "Nothing, your hive looks good" else ""
		)
	end
end

Tasks.Add("hive_labels", function()
	while true do
		if TabOpen("Hive") then
			--the hive can be replaced while it is read
			const ok = pcall(update)
			if not ok then
				set_label("hive_color", "Could not read your hive")
			end
			task.wait(INTERVAL)
		else
			task.wait(0.5)
		end
	end
end)

Config.OnChange("hive_read", function()
	const advice, color = read()
	const lines = {}
	for i, text in advice do
		lines[i] = `{i}. {text}`
	end
	const notify = assert(State.Notify)
	notify(
		`{color} hive`,
		if #lines > 0 then table.concat(lines, "\n") else "Nothing to improve found",
		{ Type = "info", Persistent = true }
	)
end)

for _, color in { "Red", "Blue", "White" } do
	Config.OnChange(`hive_setup_{string.lower(color)}`, function()
		const count, reason = Hive.Apply(color)
		const notify = assert(State.Notify)
		notify(
			"Farming Setup",
			reason or `Changed {count} options for a {color} hive. Undo Setup puts yours back`,
			{ Type = if reason then "info" else "success", Duration = 8 }
		)
	end)
end

Config.OnChange("hive_undo", function()
	const count = Hive.Undo()
	const notify = assert(State.Notify)
	notify(
		"Farming Setup",
		if count then `Put back {count} options` else "There is no setup to undo",
		{ Type = if count then "success" else "info" }
	)
end)

return true

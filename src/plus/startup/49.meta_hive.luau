-- The Meta Hive page: how far the hive is from one of the guides, and many combos in one hive.
const Config = require("@s/core/config")
const Tasks = require("@s/core/tasks")
const State = require("@s/state")
const TabOpen = require("@s/plus/tab_open")
const Hive = require("@s/plus/hive")
const Steps = require("@s/plus/hive_goal_core").Steps
const Goals = require("@s/plus/constants/hive_goals")
const Combos = require("@s/plus/beesmas/combos")
const Layout = require("@s/plus/hive_layout")

const STEP_LINES, CHANGE_LINES, BEEQUIP_LINES, COMBO_LINES = 7, 6, 11, 10
const SHORT, WHOLE = 4, 50
const INTERVAL = 10
const GIVES = 2

const function set_label(id: string, value: any)
	const update = Config.GetUpdateEvent(id)
	if update then
		(update :: any)(value)
	end
end

const function tell(title: string, lines: { string }, empty: string)
	const notify = State.Notify
	if notify then
		const text = if #lines > 0 then table.concat(lines, "\n") else empty
		notify(title, text, { Type = "info", Persistent = #lines > 0 })
	end
end

const function update_goal()
	const name, progress = Hive.ReadGoal(Config.State.hive_goal)
	const goal = Goals.Goals[name]
	set_label("goal_have", `{name}: you have {progress.Have} of {progress.Total} bees of it`)
	set_label("goal_about", goal.About)

	const steps = Steps(progress, SHORT, false)
	for i = 1, STEP_LINES do
		set_label(`goal_step{i}`, steps[i] or (if i == 1 then "Nothing, you have all of it" else ""))
	end
	for i = 1, CHANGE_LINES do
		const change = progress.Changes[i]
		set_label(
			`goal_change{i}`,
			if change
				then `{change.Type} {change.Level} (column {change.X}, row {change.Y}) to {change.With}`
				elseif i == 1 then "No bee has to go"
				else ""
		)
	end
	const beequips = Goals.Guides[goal.Color].Beequips
	for i = 1, BEEQUIP_LINES do
		const entry = beequips[i]
		set_label(
			`goal_beequip{i}`,
			if entry
				then `{entry.Name} on {table.concat(entry.On, " or ")}: {entry.Want}`
				elseif i == 1 then "No list for this color"
				else ""
		)
	end
end

Tasks.Add("meta_hive", function()
	while true do
		if TabOpen("Hive") then
			if not pcall(update_goal) then
				set_label("goal_have", "Could not read your hive")
			end
			task.wait(INTERVAL)
		else
			task.wait(1)
		end
	end
end)

Config.OnChange("hive_goal", function()
	pcall(update_goal)
end)

Config.OnChange("goal_read", function()
	const ok, name, progress = pcall(Hive.ReadGoal, Config.State.hive_goal)
	if not ok then
		tell("Meta Hive", {}, "Could not read your hive")
		return
	end
	tell(`{name}: {progress.Have} of {progress.Total}`, Steps(progress, WHOLE, true), "You have all of it")
end)

--- What a combo gives in one line, without the first reward
const function gives(name: string): string
	const texts = {}
	for _, text in Combos.Gives(name) do
		if #texts < GIVES and not string.find(text, "^First time") then
			table.insert(texts, text)
		end
	end
	return table.concat(texts, ", ")
end

const function show_layout(reason: string?)
	const current = Layout.Current()
	const layout = if current then current.Layout else nil
	if current and layout then
		const count = #layout.Combos
		set_label(
			"layout_text1",
			`{if current.Goal then `{current.Goal}, ` else ""}{count} {if count == 1 then "combo" else "combos"}, `
				.. `{#layout.Swaps} swaps. + is another bee than now`
		)
		set_label("layout_text2", if #layout.Lost > 0 then `Stops: {table.concat(layout.Lost, ", ")}` else "")
		set_label("layout_map", Combos.LayoutPicture(layout, current.New))
	else
		set_label("layout_text1", reason or "Press it to fit many combos into one hive.")
		set_label("layout_text2", "")
		set_label("layout_map", Combos.Picture(nil))
	end
	for i = 1, COMBO_LINES do
		const combo = if layout then layout.Combos[i] else nil
		set_label(
			`layout_combo{i}`,
			if combo
				then `{combo.Name}{if Combos.IsGuide(combo.Name) then " (new)" else ""}: {gives(combo.Name)}`
				else ""
		)
	end
end

Config.OnChange("layout_find", function()
	set_label("layout_text1", "Looking...")
	const _, reason = Layout.Find()
	pcall(show_layout, reason)
end)

Config.OnChange("layout_show", function()
	const current = Layout.Current()
	const lines = {}
	for i, swap in if current then current.Layout.Swaps else {} do
		lines[i] = `{i}. {swap.Bee} Bee: column {swap.FromX}, row {swap.FromY} to column {swap.ToX}, row {swap.ToY}`
	end
	tell("Whole Hive", lines, if current then "Nothing has to move" else "Press Find The Best Layout first")
end)

return true

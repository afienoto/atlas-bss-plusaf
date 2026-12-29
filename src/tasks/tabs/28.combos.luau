-- The Combos page of the Hive tab: what runs, what to build next and why, and the picture of the swaps.
const Types = require("@s/types")
const Tasks = require("@s/core/tasks")
const Config = require("@s/core/config")
const State = require("@s/state")
const TabOpen = require("@s/library/tab_open")
const Combos = require("@s/features/beesmas/combos")
const Core = require("@s/features/beesmas/combos_core")
const Value = require("@s/features/beesmas/combo_value")

const PLAN_LINES, TIP_LINES, GIVE_LINES = 5, 10, 3
const INTERVAL = 30
const BEST = "Best Suggestion"

const function set_label(id: string, value: any)
	const update = Config.GetUpdateEvent(id)
	if update then
		(update :: any)(value)
	end
end

local summary: Types.ComboSummary?

--- The combo that is chosen in the maker, or the best suggestion
const function picked(): (Types.ComboPlan?, string?)
	const current = summary
	if not current then
		return nil, "Hive Combos are not in the game now"
	end
	const name = Config.Values.combo_pick
	if type(name) ~= "string" or name == BEST then
		const best = current.Suggested[1]
		return best, if best then nil else "Discover a combo first, then it can be built here"
	elseif table.find(current.Active, name) then
		return nil, `{name} is active already`
	end
	for _, plan in current.Plans do
		if plan.Name == name then
			return plan, nil
		end
	end
	return nil, `{name} does not fit next to your active combos`
end

const function grade(name: string): string
	return Value.GradeText[Value.Grade(Combos.Score(name))]
end

const function describe(plan: Types.ComboPlan): string
	return Core.Describe(plan) .. (if Combos.IsGuide(plan.Name) then " (new)" else "")
end

const function show_maker()
	const plan, reason = picked()
	const lines = if plan then Combos.Gives(plan.Name) else {}
	set_label("combo_pick_name", if plan then describe(plan) else reason or "")
	set_label("combo_pick_grade", if plan then `{plan.Name}: {grade(plan.Name)}` else "")
	for i = 1, GIVE_LINES do
		set_label(`combo_gives{i}`, lines[i] or "")
	end
	set_label("combo_map", Combos.Picture(plan))
end

const function update()
	const ok, result = pcall(Combos.Summarize)
	summary = if ok then result else nil
	const current = summary
	if not current then
		set_label("combo_known", if ok then "Hive Combos are not in the game now" else "Could not read your hive")
		return
	end

	const swappers = Combos.Swappers()
	set_label("combo_swappers", if swappers then `Slot Swappers: {swappers}` else "")
	set_label("combo_known", `Discovered: {current.Known} of {current.Total}`)
	set_label(
		"combo_active",
		if #current.Active > 0 then `Active: {table.concat(current.Active, ", ")}` else "None active"
	)

	for i = 1, PLAN_LINES do
		const plan = current.Suggested[i]
		set_label(
			`combo_plan{i}`,
			if plan
				then `{i}. {describe(plan)}, {grade(plan.Name)}`
				elseif i == 1 then "Nothing to suggest, discover a combo first"
				else ""
		)
	end

	const tips = Combos.Undiscovered()
	for i = 1, TIP_LINES do
		const tip = tips[i]
		set_label(
			`combo_tip{i}`,
			if tip
				then `{tip.Name}: {if #tip.Missing > 0
					then `needs {table.concat(tip.Missing, ", ")}`
					else "you have the bees"}`
				elseif i == 1 then "Nothing for the color of your hive"
				else ""
		)
	end
	show_maker()
end

Tasks.Add("combos", function()
	local next_update = 0
	while true do
		if TabOpen("Hive") or not summary then
			if os.clock() >= next_update then
				next_update = os.clock() + INTERVAL
				pcall(update)
			end
		else
			--look again at once when the tab is opened
			next_update = 0
		end
		task.wait(1)
	end
end)

const function tell(title: string, lines: { string }, empty: string)
	const notify = State.Notify
	if notify then
		notify(
			title,
			if #lines > 0 then table.concat(lines, "\n") else empty,
			{ Type = "info", Persistent = #lines > 0 }
		)
	end
end

Config.OnChange("combo_refresh", function()
	pcall(update)
end)
Config.OnChange("combo_pick", function()
	pcall(show_maker)
end)

Config.OnChange("combo_explain", function()
	const lines = {}
	const current = summary
	for i = 1, PLAN_LINES do
		const plan = if current then current.Suggested[i] else nil
		if plan then
			table.insert(lines, `{i}. {describe(plan)}, {grade(plan.Name)}`)
			for _, text in Combos.Gives(plan.Name) do
				table.insert(lines, `    {text}`)
			end
		end
	end
	tell("Combo Suggestions", lines, "No combo to suggest")
end)

Config.OnChange("combo_show", function()
	const plan, reason = picked()
	if not plan then
		tell("Combo Maker", {}, reason or "No combo to show")
		return
	end
	const lines = {}
	for i, swap in plan.Swaps do
		table.insert(
			lines,
			`{i}. {swap.Bee} Bee: column {swap.FromX}, row {swap.FromY} to column {swap.ToX}, row {swap.ToY}`
		)
	end
	if #plan.Missing > 0 then
		table.insert(lines, `Missing: {table.concat(plan.Missing, ", ")}`)
	end
	if plan.LowLevel > 0 then
		table.insert(lines, `Bees below the needed level: {plan.LowLevel}`)
	end
	tell(plan.Name, lines, "Nothing has to move")
end)

Config.OnChange("combo_tips_read", function()
	const lines = {}
	for _, entry in Combos.Undiscovered() do
		const tip = entry.Tip
		table.insert(
			lines,
			`{tip.Name}: {tip.Gives}. Bees: {table.concat(tip.Bees, ", ")}`
				.. (if tip.Gifted then ", all gifted" else "")
				.. (if tip.Mutation then `, with {tip.Mutation} mutations` else "")
				.. (if tip.Shape then `. {tip.Shape}` else "")
				.. (if Combos.IsGuide(tip.Name) then ". The Combo Maker can build it" else "")
				.. (
					if #entry.Missing > 0
						then `. You need {table.concat(entry.Missing, ", ")}`
						else ". You have the bees"
				)
		)
	end
	if #lines > 0 then
		table.insert(lines, "From player guides, the game shows the bees only after the discovery.")
	end
	tell("Worth Discovering", lines, "Nothing to tell for the color of your hive")
end)

return true

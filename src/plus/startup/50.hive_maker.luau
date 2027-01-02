-- The Hive Maker page: what to change next, and the picture of it.
const Config = require("@s/core/config")
const Tasks = require("@s/core/tasks")
const State = require("@s/state")
const TabOpen = require("@s/plus/tab_open")
const Maker = require("@s/plus/hive_maker")
const Combos = require("@s/plus/beesmas/combos")
const Errors = require("@s/plus/errors")
const AutoJelly = require("@s/plus/auto_jelly")
const Beequips = require("@s/plus/beequips")

const LINES, COMBO_LINES, BEEQUIP_LINES, MUTATION_LINES = 8, 5, 8, 4
const INTERVAL = 10

const function set_label(id: string, value: any)
	const update = Config.GetUpdateEvent(id)
	if update then
		(update :: any)(value)
	end
end

const function update()
	const look = Maker.Look()
	set_label("maker_goal", `{look.Goal}: {look.Have} of {look.Total} bees. {Maker.Problem(look) or "You can start"}`)
	const lines = Maker.Advice(look)
	for i = 1, LINES do
		set_label(`maker_line{i}`, if lines[i] then `{i}. {lines[i]}` else "")
	end
	set_label("maker_map", Combos.LayoutPicture({ Hive = look.Hive, Combos = {} } :: any, look.New))

	const combos = Maker.CombosToMake(COMBO_LINES)
	for i = 1, COMBO_LINES do
		const change = combos[i]
		const text = if change
			then `{change.Name}: {Maker.Describe(change.Steps[1], 2)}{if #change.Steps > 1
				then ` and {#change.Steps - 1} more`
				else ""}, {change.Swaps} swaps. {Combos.Gives(change.Name)[1] or ""}`
			else ""
		set_label(`maker_combo{i}`, if i == 1 and not change then "None now" else text)
	end
end

const function update_beequips()
	const look = Beequips.Look()
	if not look then
		set_label("bq_have", "Beequips are not in the game now")
		return
	end
	local worn = 0
	for _, item in look.Items do
		worn += if item.On then 1 else 0
	end
	const inbox = if look.Inbox > 0 then `. {look.Inbox} wait in your inbox, take them first` else ""
	set_label("bq_have", `{#look.Items} beequips, {worn} worn, {look.CaseSize} places{inbox}`)
	const lines = if look.Reason then { look.Reason } else Beequips.Changes(look)
	for i = 1, BEEQUIP_LINES do
		set_label(
			`bq_line{i}`,
			if lines[i] then `{i}. {lines[i]}` elseif i == 1 then "You wear the best ones already" else ""
		)
	end
end

const function update_mutations()
	const steps = Maker.Mutations()
	for i = 1, MUTATION_LINES do
		set_label(
			`mutate_line{i}`,
			if steps[i]
				then `{i}. {Maker.Describe(steps[i], 4)}`
				elseif i == 1 then "No bee of your goal needs one"
				else ""
		)
	end
end

const PARTS: { [string]: () -> () } = {
	["hive maker"] = update,
	beequips = update_beequips,
	mutations = update_mutations,
}

Tasks.Add("hive_maker_page", function()
	--the game was left while bees were changed
	const ok, restored = pcall(AutoJelly.Restore)
	if ok and restored then
		assert(State.Console).Log("Your Auto-Jelly settings are back")
	end
	while true do
		if TabOpen("Hive") then
			for name, run in PARTS do
				const fine, problem = pcall(run)
				if not fine then
					Errors.Record(name, tostring(problem))
				end
			end
			task.wait(INTERVAL)
		else
			task.wait(1)
		end
	end
end)

Config.OnChange("bq_read", function()
	const notify = State.Notify
	const ok, lines = pcall(function(): { string }
		const look = Beequips.Look()
		return if look then Beequips.Changes(look) else {}
	end)
	if notify then
		const some = ok and #lines > 0
		notify(
			"Best Beequips",
			if some then table.concat(lines, "\n") else "You wear the best ones already",
			{ Type = "info", Persistent = some }
		)
	end
end)

Config.OnChange("maker_read", function()
	const notify = State.Notify
	const ok, lines = pcall(function(): { string }
		return Maker.Advice(Maker.Look())
	end)
	if notify then
		const text = if not ok
			then "Could not read your hive"
			elseif #lines > 0 then table.concat(lines, "\n")
			else "Nothing, you have all of it"
		notify("Recommended Changes", text, { Type = "info", Persistent = ok and #lines > 0 })
	end
end)

return true

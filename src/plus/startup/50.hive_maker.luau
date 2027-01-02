-- The Hive Maker page: what to change next, and the picture of it.
const Config = require("@s/core/config")
const Tasks = require("@s/core/tasks")
const State = require("@s/state")
const TabOpen = require("@s/plus/tab_open")
const Maker = require("@s/plus/hive_maker")
const Combos = require("@s/plus/beesmas/combos")
const Errors = require("@s/plus/errors")
const AutoJelly = require("@s/plus/auto_jelly")

const LINES, COMBO_LINES = 8, 5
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

Tasks.Add("hive_maker_page", function()
	--the game was left while bees were changed
	const ok, restored = pcall(AutoJelly.Restore)
	if ok and restored then
		assert(State.Console).Log("Your Auto-Jelly settings are back")
	end
	while true do
		if TabOpen("Hive") then
			const fine, problem = pcall(update)
			if not fine then
				Errors.Record("hive maker", tostring(problem))
				set_label("maker_goal", "Could not read your hive")
			end
			task.wait(INTERVAL)
		else
			task.wait(1)
		end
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

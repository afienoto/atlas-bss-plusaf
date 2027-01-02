-- Puts the best beequips on the bees, or the ones from before back. Moving them costs nothing.
const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State
const State = require("@s/state")
const Beequips = require("@s/plus/beequips")
const Maker = require("@s/plus/hive_maker")
const GoToHive = require("@s/plus/at_hive").Go

--- On its own it looks once in a while, new beequips are rare
const CHECK_SECONDS = 600
const RETRY_SECONDS = 1800

local asked: ("best" | "before")?
local next_check = 0

const function tell(text: string, kind: string)
	const notify = State.Notify
	if notify then
		notify("Beequips", text, { Type = kind :: any, Persistent = true })
	end
end

const function finish(text: string, kind: string)
	if asked or kind == "success" then
		tell(text, kind)
	end
	asked = nil
	Manager.EnabledTasks.beequips = StateConfig.bq_auto or nil
end

Manager.Add("beequips", function(context)
	--on its own it waits for a trip, a button does not
	if not asked and (os.clock() < next_check or context.Stay) then
		return true
	end
	next_check = os.clock() + CHECK_SECONDS
	const blocked = Maker.Blocked()
	if blocked then
		finish(blocked, "warning")
		return true
	end

	Beequips.Refresh()
	const look = if asked == "before" then Beequips.Before() else Beequips.Look()
	if not look then
		finish(
			if asked == "before" then "Nothing was changed before" else "Beequips are not in the game now",
			"warning"
		)
		return true
	elseif look.Reason then
		finish(look.Reason, "warning")
		return true
	elseif #look.Steps == 0 or not asked and not Beequips.Worth(look.Plan) then
		finish("You wear the best ones already", "info")
		return true
	end

	const console = assert(State.Console)
	console.Status(true, "Changing beequips at the hive")
	if not GoToHive() then
		if not context.Cancelled then
			next_check = os.clock() + RETRY_SECONDS
			finish("Could not reach your hive", "warning")
		end
		return false
	end
	const lines = Beequips.Changes(look)
	const done, reason = Beequips.Apply(look, asked ~= "before", function()
		return not not context.Cancelled
	end)
	if context.Cancelled then
		--it goes on from what is there then
		next_check = 0
		return false
	elseif reason then
		next_check = os.clock() + RETRY_SECONDS
		console.Warn(`Beequips: {done} of {#look.Steps} steps, {reason}`)
		finish(`Stopped after {done} of {#look.Steps} steps: {reason}`, "warning")
		return false
	end
	for _, line in lines do
		console.Log(line)
	end
	finish(if asked == "before" then "Your beequips are back where they were" else table.concat(lines, "\n"), "success")
	return false
end, { "Passive" })

const function refresh()
	next_check = 0
	Manager.Cancel("beequips", asked ~= nil or StateConfig.bq_auto, State.Task1, "Cancelled", true)
end
for _, id in { "bq_auto", "bq_keep" } do
	Config.OnChange(id, refresh)
end
Config.OnChange("bq_start", function()
	asked = "best"
	refresh()
end)
Config.OnChange("bq_undo", function()
	asked = "before"
	refresh()
end)
refresh()

return nil

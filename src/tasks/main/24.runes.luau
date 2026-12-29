const Types = require("@s/types")
const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State

const State = require("@s/state")
const Runes = require("@s/features/beesmas/runes")
const Reach = require("@s/features/reach")
const WaitWhile = require("@s/services").WaitWhile

const CHECK_INTERVAL = 5
const RETRY_COOLDOWN = 300

local next_check = 0
--- Runes that could not be reached or pressed
const retry_at: { [number]: number? } = {}

const function get_ready(): Types.Rune?
	for _, rune in Runes.List() do
		const field = rune.Field
		if
			rune.Status == "Ready"
			and field
			and not StateConfig.rune_fields_bl[field]
			and os.clock() >= (retry_at[rune.ID] or 0)
		then
			return rune
		end
	end
	return nil
end

const function status_of(id: number): string?
	for _, rune in Runes.List() do
		if rune.ID == id then
			return rune.Status
		end
	end
	return nil
end

Manager.Add("runes", function(context)
	if os.clock() < next_check then
		return true
	end
	next_check = os.clock() + CHECK_INTERVAL

	const rune = get_ready()
	if not rune then
		return true
	end

	const console = assert(State.Console)
	console.Status(true, "Activating the Rune in", rune.Field or "a field")

	if not Reach(Runes.StandAt(rune), "Rune") or not Runes.InReach(rune, State.Root.Position) then
		if not context.Cancelled then
			console.Warn("Could not reach the Rune in", rune.Field or "a field")
			retry_at[rune.ID] = os.clock() + RETRY_COOLDOWN
		end
		return false
	end

	--someone else may have used it on the way here
	if status_of(rune.ID) == "Ready" then
		Runes.Press(rune)

		const started = WaitWhile(function()
			return not context.Cancelled and status_of(rune.ID) == "Ready"
		end, 4)

		if not started then
			retry_at[rune.ID] = os.clock() + RETRY_COOLDOWN
		end
	end
	return false
end, nil, { "Passive", "Stay" })

const function refresh()
	next_check = 0
	table.clear(retry_at)
	Manager.Cancel("runes", Runes.Available and StateConfig.rune_auto, State.Task1, "Cancelled", true)
end

Config.OnChange("rune_auto", refresh)
Config.OnChange("rune_fields_bl", refresh)
refresh()

return nil

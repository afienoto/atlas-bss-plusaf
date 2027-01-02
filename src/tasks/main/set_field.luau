const Manager = require("@s/core/manager")
const State = require("@s/state")
const StateConfig = require("@s/core/config").State

const Field = require("@s/movement/field")
const Errands = require("@s/plus/errands")
const Boosts = require("@s/plus/boosts")
const IsMobReady = require("@s/remotes").IsMobReady

local last_reason: string?
local dismiss: (() -> ())?

const function avoid_boss(field: string): (string, string?)
	if field == "Coconut Field" and IsMobReady("CoconutCrab") then
		return "Spider Field", "Coconut Crab is alive"
	elseif field == "Stump Field" and not StateConfig.snail and IsMobReady("StumpSnail") then
		return "Pine Tree Forest", "Stump Snail is alive"
	end

	return field, nil
end

Manager.Add("set_field", function()
	const wanted = StateConfig.field
	const console = assert(State.Console)

	--coming this far means that quests have nothing to do in other fields
	Errands.Home()
	const boosted = Boosts.FarmField()
	if boosted and boosted ~= wanted then
		Field.Farm(boosted)
		console.Status(true, `Farming boosted {boosted}`)
		return "farm"
	end

	const field, reason = avoid_boss(wanted)

	if reason ~= last_reason then
		last_reason = reason

		if dismiss then
			dismiss()
			dismiss = nil
		end

		if reason then
			const message = `Farming {field} instead of {wanted}: {reason}`
			const notify = assert(State.Notify)

			dismiss = notify("Field switched", message, { Persistent = true })
			console.Log(message)
		end
	end

	Field.Farm(field)

	console.Status(true, `Farming {field}`)
	return "farm"
end)

Manager.EnabledTasks.set_field = true
return nil

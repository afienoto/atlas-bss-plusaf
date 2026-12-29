const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State
const State = require("@s/state")
const Field = require("@s/movement/field")
const Remotes = require("@s/remotes")
const Items = require("@s/listeners/state").Items

const FIELD = "Stump Field"

--- The snail takes days, so its field is farmed until it is dead. 5.snail keeps away from it meanwhile.
Manager.Add("snail", function()
	if not Field.FieldNames[FIELD] or not Items.StumpSnail and not Remotes.IsMobReady("StumpSnail") then
		return true
	end

	if State.FieldName ~= FIELD then
		Field.Set(FIELD, true, true)
	end
	const console = assert(State.Console)
	console.Status(true, "Farming Stump Field and training the Stump Snail")
	return "farm"
end)

const function refresh()
	Manager.Cancel("snail", StateConfig.snail, State.Task1, "Cancelled", true)
end
refresh()
Config.OnChange("snail", refresh)
return nil

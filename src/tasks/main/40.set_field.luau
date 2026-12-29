const Manager = require("@s/core/manager")
const StateConfig = require("@s/core/config").State
const Field = require("@s/movement/field")
const State = require("@s/state")
const Errands = require("@s/features/errands")
const Boosts = require("@s/features/boosts")
const Report = require("@s/features/field_report")

Manager.Add("set_field", function()
	const field = Boosts.FarmField() or Boosts.WindsField() or Report.Choose() or StateConfig.field

	Field.Farm(field)

	Errands.Home()
	const console = assert(State.Console)
	console.Status(true, `Farming {field}`)
	return "farm"
end)

Manager.EnabledTasks.set_field = true
return true

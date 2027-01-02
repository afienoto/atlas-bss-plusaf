const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State

const State = require("@s/state")
const Field = require("@s/movement/field")
const Anomalies = require("@s/plus/beesmas/anomalies")
const FormatTime = require("@s/utils/format").FormatTime

--- The anomaly that is farmed and how far it got, for the console
local farming: string?
local level: number?

const function done()
	const console = State.Console
	if farming and console then
		console.Log(`The anomaly in the {farming} is over{if level then `, it reached level {level}` else ""}`)
	end
	farming, level = nil, nil
end

--it is over in a few minutes, so it goes before all errands
Manager.Add("anomaly", function(context)
	const field, left = Anomalies.Current()
	if farming and farming ~= field then
		done()
	end
	if not field or not Field.FieldNames[field] or Anomalies.InRoboBear() then
		if not field and not StateConfig.anomaly_farm then
			Manager.EnabledTasks.anomaly = nil
		end
		return true
	end

	const console = assert(State.Console)
	if not farming then
		farming = field
		console.Log(`Anomaly in the {field}, going there`)
	end
	level = Anomalies.Level(field) or level

	Field.Farm(field)
	context.Dodge = true
	console.Status(
		true,
		`Farming the anomaly in {field}{if level then `, level {level}` else ""}, {FormatTime(left)} left`
	)
	return "farm"
end)

Anomalies.Start()

const function refresh()
	Manager.Cancel("anomaly", StateConfig.anomaly_farm, State.Task1, "Cancelled", true)
end

Config.OnChange("anomaly_farm", refresh)
Config.OnChange("anomaly_fields_bl", refresh)
refresh()

return nil

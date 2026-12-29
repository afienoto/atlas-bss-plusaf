const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State

const State = require("@s/state")
const Field = require("@s/movement/field")
const Anomalies = require("@s/features/beesmas/anomalies")

Manager.Add("anomaly", function()
	const field = Anomalies.Current()
	if not field or not Field.FieldNames[field] then
		return true
	end

	if field ~= State.FieldName then
		Field.Set(field, true, true)
	end

	const console = assert(State.Console)
	console.Status(true, `Farming {field} (anomaly)`)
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

const Remotes = require("@s/remotes")
const Listeners = require("@s/core/listeners")
const Manager = require("@s/core/manager")
const State = require("@s/state")
const StateConfig = require("@s/core/config").State
const Runes = require("@s/features/beesmas/runes")

-- Used only when the game does not say how long the anomaly lasts. Its End message comes first.
const FALLBACK_SECONDS = 300

--- End time (server) of every anomaly that is running, by field
const running: { [string]: number? } = {}

const function end_time(message: { [string]: unknown }): number
	const now = workspace:GetServerTimeNow()
	if type(message.EndTime) == "number" then
		return message.EndTime
	elseif type(message.TimeLeft) == "number" then
		return now + message.TimeLeft
	end
	return now + FALLBACK_SECONDS
end

const function on_message(field: string, message: unknown)
	if type(message) ~= "table" then
		return
	end

	const data = message :: { [string]: unknown }
	if data.Action == "Start" then
		running[field] = end_time(data)
		if StateConfig.anomaly_farm and not StateConfig.anomaly_fields_bl[field] then
			Manager.CancelTask1("anomaly")
		end

		const notify = State.Notify
		if notify and StateConfig.rune_notify then
			notify("Anomaly", `Started in the {field}`, { Type = "info", Duration = 8 })
		end
	elseif data.Action == "End" then
		running[field] = nil
		const t1 = State.Task1
		if t1 and t1.Name == "anomaly" then
			State.Context.Cancelled = true
		end
	end
end

--- The anomaly field to farm: the one being farmed, else the one that ends last.
const function Current(): (string?, number)
	const now = workspace:GetServerTimeNow()
	const blocked = StateConfig.anomaly_fields_bl
	local best: string?, best_left = nil, 0

	for field, finish in running do
		const left = (finish :: number) - now
		if left <= 0 then
			running[field] = nil
		elseif not blocked[field] then
			if field == State.FieldName then
				return field, left
			elseif left > best_left then
				best = field
				best_left = left
			end
		end
	end
	return best, best_left
end

--- Seconds left of the anomaly in a field, or nil
const function LeftIn(field: string): number?
	const finish = running[field]
	const left = if finish then finish - workspace:GetServerTimeNow() else 0
	return if left > 0 then left else nil
end

const function Start()
	for field, name in Runes.ANOMALIES do
		const event = Remotes.Events:FindFirstChild(`{name}Event`)
		if event and event:IsA("RemoteEvent") then
			Listeners.Add(
				`anomaly_{name}`,
				event.OnClientEvent:Connect(function(message)
					on_message(field, message)
				end)
			)
		end
	end
end

return {
	Start = Start,
	Current = Current,
	LeftIn = LeftIn,
}

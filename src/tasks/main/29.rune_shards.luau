const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State

const State = require("@s/state")
const Field = require("@s/movement/field")
const Reach = require("@s/features/reach")
const Shards = require("@s/features/beesmas/rune_shards")
const Anomalies = require("@s/features/beesmas/anomalies")
const MayUse = require("@s/features/beesmas/anomaly_core").MayUseShards

const CHECK_INTERVAL = 5
const RETRY_COOLDOWN = 600

local next_check = 0
--- Set by the button, uses one even with the switch off
local once = false

const function finish(text: string?)
	const notify = State.Notify
	if text and once and notify then
		notify("Rune Shards", text, { Type = "warning" })
	end
	once = false
	Manager.EnabledTasks.rune_shards = StateConfig.shards_use or nil
end

--- Why the button can't use one now
const function refusal(field: string): string?
	const last = Shards.LastUse()
	if Anomalies.InRoboBear() then
		return "Not possible during a Robo Bear Challenge"
	elseif Shards.Amount() <= 0 then
		return "You have no Rune Shards"
	elseif Anomalies.LeftIn(field) then
		return `There is an anomaly in the {field} already`
	elseif last and workspace:GetServerTimeNow() - last < Shards.Cooldown() then
		return "The game wants a few minutes between two"
	elseif not Field.FieldNames[field] then
		return `The {field} is not open for you yet`
	end
	return nil
end

Manager.Add("rune_shards", function(context)
	if os.clock() < next_check or context.Stay and not once then
		return true
	end
	next_check = os.clock() + CHECK_INTERVAL

	const field = StateConfig.shards_field
	const why = refusal(field)
	if why then
		finish(why)
		return true
	elseif
		not once
		and not MayUse(
			Shards.Amount(),
			StateConfig.shards_keep,
			Shards.LastUse(),
			math.max(StateConfig.shards_every * 60, Shards.Cooldown()),
			workspace:GetServerTimeNow(),
			Anomalies.Any()
		)
	then
		return true
	end

	const console = assert(State.Console)
	console.Status(true, `Going to the {field} to use Rune Shards`)
	Field.Set(field)
	if Field.Find(State.Root.Position) ~= field and not Reach(assert(State.FieldPosition), field) then
		if not context.Cancelled then
			console.Warn(`Could not reach the {field} to use Rune Shards`)
			next_check = os.clock() + RETRY_COOLDOWN
			finish(`Could not reach the {field}`)
		end
		return false
	end

	console.Log(`Using Rune Shards in the {field}, {Shards.Amount()} left before it`)
	if Shards.Use(field) then
		finish(nil)
	elseif not context.Cancelled then
		console.Warn(`Rune Shards started nothing in the {field}, trying again in {RETRY_COOLDOWN // 60} minutes`)
		next_check = os.clock() + RETRY_COOLDOWN
		finish("They did not start an anomaly")
	end
	return false
end, nil, { "Passive" })

const function refresh()
	next_check = 0
	Manager.Cancel("rune_shards", StateConfig.shards_use or once, State.Task1, "Cancelled", true)
end

for _, id in { "shards_use", "shards_field", "shards_every", "shards_keep" } do
	Config.OnChange(id, refresh)
end
Config.OnChange("shards_now", function()
	once = true
	refresh()
end)
refresh()

return nil

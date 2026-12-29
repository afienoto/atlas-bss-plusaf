const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State
const State = require("@s/state")
const Tasks = require("@s/core/tasks")
const Field = require("@s/movement/field")
const Badges = require("@s/features/badges")
const Core = require("@s/features/badges_core")

const CHOOSE_INTERVAL = 60
const CLAIM_INTERVAL = 60

local chosen: Core.BadgeState?
local choose_at = 0

Manager.Add("badges", function()
	if os.clock() >= choose_at then
		choose_at = os.clock() + CHOOSE_INTERVAL
		chosen = Core.Choose(
			Badges.InFields(function(field)
				return Field.FieldNames[field] == true and not StateConfig.badges_bl[field]
			end),
			StateConfig.badges_prio
		)
	end

	const badge = chosen
	if not badge then
		return true
	end
	if State.FieldName ~= badge.Field then
		Field.Set(badge.Field, true, true)
	end
	const console = assert(State.Console)
	console.Status(true, `Farming {badge.Field} for the {badge.Name} Badge`)
	return "farm"
end)

const function claim_all()
	for _, name in Badges.Ready() do
		if not StateConfig.badges_claim then
			return
		end
		Badges.Claim(name)
		const console = State.Console
		if console then
			console.Log("Claimed the next", name, "Badge")
		end
		task.wait(2)
	end
end

const function refresh()
	choose_at = 0
	Manager.Cancel("badges", StateConfig.badges, State.Task1, "Cancelled", true)
end

const function refresh_claim()
	if not StateConfig.badges_claim then
		Tasks.Cancel("badges_claim")
	elseif not Tasks.Get("badges_claim") then
		Tasks.Add("badges_claim", function()
			while true do
				claim_all()
				task.wait(CLAIM_INTERVAL)
			end
		end)
	end
end

refresh()
refresh_claim()
for _, id in { "badges", "badges_bl", "badges_prio" } do
	Config.OnChange(id, refresh)
end
Config.OnChange("badges_claim", refresh_claim)
return nil

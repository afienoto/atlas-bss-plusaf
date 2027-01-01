const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State
const Remotes = require("@s/plus/remotes")
const Errands = require("@s/plus/errands")
const Toys = require("@s/features/toys")

const BOOSTERS = { "Red Field Booster", "Blue Field Booster", "Field Booster" }
const CHECK_SECONDS = 5

local next_check = 0
local ready = false
--- Boosters a trip was already made for. One that can't be used must not start a trip again and again.
const used: { [string]: boolean? } = {}

const function booster_ready(): boolean
	if
		not StateConfig.toys_enabled
		or not StateConfig.boosters_enabled
		--it picks a field by luck, so without going there it is hardly ever the own one
		or not StateConfig.boosters_farm
	then
		return false
	elseif os.clock() < next_check then
		return ready
	end
	next_check = os.clock() + CHECK_SECONDS

	ready = false
	const data = Remotes.Cache()
	for _, name in BOOSTERS do
		const toy = if StateConfig.boosters_allowed[name] then workspace.Toys:FindFirstChild(name) else nil
		if toy and Toys.GetCooldown(name, toy, data) <= 0 then
			ready = ready or not used[name]
		else
			used[name] = nil
		end
	end
	return ready
end

--it goes before all errands, those with the "Stay" condition are skipped in this pass
Manager.Add("errands", function(context)
	const urgent = booster_ready()
	if not Errands.Allowed(urgent) then
		context.Stay = true
	elseif urgent then
		for _, name in BOOSTERS do
			used[name] = StateConfig.boosters_allowed[name] or nil
		end
		ready = false
	end
	return true
end)
Manager.EnabledTasks.errands = true

Config.OnChange("errands_go", Errands.Go)
--somebody who turns something on wants to see it work, but a config that is loaded is not that
for _, id in { "toys_enabled", "quest_enabled", "planters_enabled", "rbc_enabled", "ant" } do
	Config.Subscribe(id, function(value, silent)
		if value == true and not silent then
			Errands.Go()
		end
	end)
end
return nil

const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State
const State = require("@s/state")
const Mondo = require("@s/plus/mondo")

Manager.Add("mondo", function()
	const mondo, left = Mondo.Here()
	if not mondo then
		const wait = StateConfig.mondo_prep
			--going there when he is about to leave does not need to be early
			and StateConfig.mondo_time >= 15
			and Mondo.Coming(StateConfig.mondo_prep_time)
		return if wait then Mondo.Wait() else true
	elseif left > StateConfig.mondo_time * 60 then
		--he leaves after 15 minutes; "mondo_time" is how many minutes are left when we go
		return true
	end
	Mondo.Kill(mondo)
	return false
end)

const function refresh()
	Manager.Cancel("mondo", StateConfig.mondo, State.Task1, "Cancelled", true)
end

refresh()
Config.OnChange("mondo", refresh)

return nil

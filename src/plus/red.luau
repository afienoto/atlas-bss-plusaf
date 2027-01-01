-- What Boost Mode asks about Precise targets.
const StateConfig = require("@s/core/config").State
const Remotes = require("@s/plus/remotes")
const RBC = require("@s/plus/rbc")

--- Collect Precise targets now, by the farming setting or the one for the Robo Bear Challenge
const function WantsPrecise(): boolean
	if StateConfig.precise then
		return true
	elseif not StateConfig.rbc_precise then
		return false
	end
	const challenge = RBC.Active(Remotes.Cache())
	return challenge ~= nil and challenge.Round >= StateConfig.rbc_precise_min
end

return { WantsPrecise = WantsPrecise }

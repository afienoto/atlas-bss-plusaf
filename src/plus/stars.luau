-- Whether a star shines over the field that is farmed, or is about to. Nothing should lead away from it then.
const State = require("@s/state")
const StateConfig = require("@s/core/config").State
const Items = require("@s/listeners/state").Items
const GetBuffInfo = require("@s/plus/remotes").GetBuffInfo

const FIELD_RANGE = 200
--- 30 Boost tokens start a Scorching Star
const NEARLY = 26

return function(): boolean
	const field = State.FarmingField
	if not field or (State.Root.Position - field.Position).Magnitude > FIELD_RANGE then
		return false
	end

	return StateConfig.scorching
			and (Items.Scorching ~= nil and Items.Scorching >= NEARLY or GetBuffInfo("Scorching Star Aura") ~= nil)
		or StateConfig.pop_star and GetBuffInfo("Pop Star Aura") ~= nil
		or StateConfig.gummy_star and GetBuffInfo("Gummy Star Aura") ~= nil
end

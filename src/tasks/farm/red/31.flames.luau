const Manager = require("@s/core/manager")
const State = require("@s/state")

const Bucket = require("@s/listeners/state").Items.Flame
const StateConfig = require("@s/core/config").State

const Red = require("@s/features/red")

const GetBuffInfo = require("@s/remotes").GetBuffInfo
const FarmParticle = require("@s/movement").FarmParticle

Manager.Add("flames", function(context)
	if not next(Bucket) then
		Manager.EnabledTasks.flames = nil
		return true
	end

	const field = State.FieldName
	if not field then
		return false
	end

	const flame = if StateConfig.flames then GetBuffInfo("Flame Heat") else nil
	local _, scorching

	if StateConfig.scorching then
		_, scorching = GetBuffInfo("Scorching Star Aura")
	end

	if
		(not flame or workspace:GetServerTimeNow() - flame <= 4)
		and (not scorching or StateConfig.scorching_score ~= 0 and scorching >= StateConfig.scorching_score)
	then
		return true
	end

	const spot = Red.FlameSpot(context)
	return if spot then FarmParticle(spot, 5) else true
end, true, { "Loot" })
return nil

-- Falling coconuts: which ones are wanted now.
const StateConfig = require("@s/core/config").State
const Remotes = require("@s/remotes")
const Wants = require("@s/plus/quest_wants").Now
const CoreStats = require("@s/services").LocalPlayer.CoreStats
const State = require("@s/state")
const FindField = require("@s/movement/field").Find
const Check = require("@s/plus/farm_check")
const Confirm = require("@s/plus/precise").Confirm

--- A caught one adds to the combo for this long, so later the amount does not count any more
const COMBO_SECONDS = 10
--- As wide as its shadow
const RADIUS = 11.7

--- Whether the bag is full enough to wait in a coconut, when that is turned on
const function converts(): boolean
	return StateConfig.convert_coconut_stand
		and CoreStats.Pollen.Value / CoreStats.Capacity.Value * 100 >= StateConfig.convert_coconut_stand_at
end

--- Coconuts that Boost Mode throws have to be caught, also when the others are left alone
const function ForBoost(): boolean
	return State.Boosting ~= nil and StateConfig.boost_coconuts
end

--- Whether one is caught for the bag now
const function Converts(): boolean
	return converts()
		or ForBoost() and CoreStats.Pollen.Value / CoreStats.Capacity.Value * 100 >= StateConfig.boost_coconuts_at
end

const function Wanted(): boolean
	return StateConfig.coconuts or Wants.Coconuts == true or converts() or ForBoost()
end

--- Combo Coconuts, until there are as many as the player wants
const function ComboWanted(): boolean
	if not StateConfig.combo then
		return false
	elseif StateConfig.combo_amount >= 100 then
		return true
	end
	const started, combo = Remotes.GetBuffInfo("Coconut Combo")
	return not (
		started
		and combo
		and workspace:GetServerTimeNow() - started < COMBO_SECONDS
		and combo >= StateConfig.combo_amount
	)
end

--- One shows where it will fall. Counts whether the player is there then, for the Farming Check.
const function Count(pos: Vector3, seconds: number)
	task.delay(math.max(seconds - Confirm.Delay(), 0), function()
		if not State.FieldName or FindField(pos) ~= State.FieldName then
			return
		end
		const dx, dz = pos.X - State.Root.Position.X, pos.Z - State.Root.Position.Z
		Check.Nut(dx * dx + dz * dz <= RADIUS * RADIUS)
	end)
end

return { Count = Count, Wanted = Wanted, ComboWanted = ComboWanted, ForBoost = ForBoost, Converts = Converts }

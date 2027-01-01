const StateConfig = require("@s/core/config").State
const Remotes = require("@s/plus/remotes")
const State = require("@s/state")
const Field = require("@s/movement/field")
const Core = require("@s/plus/boosts_core")

const function running_boosts()
	return Core.FromTiles(Field.FieldNames, Remotes.GetBuffTile :: any)
end

--- Field to farm instead of the chosen one because its boost is better, or nil.
const function FarmField(): string?
	if not StateConfig.boosters_enabled or not StateConfig.boosters_farm then
		return nil
	end

	const blocked: any = StateConfig.boosters_fields_bl
	return Core.Pick(
		running_boosts(),
		workspace:GetServerTimeNow(),
		StateConfig.boosters_min,
		StateConfig.field,
		State.FieldName,
		function(field)
			return not blocked[field]
		end
	)
end

const WINDS_SECONDS = 1800

--- The field with the most winds from the Wind Shrine: up to 50% instant conversion and more pollen there
const function WindsField(): string?
	if not StateConfig.winds_farm then
		return nil
	end
	const now = workspace:GetServerTimeNow()
	const winds = {}
	for field in Field.FieldNames do
		const start, stacks = Remotes.GetBuffInfo(`{field} Winds`)
		if start then
			winds[field] = { Stacks = stacks or 1, Left = WINDS_SECONDS - (now - start) }
		end
	end
	const blocked: any = StateConfig.winds_fields_bl
	return Core.Windiest(winds, StateConfig.field, State.FieldName, function(field)
		return not blocked[field]
	end)
end

--- Stacks and seconds left of every boosted field
const function Running(): { [string]: { Stacks: number, Left: number } }
	return Core.Running(running_boosts(), workspace:GetServerTimeNow())
end

--- The best boosted field out of a list, or nil when none is boosted
const function Strongest(fields: { string }): string?
	return Core.Strongest(running_boosts(), workspace:GetServerTimeNow(), fields)
end

--- The field being farmed is boosted, so converting waits.
const function DelayConvert(): boolean
	if not StateConfig.convert_after_boost then
		return false
	end

	const now = workspace:GetServerTimeNow()
	const blessing = Remotes.GetBuffInfo("Balloon Blessing")
	return Core.DelayConvert(running_boosts(), now, State.FieldName, if blessing then 3600 - (now - blessing) else nil)
end

--- The field to farm before any errand, because it has a strong boost.
const function HoldField(): string?
	if not StateConfig.boosters_enabled or not StateConfig.boosters_first then
		return nil
	end

	const field = FarmField() or StateConfig.field
	return if Core.Hold(running_boosts(), workspace:GetServerTimeNow(), field) then field else nil
end

const function Signature(): string
	return Core.Signature(running_boosts())
end

return {
	BagWatch = Core.BagWatch,
	WaitForConvert = Core.WaitForConvert,
	Signature = Signature,
	HoldField = HoldField,
	DelayConvert = DelayConvert,
	FarmField = FarmField,
	WindsField = WindsField,
	Strongest = Strongest,
	Running = Running,
}

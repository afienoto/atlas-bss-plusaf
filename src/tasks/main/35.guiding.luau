const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State
const State = require("@s/state")
const Field = require("@s/movement/field")
const Items = require("@s/listeners/state").Items

const function field_of(star: Instance): string?
	const known = Items.Guiding[star]
	if known and known.Field then
		return known.Field
	end
	const part = if star:IsA("BasePart") then star else star:FindFirstChildWhichIsA("BasePart", true)
	--it floats above the field
	const field = if part then Field.Find(Vector3.new(part.Position.X, part.Position.Y, part.Position.Z)) else nil
	if known then
		known.Field = field
	end
	return field
end

--- A Guiding Star gives more honey in its field for 10 minutes
Manager.Add("guiding", function()
	for star in Items.Guiding do
		if not star.Parent then
			Items.Guiding[star] = nil
			continue
		end
		const field = field_of(star)
		if not field or not Field.FieldNames[field] or StateConfig.guidingfieldsbl[field] then
			continue
		end

		if State.FieldName ~= field then
			Field.Set(field, true, true)
		end
		const console = assert(State.Console)
		console.Status(true, `Farming {field} (Guiding Star)`)
		return "farm"
	end
	return true
end)

const function refresh()
	Manager.Cancel("guiding", StateConfig.guiding, State.Task1, "Cancelled", true)
end
refresh()
Config.OnChange("guiding", refresh)
Config.OnChange("guidingfieldsbl", refresh)
return nil

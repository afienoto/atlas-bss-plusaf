const Types = require("@s/types")
const StateConfig = require("@s/core/config").State

const Claimed = require("@s/plus/vicious_daily").Claimed
const FieldAvailable = require("@s/features/field_available")

const function IsAllowed(data: Types.ViciousData): boolean
	if
		not StateConfig.vicious
		or data.Lvl < StateConfig.vicious_min
		or data.Lvl > StateConfig.vicious_max
		or StateConfig.vicious_gifted and not data.Gifted
		or not FieldAvailable(data.Field)
	then
		return false
	end

	return not StateConfig.vicious_daily or StateConfig.vicious_ignore and data.Gifted or not Claimed()
end

return {
	IsAllowed = IsAllowed,
}

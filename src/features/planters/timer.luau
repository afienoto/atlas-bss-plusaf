const Types = require("@s/types")
const FormatTime = require("@s/utils/format").FormatTime

--- One line about a planter
return function(info: Types.PlanterInfo): string
	const percent = string.format("%.1f", math.floor(info.Growth * 1000) / 10)
	const time = if info.Left <= 0
		then "ready"
		elseif info.Left == math.huge then "not growing"
		else `{if info.Measured then "" else "about "}{FormatTime(info.Left)} left`
	return `{info.Name}: {percent}%, {time} ({info.Field})`
end

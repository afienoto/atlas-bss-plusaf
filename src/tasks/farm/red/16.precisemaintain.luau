const Manager = require("@s/core/manager")
const State = require("@s/state")
const Red = require("@s/features/red")

Manager.Add("precisemaintain", function(context)
	if not context.Precise then
		return true
	end

	if not Red.NeedsPrecision() then
		return true
	end

	for _, entry in Manager.Fallback do
		if entry.Name == "precise" then
			State.Task2 = entry
			return entry.FN(context)
		end
	end

	return true
end, true, { "Loot" })
return nil

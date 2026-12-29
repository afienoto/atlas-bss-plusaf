const Manager = require("@s/core/manager")
const Materials = require("@s/features/materials").Run

const State = require("@s/state")
const Config = require("@s/core/config")
const StateConfig = Config.State

Manager.Add("materials", function(context)
	const round = context.RoundRBC
	const rbc = round ~= nil and StateConfig.rbc_materials and round >= StateConfig.rbc_materials_min
	if not StateConfig.materials and not context.Gumdrops and not rbc then
		Manager.EnabledTasks.materials = nil
		return true
	end

	return Materials(context, {
		Gumdrops = context.Gumdrops,
		Round = round,
		RBC = rbc,
	})
end, true, { "IgnoreMats" })

const function refresh()
	Manager.Cancel("materials", StateConfig.materials, State.Task2, "Cancelled2", true)
end

refresh()
Config.OnChange("materials", refresh)
return nil

-- What every planter is doing and when it is ready.
const Types = require("@s/types")
const Remotes = require("@s/remotes")
const Field = require("@s/movement/field")
const Config = require("@s/core/config")
const StateConfig = Config.State
const Values = Config.Values

const Planters = require("@s/features/planters")
const Harvesting = require("@s/features/planters/harvest")
const Core = require("@s/features/planters/tracker_core")
const Quests = require("@s/features/quests")
const QuestPlanters = require("@s/features/planters/quests")

export type PlanterInfo = {
	ID: number,
	Name: string,
	Field: string,
	Nectar: string?,
	Growth: number,
	Smoking: boolean,
	--- Seconds until it can be harvested, by the settings or fully grown. 0 when it is ready.
	Left: number,
	--- Measured, not only calculated
	Measured: boolean,
}

const samples: { [number]: Core.GrowthSample? } = {}

const function Sample()
	const now = os.clock()
	const seen: { [number]: boolean? } = {}
	for _, planter in Remotes.GetPlanters() do
		seen[planter.ActorID] = true
		samples[planter.ActorID] = Core.Track(samples[planter.ActorID], planter.GrowthPercent, now)
	end
	for id in samples do
		if not seen[id] then
			samples[id] = nil
		end
	end
end

const function get_config(planter: Types.Planter): Types.HarvestConfig?
	const method = StateConfig.planters_method
	if not StateConfig.planters_enabled then
		return nil
	elseif method == "Nectar" then
		return Harvesting.GetConfig("planters_nectar_")
	elseif method == "Cycles" then
		const cycle = Planters.State.Cycle
		return if cycle then Harvesting.GetConfig(`planters_cycles_cycle{cycle}_`) else nil
	end

	const name = Harvesting.GetName(planter)
	for index = 1, 3 do
		const prefix = `planters_manual_planter{index}_`
		if Values[prefix .. "harvest"] and Values[prefix .. "planter"] == name then
			return Harvesting.GetConfig(prefix)
		end
	end
	return nil
end

--- The growth at which it gets harvested
const function get_target(planter: Types.Planter, data: Types.PlanterType): number
	if
		Harvesting.FullyGrownOnly[planter.Type]
		or StateConfig.quest_enabled
			and StateConfig.quest_planters
			and QuestPlanters.IsForQuests(planter, Quests.State.Planters)
	then
		return 1
	end

	const config = get_config(planter)
	local target = 1
	if config then
		if config.AtPercentage then
			target = math.min(target, config.Percentage / 100)
		end
		--a cycle counts real hours instead of growth
		if config.AfterTime and StateConfig.planters_method ~= "Cycles" then
			target = math.min(target, config.Hours * 3600 / data.MaxGrowth)
		end
	end
	return target
end

const function Describe(planter: Types.Planter): PlanterInfo
	const field = Field.Find(planter.Pos)
	const data = Remotes.PlanterTypes[planter.Type]
	const growth = planter.GrowthPercent
	const measured = Core.Rate(samples[planter.ActorID])

	local left = math.huge
	if data then
		const rate = measured or Planters.GrowthMultiplier(data, field or "") / data.MaxGrowth
		left = Core.Left(growth, get_target(planter, data), rate)
	end

	const config = get_config(planter)
	const started = Planters.State.CycleStarted
	if StateConfig.planters_method == "Cycles" and config and config.AfterTime and started then
		left = math.min(left, math.max(config.Hours * 3600 - (os.time() - started), 0))
	end

	return {
		ID = planter.ActorID,
		Name = Harvesting.GetName(planter),
		Field = field or "Unknown Field",
		Nectar = if field then Planters.GetNectar(field) else nil,
		Growth = growth,
		Smoking = Harvesting.IsSmoking(planter),
		Left = left,
		Measured = measured ~= nil,
	}
end

const function List(): { PlanterInfo }
	const list = {}
	for i, planter in Remotes.GetPlanters() do
		list[i] = Describe(planter)
	end
	return list
end

return {
	Sample = Sample,
	List = List,
}

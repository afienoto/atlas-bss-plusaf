const Types = require("@s/types")
const Field = require("@s/movement/field")
const GetPlanters = require("@s/remotes").GetPlanters

const Config = require("@s/core/config")
const StateConfig = Config.State
const Values = Config.Values

const Planters = require("@s/features/planters")
const PlantersState = Planters.State

const Harvesting = require("@s/features/planters/harvest")
const Planting = require("@s/features/planters/plant")

const Core = require("@s/features/planters/tracker_core")
const PlanterTypes = require("@s/remotes").PlanterTypes
const NectarFields = require("@s/utils/constants/planters/nectar_fields")
const Nectars = require("@s/utils/constants/planters/nectars")

const function Check(): string?
	if not next(StateConfig.planters_nectar_allowed_planters) then
		return "You must select at least one planter"
	end

	if not StateConfig.planters_nectar_harvest_at_percentage and not StateConfig.planters_nectar_harvest_after_time then
		return "You must select a harvest condition"
	end

	for _, nectar in Nectars do
		if Values[`planters_nectar_{string.lower(nectar)}`] then
			return nil
		end
	end

	return "You must select at least one nectar type"
end

const function Harvest(planters: { Types.Planter }): boolean
	const config = {
		AtPercentage = StateConfig.planters_nectar_harvest_at_percentage,
		Percentage = StateConfig.planters_nectar_harvest_at,
		AfterTime = StateConfig.planters_nectar_harvest_after_time,
		Hours = StateConfig.planters_nectar_time_to_harvest,
		IgnoreSmoking = StateConfig.planters_nectar_ignore_smoking,
	}

	for _, planter in planters do
		if
			Harvesting.CanHarvest(planter, config)
			and Harvesting.IsGrown(planter, config)
			and Harvesting.Harvest(planter)
		then
			return true
		end
	end

	return false
end

--- Growth at which a planter gets harvested here
const function harvest_growth(data: Types.PlanterType): number
	local growth = 1
	if StateConfig.planters_nectar_harvest_at_percentage then
		growth = math.min(growth, StateConfig.planters_nectar_harvest_at / 100)
	end
	if StateConfig.planters_nectar_harvest_after_time then
		growth = math.min(growth, StateConfig.planters_nectar_time_to_harvest * 3600 / data.MaxGrowth)
	end
	return growth
end

--- Hours of every nectar the growing planters will bring, and how many planters that are
const function Coming(): ({ [string]: number }, { [string]: number })
	const hours, count = {}, {}
	for _, planter in GetPlanters() do
		const field = Field.Find(planter.Pos)
		const nectar = if field then Planters.GetNectar(field) else nil
		const data = PlanterTypes[planter.Type]
		if nectar and data then
			const growth = math.max(planter.GrowthPercent, harvest_growth(data))
			const multi = data.NectarMultipliers[nectar] or 1
			hours[nectar] = (hours[nectar] or 0) + data.MaxGrowth * growth * multi / 3600
			count[nectar] = (count[nectar] or 0) + 1
		end
	end
	return hours, count
end

const function find_best(): (Types.PlanterTypeName?, string?, string?)
	const states: { Core.NectarState } = {}
	const coming, count = Coming()

	for _, nectar in Nectars do
		-- stylua: ignore start
		const key = `planters_nectar_{string.lower(nectar)}`
		if not Values[key] then continue end
		-- stylua: ignore end

		table.insert(states, {
			Name = nectar,
			Hours = Planters.GetNectarHours(nectar),
			Coming = coming[nectar] or 0,
			Growing = count[nectar] or 0,
			Minimum = Values[key .. "_min"] :: number,
			Priority = Values[key .. "_p"] :: number,
		})
	end

	const available = Planters.GetAvailable(StateConfig.planters_nectar_allowed_planters)

	for _, name in Core.Wanted(states) do
		const fields = {}

		--fields of the same quality take turns
		for _, field in Core.Rested(NectarFields[name] or {}, PlantersState.UsedAt) do
			if
				not StateConfig.planters_nectar_fields_bl[field]
				and (StateConfig.planters_nectar_ignore_field_degradation or PlantersState.LastFields[name] ~= field)
			then
				table.insert(fields, field)
			end
		end

		const best_type, best_field = Planters.FindBest(available, fields, name)
		if best_type and best_field then
			return best_type, best_field, name
		end
	end

	return nil, nil, nil
end

--- What would be planted next, as text
const function Next(): (string?, string?, string?)
	const planter, field, nectar = find_best()
	const data = if planter then PlanterTypes[planter] else nil
	return if data then data.DisplayName else nil, field, nectar
end

const function Plant(): boolean
	while Planting.CanPlant() do
		const best_type, best_field, nectar = find_best()
		if not best_type or not best_field then
			break
		end

		if not Planting.Plant(best_type, best_field, nectar) then
			return false
		end
	end

	return true
end

return {
	Coming = Coming,
	Next = Next,

	Check = Check,
	Harvest = Harvest,
	Plant = Plant,
}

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

--- How much an hour of a nectar counts, by its priority
const WEIGHTS = { 1, 0.9, 0.7, 0.5, 0.3 }
--- A nectar lasts for a day at most, what comes on top is lost. A planter that grows brings about this many hours
const MOST_HOURS, GROWING_HOURS = 24, 3
--- From this many hours below the limit on a nectar counts less, down to the least
const ROOM, LEAST = 4, 0.05

const function find_best(): (Types.PlanterTypeName?, string?, string?)
	const available = Planters.GetAvailable(StateConfig.planters_nectar_allowed_planters)
	local top, top_type, top_field, top_nectar = 0, nil, nil, nil

	for _, nectar in Nectars do
		-- stylua: ignore start
		const key = `planters_nectar_{string.lower(nectar)}`
		if not Values[key] then continue end
		-- stylua: ignore end

		local growing = 0
		for _, planter in GetPlanters() do
			const field = Field.Find(planter.Pos)

			if field and Planters.GetNectar(field) == nectar then
				growing += 1
			end
		end

		const hours = Planters.GetNectarHours(nectar)
		const low = hours < (Values[key .. "_min"] :: number)
		if growing > 1 or growing == 1 and not low then
			continue
		end

		const fields, worn = {}, {}
		for _, field in NectarFields[nectar] or {} do
			if StateConfig.planters_nectar_fields_bl[field] then
				continue
			end
			const last = not StateConfig.planters_nectar_ignore_field_degradation
				and PlantersState.LastFields[nectar] == field
			table.insert(if last then worn else fields, field)
		end

		local best_type, best_field, score = Planters.FindBest(available, fields, nectar)
		if not best_type then
			--the only field that is left is better than none
			best_type, best_field, score = Planters.FindBest(available, worn, nectar)
		end

		--a planter goes where it does the most: its bonus and growth, how much the nectar is wanted, and whether there
		--is room for more of it
		const room = math.clamp((MOST_HOURS - hours - growing * GROWING_HOURS) / ROOM, LEAST, 1)
		const gain = score * (WEIGHTS[Values[key .. "_p"] :: number] or LEAST) * room
		if best_type and best_field and gain > top then
			top, top_type, top_field, top_nectar = gain, best_type, best_field, nectar
		end
	end

	return top_type, top_field, top_nectar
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
	Check = Check,
	Harvest = Harvest,
	Plant = Plant,
}

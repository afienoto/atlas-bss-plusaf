const Types = require("@s/types")
const Values = require("@s/core/config").Values
const State = require("@s/state")
const Field = require("@s/movement/field")

const Planters = require("@s/features/planters")
const PlantersState = Planters.State

const Harvesting = require("@s/features/planters/harvest")
const Planting = require("@s/features/planters/plant")

const function Check(): string?
	local can_harvest_any, can_plant_any = false, false

	for planter_index = 1, 3 do
		const prefix = `planters_manual_planter{planter_index}_`
		can_plant_any = can_plant_any or Values[prefix .. "plant"] == true

		if Values[prefix .. "harvest"] then
			const config = Harvesting.GetConfig(prefix)
			if not config.AtPercentage and not config.AfterTime then
				return `You must select a harvest condition for planter {planter_index}`
			end
			can_harvest_any = true
		end
	end

	if not can_harvest_any then
		return "You must enable at least one planter to harvest"
	elseif not can_plant_any then
		return "You must enable at least one planter to plant"
	end
	return nil
end

const function Harvest(planters: { Types.Planter }): boolean
	for _, planter in planters do
		const name = Harvesting.GetName(planter)

		for planter_index = 1, 3 do
			const prefix = `planters_manual_planter{planter_index}_`
			if not Values[prefix .. "harvest"] or Values[prefix .. "planter"] ~= name then
				continue
			end

			const config = Harvesting.GetConfig(prefix)
			if
				Harvesting.CanHarvest(planter, config)
				and Harvesting.IsGrown(planter, config)
				and Harvesting.Harvest(planter)
			then
				return true
			end
		end
	end

	return false
end

const function Plant(): boolean
	const plans: { { Type: Types.PlanterTypeName, Field: string } } = {}

	for planter_index = 1, 3 do
		const prefix = `planters_manual_planter{planter_index}_`
		const name = Values[prefix .. "planter"]

		if not Values[prefix .. "plant"] or type(name) ~= "string" then
			continue
		end

		const fields: { string } = {}
		for field_index = 1, 4 do
			const field = Values[`{prefix}field{field_index}`]
			if type(field) == "string" and field ~= "None" then
				table.insert(fields, field)
			end
		end

		const last_field = PlantersState.LastFields[name]
		const last_index = if last_field then table.find(fields, last_field) else nil

		-- stylua: ignore start
		const next_field = fields[(last_index or 0) + 1] or fields[1]
		if not next_field then continue end
		-- stylua: ignore end

		const best_type, best_field = Planters.FindSpecific(name, next_field)
		if best_type and best_field then
			table.insert(plans, { Type = best_type, Field = best_field })
		end
	end

	--the field we are in first, so nothing is walked twice
	const here = Field.Find(State.Root.Position)
	for i, plan in plans do
		if plan.Field == here then
			table.insert(plans, 1, assert(table.remove(plans, i)))
			break
		end
	end

	for _, plan in plans do
		if not Planting.CanPlant() then
			break
		elseif Planters.IsFree(plan.Type, plan.Field) and not Planting.Plant(plan.Type, plan.Field) then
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

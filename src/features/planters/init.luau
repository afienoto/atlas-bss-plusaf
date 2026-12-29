const Types = require("@s/types")
const State = require("@s/state")
const NectarFields = require("@s/utils/constants/planters/nectar_fields")

const Services = require("@s/services")
const Player = Services.LocalPlayer
const HttpService = Services.HttpService

const Remotes = require("@s/remotes")
const PlanterTypes = Remotes.PlanterTypes

const Field = require("@s/movement/field")
const FieldNames = Field.FieldNames
const FieldColors = Field.FieldColors

export type PlantersState = {
	Cycle: number?,
	CycleStarted: number?,
	LastFields: { [string]: string? },
	--- Unix time of the last harvest in a field
	UsedAt: { [string]: number? },
}

const PlantersState: PlantersState = {
	LastFields = {},
	UsedAt = {},
}

const RetryAt: { [string | number]: number? } = {}
const SAVE_PATH = `atlas/_planters_{Player.UserId}.json`

if isfile(SAVE_PATH) then
	const ok, content = pcall(function()
		return HttpService:JSONDecode(readfile(SAVE_PATH))
	end)

	if ok and type(content) == "table" then
		const cycle = content.Cycle
		const started = content.CycleStarted
		const last_fields = content.LastFields

		if type(cycle) == "number" and type(started) == "number" then
			PlantersState.Cycle = cycle
			PlantersState.CycleStarted = started
		end

		const used_at = content.UsedAt
		if type(used_at) == "table" then
			for field, at in used_at do
				if type(field) == "string" and type(at) == "number" then
					PlantersState.UsedAt[field] = at
				end
			end
		end

		if type(last_fields) == "table" then
			for key, field in last_fields do
				if type(key) == "string" and type(field) == "string" then
					PlantersState.LastFields[key] = field
				end
			end
		end
	end
end

const function SaveState()
	const ok, err = pcall(function()
		writefile(SAVE_PATH, HttpService:JSONEncode(PlantersState))
	end)

	if not ok then
		const notify = assert(State.Notify)
		notify("Failed to save planters", tostring(err), { Type = "error" })
	end
end

const function GetNectar(field: string): string?
	for nectar, fields in NectarFields do
		if table.find(fields, field) then
			return nectar
		end
	end

	return nil
end

const function GetNectarHours(nectar: string): number
	const tile = Remotes.GetBuffTile(`{nectar} Nectar`)
	if not tile then
		return 0
	end

	const remaining = tile.TimerDur - (workspace:GetServerTimeNow() - tile.TimerStart)
	return math.max(remaining, 0) / 3600
end

const function GrowthMultiplier(data: Types.PlanterType, field: string): number
	const multipliers = data.GrowthMultipliers
	const zone_multi = multipliers.Zones[field]

	if zone_multi then
		return zone_multi
	end

	const color = FieldColors[field]
	const color_multi = if color then multipliers.Colors[color] else nil

	return color_multi or 1
end

const function GetAvailable(allowed: { [string]: boolean? }): Types.PlanterTypes
	const eggs = Remotes.Cache().Eggs
	const available: Types.PlanterTypes = {}

	for name, data in PlanterTypes do
		if allowed[data.DisplayName] and (eggs[`{name}Planter`] or 0) > 0 then
			available[name] = data
		end
	end

	for _, planter in Remotes.GetPlanters() do
		available[planter.Type] = nil
	end

	return available
end

const function is_free(field: string): boolean
	if os.clock() < (RetryAt[field] or 0) then
		return false
	end

	for _, planter in Remotes.GetPlanters() do
		if Field.Find(planter.Pos) == field then
			return false
		end
	end

	return true
end

const function FindBest(
	available: Types.PlanterTypes,
	fields: { string },
	nectar: string?
): (Types.PlanterTypeName?, string?)
	local best_type, best_field
	local best_score, best_reusable = 0, false

	for _, field in fields do
		if not FieldNames[field] or not is_free(field) then
			continue
		end

		for name, data in available do
			local score = GrowthMultiplier(data, field)
			if nectar then
				score *= data.NectarMultipliers[nectar] or 1
			end

			if score > best_score or score == best_score and data.Reusable and not best_reusable then
				best_type = name
				best_field = field
				best_score = score
				best_reusable = data.Reusable
			end
		end
	end

	return best_type, best_field
end

const function FindSpecific(name: string, field: string): (Types.PlanterTypeName?, string?)
	return FindBest(GetAvailable({ [name] = true }), { field })
end

--- Nothing planted there and this planter not in use, since a plan was made
const function IsFree(planter: Types.PlanterTypeName, field: string): boolean
	for _, planted in Remotes.GetPlanters() do
		if planted.Type == planter then
			return false
		end
	end
	return is_free(field)
end

return {
	IsFree = IsFree,
	State = PlantersState,
	SaveState = SaveState,

	GetNectar = GetNectar,
	GetNectarHours = GetNectarHours,
	GrowthMultiplier = GrowthMultiplier,

	RetryAt = RetryAt,
	GetAvailable = GetAvailable,

	FindBest = FindBest,
	FindSpecific = FindSpecific,
}

-- Measures what every field earns while it is farmed.
const State = require("@s/state")
const StateConfig = require("@s/core/config").State
const Tasks = require("@s/core/tasks")
const Field = require("@s/movement/field")
const Boosts = require("@s/features/boosts")
const Core = require("@s/features/field_report_core")

const Services = require("@s/services")
const HttpService = Services.HttpService
const Player = Services.LocalPlayer

const PATH = `atlas/_fields_{Player.UserId}.json`
--- Short visits measure mostly the start, so only whole pieces count
const PIECE = 30
const SAVE_INTERVAL = 120
--- Shortest time in a field before going to another one
const STAY = 300

local records: Core.FieldRecords = {}
do
	const ok, saved = pcall(function()
		return if isfile(PATH) then HttpService:JSONDecode(readfile(PATH)) else nil
	end)
	for field, record in if ok and type(saved) == "table" then saved else {} do
		if type(record) == "table" and tonumber(record.Rate) and tonumber(record.Seconds) and tonumber(record.At) then
			records[field] = record
		end
	end
end

const function save()
	pcall(function()
		if not isfolder("atlas") then
			makefolder("atlas")
		end
		writefile(PATH, HttpService:JSONEncode(records))
	end)
end

--- The field the player is in to farm it, nil on the way, at the hive or while it is boosted
const function farmed(): string?
	const field = State.FieldName
	if not field or Field.Find(State.Root.Position) ~= field then
		return nil
	end
	--a boost pays several times as much and is not what the field is like
	return if Boosts.Strongest({ field }) then nil else field
end

Tasks.Add("field_report", function()
	const stats = Player.CoreStats
	local pollen, honey = stats.Pollen.Value, stats.Honey.Value
	local piece_field: string?
	local earned, seconds = 0, 0
	local last = os.clock()
	local saved_at = os.clock()
	local dirty = false

	while true do
		task.wait(1)
		const now = os.clock()
		const passed = now - last
		last = now
		const new_pollen, new_honey = stats.Pollen.Value, stats.Honey.Value
		const gain = math.max(new_pollen - pollen, 0) + math.max(new_honey - honey, 0)
		--a full bag says nothing about the field
		const full = new_pollen >= stats.Capacity.Value and new_pollen <= pollen
		pollen, honey = new_pollen, new_honey

		const field = farmed()
		if not field or field ~= piece_field then
			piece_field = field
			earned, seconds = 0, 0
			continue
		elseif full or State.Status ~= "farm" then
			--between two tasks, or an errand in the same field
			continue
		end

		earned += gain
		seconds += passed
		if seconds >= PIECE then
			Core.Add(records, field, earned, seconds, os.time())
			earned, seconds = 0, 0
			dirty = true
		end
		if dirty and now - saved_at > SAVE_INTERVAL then
			saved_at = now
			dirty = false
			save()
		end
	end
end)

local chosen: string?
local chosen_at = 0
--- A field that is boosted all the time never gets measured, so there is an end to trying
const GIVE_UP = 900
const spent: { [string]: number } = {}

--- The field Auto Best Field wants, nil when it is off or no field is allowed
const function Choose(): string?
	if not StateConfig.best_field then
		chosen = nil
		return nil
	end

	const now = os.clock()
	if chosen and now - chosen_at < STAY and StateConfig.best_fields[chosen] and Field.FieldNames[chosen] then
		return chosen
	end

	if chosen then
		spent[chosen] = (spent[chosen] or 0) + math.min(now - chosen_at, STAY * 2)
	end
	const skip: { [string]: boolean? } = {}
	for field, seconds in spent do
		skip[field] = seconds >= GIVE_UP
	end

	const fields = {}
	for field, on in StateConfig.best_fields do
		if on and Field.FieldNames[field] then
			table.insert(fields, field)
		end
	end
	table.sort(fields)

	chosen = Core.Choose(records, fields, chosen or StateConfig.field, os.time(), skip)
	chosen_at = now
	return chosen
end

const function Clear()
	records = {}
	chosen = nil
	table.clear(spent)
	save()
end

const function Lines(): { Core.FieldRecord & { Name: string, Known: boolean } }
	const lines = {}
	for i, name in Core.Ranking(records) do
		const record = records[name]
		lines[i] = {
			Name = name,
			Rate = record.Rate,
			Seconds = record.Seconds,
			At = record.At,
			Known = Core.Known(record, os.time()),
		}
	end
	return lines
end

return {
	Choose = Choose,
	Clear = Clear,
	Lines = Lines,
}

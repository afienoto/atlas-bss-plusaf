--!strict
-- How much every field earns and which one to farm, with no Roblox access.

export type FieldRecord = {
	--- Pollen and honey per minute
	Rate: number,
	--- How long this was measured, up to MEMORY
	Seconds: number,
	--- Unix time of the last measurement
	At: number,
}
export type FieldRecords = { [string]: FieldRecord }

--- Old measurements fade out: a hive that got better must not be judged by last week
const MEMORY = 30 * 60
const ENOUGH = 5 * 60
const TOO_OLD = 3 * 24 * 3600
--- A walk and an empty start cost something, so another field has to be clearly better
const BETTER = 1.1

--- Adds what was earned in `seconds` of farming in a field
const function Add(records: FieldRecords, field: string, earned: number, seconds: number, now: number)
	if seconds <= 0 then
		return
	end
	const rate = earned / seconds * 60
	const old = records[field]
	if not old or now - old.At > TOO_OLD then
		records[field] = { Rate = rate, Seconds = seconds, At = now }
		return
	end
	old.Rate = (old.Rate * old.Seconds + rate * seconds) / (old.Seconds + seconds)
	old.Seconds = math.min(old.Seconds + seconds, MEMORY)
	old.At = now
end

const function Known(record: FieldRecord?, now: number): boolean
	return record ~= nil and record.Seconds >= ENOUGH and now - record.At <= TOO_OLD
end

--- The field to farm out of `fields`: first the ones nothing is known about, then the one that earns most.
--- `current` stays unless another one is clearly better.
const function Choose(
	records: FieldRecords,
	fields: { string },
	current: string?,
	now: number,
	skip: { [string]: boolean? }?
): string?
	const known = {}
	local unknown: string?
	for _, field in fields do
		if Known(records[field], now) then
			table.insert(known, field)
		elseif skip and skip[field] then
			continue
		elseif field == current then
			return field
		else
			unknown = unknown or field
		end
	end
	if unknown then
		return unknown
	end

	table.sort(known, function(a: string, b: string): boolean
		return records[a].Rate > records[b].Rate
	end)
	const best = known[1]
	if best and current and table.find(known, current) and records[best].Rate < records[current].Rate * BETTER then
		return current
	end
	return best
end

--- Fields by what they earn, best first
const function Ranking(records: FieldRecords): { string }
	const names = {}
	for field in records do
		table.insert(names, field)
	end
	table.sort(names, function(a: string, b: string): boolean
		return records[a].Rate > records[b].Rate
	end)
	return names
end

return {
	Add = Add,
	Known = Known,
	Choose = Choose,
	Ranking = Ranking,
}

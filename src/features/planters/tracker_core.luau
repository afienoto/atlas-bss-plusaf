--!strict
-- How fast planters grow and which nectar runs out first, with no Roblox access.

export type GrowthSample = {
	--- Start of the measurement
	From: number,
	Growth: number,
	LastAt: number,
	LastGrowth: number,
	--- The growth was seen changing
	Started: boolean,
}

--- Shorter measurements jump around, because the game sends the growth in steps
const MEASURE_SECONDS = 45
--- Beyond this the older half is forgotten, so a changed speed shows
const MEMORY = 1200
const FULL_NECTAR = 24

--- Growth per second measured so far, nil until it is known
const function Rate(sample: GrowthSample?): number?
	if not sample then
		return nil
	end
	const seconds = sample.LastAt - sample.From
	const grown = sample.LastGrowth - sample.Growth
	return if seconds >= MEASURE_SECONDS and grown > 0 then grown / seconds else nil
end

--- Adds a reading. Only moments when the growth changed count, or the last step would look slower than it was.
const function Track(sample: GrowthSample?, growth: number, now: number): GrowthSample
	if not sample or growth < sample.LastGrowth then
		return { From = now, Growth = growth, LastAt = now, LastGrowth = growth, Started = false }
	end
	if growth > sample.LastGrowth then
		if not sample.Started then
			--the first step shows when the measurement really starts
			return { From = now, Growth = growth, LastAt = now, LastGrowth = growth, Started = true }
		end
		sample.LastAt = now
		sample.LastGrowth = growth
		if now - sample.From > MEMORY then
			const rate = (sample.LastGrowth - sample.Growth) / (now - sample.From)
			sample.From = now - MEMORY / 2
			sample.Growth = growth - rate * MEMORY / 2
		end
	end
	return sample
end

--- Seconds until `target` growth is reached
const function Left(growth: number, target: number, rate: number): number
	return if growth >= target then 0 elseif rate <= 0 then math.huge else (target - growth) / rate
end

export type NectarState = {
	Name: string,
	--- Hours the buff lasts now
	Hours: number,
	--- Hours the growing planters will add
	Coming: number,
	Growing: number,
	Minimum: number,
	Priority: number,
}

--- Nectars that need another planter, the most urgent first.
const function Wanted(nectars: { NectarState }): { string }
	const function expected(nectar: NectarState): number
		return math.min(nectar.Hours + nectar.Coming, FULL_NECTAR)
	end

	const list = {}
	for _, nectar in nectars do
		if nectar.Growing == 0 or expected(nectar) < nectar.Minimum then
			table.insert(list, nectar)
		end
	end
	table.sort(list, function(a: NectarState, b: NectarState): boolean
		const low_a, low_b = expected(a) < a.Minimum, expected(b) < b.Minimum
		if low_a ~= low_b then
			return low_a
		elseif low_a and a.Priority ~= b.Priority then
			return a.Priority < b.Priority
		elseif expected(a) ~= expected(b) then
			return expected(a) < expected(b)
		end
		return a.Name < b.Name
	end)

	const names = {}
	for i, nectar in list do
		names[i] = nectar.Name
	end
	return names
end

--- Fields that were not used for the longest time first
const function Rested(fields: { string }, used_at: { [string]: number? }): { string }
	const list = table.clone(fields)
	const order: { [string]: number } = {}
	for i, field in fields do
		order[field] = i
	end
	table.sort(list, function(a: string, b: string): boolean
		const at_a, at_b = used_at[a] or 0, used_at[b] or 0
		if at_a ~= at_b then
			return at_a < at_b
		end
		return order[a] < order[b]
	end)
	return list
end

return {
	Rate = Rate,
	Track = Track,
	Left = Left,
	Wanted = Wanted,
	Rested = Rested,
}

--!strict
-- Which field moves the most quests forward, with no Roblox access.

export type QuestWork = {
	--- Position in the list the caller passed
	Index: number,
	--- Field the quest would be done in on its own
	Field: string,
	--- Set when any field of this color counts
	Color: string?,
	--- Collector the pollen has to be gathered with
	Tool: string?,
	Score: number,
	Amount: number,
	Current: boolean,
}

export type QuestSpot = {
	Field: string,
	Tool: string?,
	--- Quest that decides how to farm
	Leader: number,
	--- Every quest that moves forward there, the leader included
	Matched: { number },
}

type RankedSpot = { Spot: QuestSpot, Value: number, Amount: number }

--- Changing field costs a walk, so what is being done now needs to be clearly beaten.
const STAY = 3

const function counts(work: QuestWork, field: string, tool: string?, color_of: (string) -> string?): boolean
	if work.Tool and work.Tool ~= tool then
		return false
	end
	return work.Field == field or work.Color ~= nil and work.Color == color_of(field)
end

const function leads(a: QuestWork, b: QuestWork?): boolean
	if not b then
		return true
	elseif a.Current ~= b.Current then
		return a.Current
	elseif a.Score ~= b.Score then
		return a.Score > b.Score
	end
	return a.Amount < b.Amount
end

--- Best place first. Quests that share a field are done together instead of one after another.
const function Rank(works: { QuestWork }, color_of: (string) -> string?): { QuestSpot }
	const spots: { RankedSpot } = {}
	const seen: { [string]: boolean? } = {}

	for _, origin in works do
		const key = `{origin.Field}|{origin.Tool or ""}`
		if seen[key] then
			continue
		end
		seen[key] = true

		local leader: QuestWork?
		local value = 0
		const matched = {}

		for _, work in works do
			if not counts(work, origin.Field, origin.Tool, color_of) then
				continue
			end
			table.insert(matched, work.Index)
			value += 1
			if leads(work, leader) then
				leader = work
			end
		end

		if leader then
			value += leader.Score + (if leader.Current then STAY else 0)
			table.insert(spots, {
				Spot = { Field = origin.Field, Tool = origin.Tool, Leader = leader.Index, Matched = matched },
				Value = value,
				Amount = leader.Amount,
			})
		end
	end

	table.sort(spots, function(a: RankedSpot, b: RankedSpot): boolean
		if a.Value ~= b.Value then
			return a.Value > b.Value
		elseif a.Amount ~= b.Amount then
			return a.Amount < b.Amount
		end
		return a.Spot.Leader < b.Spot.Leader
	end)

	const result = {}
	for i, entry in spots do
		result[i] = entry.Spot
	end
	return result
end

--- What is left of a task, from the {share, done, goal} the game keeps.
const function Left(progress: { number }?): number
	if not progress then
		return 0
	end
	const done, goal = progress[2], progress[3]
	return if done and goal then math.max(math.ceil(goal - done), 0) else 0
end

return {
	Rank = Rank,
	Left = Left,
}

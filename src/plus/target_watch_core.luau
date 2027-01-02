--!strict
-- Why a Precise target was missed, from short looks at it while it was there. No Roblox access.

--- What a target was missed for: "server" when the player stood on it, "late" when only in the last moment, "far" when nobody could have been there in time,
--- else what the player went for meanwhile
export type TargetWatch = {
	Look: (id: any, away: number, speed: number, left: number, doing: string) -> (),
	--- The target is gone. Nil when it was not watched.
	Over: (id: any, stood: string?) -> string?,
}

--- A target counts within 4.25 studs
const RADIUS = 4

const function New(): TargetWatch
	const seen: { [any]: { Far: boolean, Doing: { [string]: number } } } = {}
	return {
		Look = function(id: any, away: number, speed: number, left: number, doing: string)
			local entry = seen[id]
			if not entry then
				entry = { Far = away - RADIUS > speed * math.max(left, 0), Doing = {} }
				seen[id] = entry
			end
			entry.Doing[doing] = (entry.Doing[doing] or 0) + 1
		end,
		Over = function(id: any, stood: string?): string?
			const entry = seen[id]
			seen[id] = nil
			if not entry then
				return nil
			elseif stood then
				return stood
			elseif entry.Far then
				return "far"
			end
			local most, best = 0, "nothing"
			for what, count in entry.Doing do
				if count > most or count == most and what < best then
					most, best = count, what
				end
			end
			return best
		end,
	}
end

const NAMES: { [string]: string } = {
	server = "stood on it, the server did not count it",
	late = "came a moment too late",
	far = "too far away",
	targets = "another target",
	tokens = "tokens",
	stars = "falling stars",
	coconuts = "coconuts",
	flames = "flames",
	nothing = "nothing",
}

--- The most common reasons in a line, nil when nothing was missed
const function Text(missed: { [string]: number }, name: (string) -> string): string?
	const list: { { What: string, Count: number } } = {}
	local sum = 0
	for what, count in missed do
		table.insert(list, { What = what, Count = count })
		sum += count
	end
	if sum == 0 then
		return nil
	end
	table.sort(list, function(a: { What: string, Count: number }, b: { What: string, Count: number }): boolean
		return if a.Count ~= b.Count then a.Count > b.Count else a.What < b.What
	end)
	const parts: { string } = {}
	for i = 1, math.min(#list, 6) do
		const entry = list[i]
		parts[i] = string.format("%s %.0f%%", NAMES[entry.What] or name(entry.What), entry.Count / sum * 100)
	end
	return `{sum} targets missed. What it did instead: {table.concat(parts, ", ")}`
end

return { New = New, Text = Text }

--!strict
-- Edges the character got stuck on lately. They are left out for a while, so the next route goes around.

type Edges = { [number]: { [number]: boolean? } }

const SECONDS = 120

const function New()
	const until_time: { [number]: { [number]: number } } = {}
	local version = 0
	local next_expiry = math.huge
	const self = {}

	--- Changes whenever the blocked edges do
	function self.Version(now: number): number
		if now >= next_expiry then
			next_expiry = math.huge
			for from, row in until_time do
				for to, time in row do
					if time <= now then
						row[to] = nil
					else
						next_expiry = math.min(next_expiry, time)
					end
				end
				if not next(row) then
					until_time[from] = nil
				end
			end
			version += 1
		end
		return version
	end

	function self.Block(from: number, to: number, now: number)
		const row = until_time[from] or {}
		until_time[from] = row
		row[to] = now + SECONDS
		next_expiry = math.min(next_expiry, now + SECONDS)
		version += 1
	end

	--- Returns false when nothing was blocked
	function self.Clear(): boolean
		if not next(until_time) then
			return false
		end
		table.clear(until_time)
		next_expiry = math.huge
		version += 1
		return true
	end

	--- Adds the blocked edges to `edges`, without changing the rows that are already there
	function self.AddTo(edges: Edges)
		for from, row in until_time do
			const merged = if edges[from] then table.clone(edges[from]) else {}
			for to in row do
				merged[to] = true
			end
			edges[from] = merged
		end
	end

	return self
end

--- How close a waypoint has to be before walking on to the next one. Fast characters turn earlier, but only
--- on flat ground and in gentle turns, where nobody falls off or runs into a corner.
const function TurnRadius(
	walk_speed: number,
	in_x: number,
	in_z: number,
	out_x: number,
	out_z: number,
	climb: number
): number
	const normal = 4
	const lengths = math.sqrt((in_x * in_x + in_z * in_z) * (out_x * out_x + out_z * out_z))
	if lengths < 1 or math.abs(climb) > 1 or (in_x * out_x + in_z * out_z) / lengths < 0.7 then
		return normal
	end
	--never skip most of a short step
	const longest = math.sqrt(out_x * out_x + out_z * out_z) / 2
	return math.max(math.min(walk_speed / 8, 8, longest), normal)
end

return {
	New = New,
	TurnRadius = TurnRadius,
}

--!strict
-- Which token to walk to, with no Roblox access.

export type TokenOption = {
	X: number,
	Z: number,
	--- Seconds until it disappears
	Left: number,
	Value: number,
	Distance: number,
}

--- A token is picked up this far away
const REACH = 4
const MARGIN = 0.25
--- How many tokens ahead to look, and among how many of the nearest. More costs time and gains nothing.
const DEPTH = 4
const NEAREST = 6
--- Seconds added to every way, so one token right here does not beat a good way
const START_COST = 1

--- The first token of the way that brings the most value for its time.
const function Pick(options: { TokenOption }, x: number, z: number, speed: number): TokenOption?
	if speed <= 0 then
		return nil
	end

	--the nearest ones, sorted
	const near: { TokenOption } = {}
	for _, option in options do
		const dx, dz = option.X - x, option.Z - z
		const distance = math.sqrt(dx * dx + dz * dz)
		option.Distance = distance
		if option.Left - MARGIN < math.max(distance - REACH, 0) / speed then
			continue
		end

		local index = #near + 1
		while index > 1 and near[index - 1].Distance > distance do
			index -= 1
		end
		if index <= NEAREST then
			table.insert(near, index, option)
			near[NEAREST + 1] = nil
		end
	end

	local best: TokenOption?
	local best_rate = 0
	const used: { [number]: boolean } = {}

	const function visit(
		from_x: number,
		from_z: number,
		time: number,
		value: number,
		depth: number,
		first: TokenOption?
	)
		for i, option in near do
			if used[i] then
				continue
			end
			const dx, dz = option.X - from_x, option.Z - from_z
			const arrival = time + math.max(math.sqrt(dx * dx + dz * dz) - REACH, 0) / speed
			if option.Left - MARGIN < arrival then
				continue
			end

			const total = value + option.Value
			const rate = total / (arrival + START_COST)
			const start = first or option
			if rate > best_rate then
				best = start
				best_rate = rate
			end
			if depth < DEPTH then
				used[i] = true
				visit(option.X, option.Z, arrival, total, depth + 1, start)
				used[i] = false
			end
		end
	end

	visit(x, z, 0, 0, 1, nil)
	return best
end

return {
	Pick = Pick,
}

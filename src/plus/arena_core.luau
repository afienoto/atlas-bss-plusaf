--!strict
-- Keeping away from a boss on the walkable points around it, with no Roblox access.

export type ArenaPoint = { X: number, Y: number, Z: number, Links: { number }, Lengths: { number }, Open: number }
export type Arena = { ArenaPoint }
type FlatPosition = { X: number, Z: number }
type Points = { [number]: FlatPosition & { Y: number } }
type Links = { [number]: { [number]: string? } }

--- Long steps are cut into pieces, so there are enough places to turn around
const PIECE = 7

--- The points that can be walked to from `start` without jumps or toys, at most `radius` away from it
const function Build(points: Points, links: Links, start: number, radius: number): Arena
	const arena: Arena = {}
	const index_of: { [number]: number } = {}
	const origin = points[start]

	const function add(x: number, y: number, z: number): number
		const point: ArenaPoint = { X = x, Y = y, Z = z, Links = {}, Lengths = {}, Open = 0 }
		table.insert(arena, point)
		return #arena
	end
	const function link(a: number, b: number)
		const from, to = arena[a], arena[b]
		const length = math.sqrt((from.X - to.X) ^ 2 + (from.Z - to.Z) ^ 2)
		table.insert(from.Links, b)
		table.insert(from.Lengths, length)
		table.insert(to.Links, a)
		table.insert(to.Lengths, length)
	end

	index_of[start] = add(origin.X, origin.Y, origin.Z)
	const queue = { start }
	const joined: { [string]: boolean? } = {}
	local head = 1
	while queue[head] do
		const id = queue[head]
		head += 1
		const from = points[id]
		for to_id, label in links[id] or {} do
			const to = points[to_id]
			if label ~= "" or not to or (to.X - origin.X) ^ 2 + (to.Z - origin.Z) ^ 2 > radius * radius then
				continue
			end
			if not index_of[to_id] then
				index_of[to_id] = add(to.X, to.Y, to.Z)
				table.insert(queue, to_id)
			end

			const key = `{math.min(id, to_id)}-{math.max(id, to_id)}`
			if joined[key] then
				continue
			end
			joined[key] = true
			const length = math.sqrt((from.X - to.X) ^ 2 + (from.Z - to.Z) ^ 2)
			const pieces = math.max(math.round(length / PIECE), 1)
			local previous = index_of[id]
			for i = 1, pieces - 1 do
				const part = i / pieces
				const between = add(
					from.X + (to.X - from.X) * part,
					from.Y + (to.Y - from.Y) * part,
					from.Z + (to.Z - from.Z) * part
				)
				link(previous, between)
				previous = between
			end
			link(previous, index_of[to_id])
		end
	end

	--how far one can go on from a point: corners and dead ends are bad places to be
	for _, point in arena do
		local open = 0
		for _, other in arena do
			const distance = math.sqrt((point.X - other.X) ^ 2 + (point.Z - other.Z) ^ 2)
			if distance < 30 then
				open += 1
			end
		end
		point.Open = open
	end
	local most = 1
	for _, point in arena do
		most = math.max(most, point.Open)
	end
	for _, point in arena do
		point.Open /= most
	end
	return arena
end

const function Nearest(arena: Arena, position: FlatPosition): number?
	local best: number?
	local best_distance = math.huge
	for i, point in arena do
		const distance = (point.X - position.X) ^ 2 + (point.Z - position.Z) ^ 2
		if distance < best_distance then
			best = i
			best_distance = distance
		end
	end
	return best
end

export type KeepOptions = {
	Speed: number,
	--- How fast the boss moves now, 0 while it aims
	BossSpeed: number,
	--- Distance that is safe, and the most that is still useful for the bees
	Keep: number,
	Far: number,
	--- Its way while it jumps, which it cannot change
	JumpX: number?,
	JumpZ: number?,
	--- How many seconds to think ahead, and what an open place is worth
	Horizon: number,
	Open: number,
}

--- Seconds between two looks at where the boss would be
const TICK = 0.15
const FEAR_RANGE = 40
const JUMP_SECONDS = 0.8

--- The point to walk to now, or nil when standing still is fine. Tries the ways to every point around and
--- plays through how a boss that follows the player would move, so it also finds the way past it.
const function Step(arena: Arena, me: FlatPosition, boss: FlatPosition, options: KeepOptions): ArenaPoint?
	const start = Nearest(arena, me)
	const speed = options.Speed
	if not start or speed <= 0 then
		return nil
	end

	--shortest ways, where a step near the boss counts longer
	const cost: { [number]: number } = { [start] = 0 }
	const came_from: { [number]: number } = {}
	const done: { [number]: boolean? } = {}
	const order: { number } = {}
	while true do
		local current: number?
		for id, value in cost do
			if not done[id] and (not current or value < cost[current]) then
				current = id
			end
		end
		if not current then
			break
		end
		done[current] = true
		table.insert(order, current)
		const point = arena[current]
		for i, next_id in point.Links do
			if done[next_id] then
				continue
			end
			const to = arena[next_id]
			const near = math.sqrt((to.X - boss.X) ^ 2 + (to.Z - boss.Z) ^ 2)
			const fear = math.max(FEAR_RANGE - near, 0) / FEAR_RANGE
			const value = cost[current] + point.Lengths[i] * (1 + fear * fear * 12)
			if not cost[next_id] or value < cost[next_id] then
				cost[next_id] = value
				came_from[next_id] = current
			end
		end
	end

	local best: number?
	local best_score = -math.huge
	const reach = speed * options.Horizon * 1.1
	const length_to: { [number]: number } = { [start] = 0 }
	for _, goal in order do
		const before = came_from[goal]
		if before then
			const from, to = arena[before], arena[goal]
			length_to[goal] = length_to[before] + math.sqrt((from.X - to.X) ^ 2 + (from.Z - to.Z) ^ 2)
			--the part of the way beyond the look ahead is the same as for the point before
			if length_to[before] > reach then
				continue
			end
		end

		const way = { goal }
		while came_from[way[#way]] do
			table.insert(way, came_from[way[#way]])
		end

		local x, z, boss_x, boss_z = me.X, me.Z, boss.X, boss.Z
		local closest = math.huge
		local at = #way
		local time = 0
		while time < options.Horizon do
			time += TICK
			local walk = speed * TICK
			while at >= 1 and walk > 0 do
				const point = arena[way[at]]
				const dx, dz = point.X - x, point.Z - z
				const length = math.sqrt(dx * dx + dz * dz)
				if length <= walk then
					x, z = point.X, point.Z
					walk -= length
					at -= 1
				else
					x += dx / length * walk
					z += dz / length * walk
					walk = 0
				end
			end

			const dx, dz = x - boss_x, z - boss_z
			const distance = math.sqrt(dx * dx + dz * dz)
			closest = math.min(closest, distance)
			if options.JumpX and options.JumpZ and time <= JUMP_SECONDS then
				boss_x += options.JumpX * TICK
				boss_z += options.JumpZ * TICK
			elseif distance > 1 then
				const follow = math.min(options.BossSpeed * TICK / distance, 1)
				boss_x += dx * follow
				boss_z += dz * follow
			end
		end

		const last = math.sqrt((x - boss_x) ^ 2 + (z - boss_z) ^ 2)
		const score = math.min(closest, options.Keep) * 3
			+ math.min(last, options.Far)
			- math.max(last - options.Far, 0) * 0.5
			+ arena[goal].Open * options.Open
		if score > best_score + 0.5 then
			best = goal
			best_score = score
		end
	end

	if not best then
		return nil
	end
	const first = arena[start]
	if best == start then
		return if math.abs(first.X - me.X) + math.abs(first.Z - me.Z) > 2 then first else nil
	end
	local step = best
	while came_from[step] ~= start do
		step = came_from[step]
	end
	--walking back to the nearest point first would cost time when the next one is right ahead
	const next_point = arena[step]
	const ahead = (next_point.X - first.X) * (me.X - first.X) + (next_point.Z - first.Z) * (me.Z - first.Z)
	const off = math.sqrt((first.X - me.X) ^ 2 + (first.Z - me.Z) ^ 2)
	return if ahead < 0 and off > 2 then first else next_point
end

return {
	Build = Build,
	Nearest = Nearest,
	Step = Step,
}

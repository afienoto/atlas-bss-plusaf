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
	--- How fast the boss walks
	BossSpeed: number,
	--- The most that is still near enough for the bees
	Far: number,
	--- How bad a way is, as x, z, x, z ...: see Judge in dodge_core.luau
	Judge: (way: { number }, limit: number) -> (number, number?),
}

--- Seconds to think ahead about where the boss walks, and between two looks at it
const HORIZON, TICK = 2, 0.2
const FEAR_RANGE = 40
--- What one point of a bad way is worth in studs, and an open place around the goal
const BAD, OPEN = 10, 10
--- Studs to the boss that are good to have, and how much they count
const KEEP, KEEP_WORTH = 34, 1

--- A heap of points, the one with the least cost first
type Heap = { Count: number, ID: { number }, Cost: { number } }

const function push(heap: Heap, id: number, cost: number)
	const ids, costs = heap.ID, heap.Cost
	local at = heap.Count + 1
	heap.Count = at
	while at > 1 do
		const above = at // 2
		if costs[above] <= cost then
			break
		end
		ids[at], costs[at] = ids[above], costs[above]
		at = above
	end
	ids[at], costs[at] = id, cost
end

const function pop(heap: Heap): (number, number)
	const ids, costs, count = heap.ID, heap.Cost, heap.Count
	const id, cost = ids[1], costs[1]
	const last_id, last_cost = ids[count], costs[count]
	heap.Count = count - 1
	local at = 1
	while at * 2 < count do
		local below = at * 2
		if below + 1 < count and costs[below + 1] < costs[below] then
			below += 1
		end
		if costs[below] >= last_cost then
			break
		end
		ids[at], costs[at] = ids[below], costs[below]
		at = below
	end
	ids[at], costs[at] = last_id, last_cost
	return id, cost
end

--- The points to walk to, one after the other, or nil when standing still is fine. Tries the ways to every point
--- around. What the boss does on the way, the jump too, is played through together with the walk.
const function Step(arena: Arena, me: FlatPosition, boss: FlatPosition, options: KeepOptions): { ArenaPoint }?
	const start = Nearest(arena, me)
	const speed = options.Speed
	if not start or speed <= 0 then
		return nil
	end

	--shortest ways, where a step near the boss counts longer. Further away than this is too late for anything
	const reach = speed * HORIZON * 1.1
	const cost: { [number]: number } = { [start] = 0 }
	const length_to: { [number]: number } = { [start] = 0 }
	const came_from: { [number]: number } = {}
	const done: { [number]: boolean? } = {}
	const order: { number } = {}
	const heap: Heap = { Count = 0, ID = {}, Cost = {} }
	push(heap, start, 0)
	while heap.Count > 0 do
		const current = pop(heap)
		if done[current] then
			continue
		end
		done[current] = true
		table.insert(order, current)
		const length = length_to[current]
		if length > reach then
			continue
		end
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
				length_to[next_id] = length + point.Lengths[i]
				came_from[next_id] = current
				push(heap, next_id, value)
			end
		end
	end

	local best: number?
	local best_score = -math.huge
	for _, goal in order do
		const back = { goal }
		while came_from[back[#back]] do
			table.insert(back, came_from[back[#back]])
		end
		const way: { number } = {}
		for i = #back, 1, -1 do
			table.insert(way, arena[back[i]].X)
			table.insert(way, arena[back[i]].Z)
		end

		--where both are in the end, when the boss only walks
		local x, z, boss_x, boss_z = me.X, me.Z, boss.X, boss.Z
		local at = 1
		for _ = TICK, HORIZON, TICK do
			local walk = speed * TICK
			while way[at] and walk > 0 do
				const dx, dz = way[at] - x, way[at + 1] - z
				const length = math.sqrt(dx * dx + dz * dz)
				if length <= walk then
					x, z = way[at], way[at + 1]
					walk -= length
					at += 2
				else
					x += dx / length * walk
					z += dz / length * walk
					walk = 0
				end
			end
			const dx, dz = x - boss_x, z - boss_z
			const distance = math.sqrt(dx * dx + dz * dz)
			if distance > 1 then
				const follow = math.min(options.BossSpeed * TICK / distance, 1)
				boss_x += dx * follow
				boss_z += dz * follow
			end
		end

		const last = math.sqrt((x - boss_x) ^ 2 + (z - boss_z) ^ 2)
		const good = math.min(last, KEEP) * KEEP_WORTH - math.max(last - options.Far, 0) + arena[goal].Open * OPEN
		if good <= best_score + 0.5 then
			continue
		end
		const bad = options.Judge(way, (good - best_score) / BAD)
		const score = good - bad * BAD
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
		return if math.abs(first.X - me.X) + math.abs(first.Z - me.Z) > 2 then { first } else nil
	end
	const way: { ArenaPoint } = {}
	local step = best
	while step ~= start do
		table.insert(way, 1, arena[step])
		step = came_from[step]
	end
	--walking back to the nearest point first would cost time when the next one is right ahead
	const next_point = way[1]
	const ahead = (next_point.X - first.X) * (me.X - first.X) + (next_point.Z - first.Z) * (me.Z - first.Z)
	const off = math.sqrt((first.X - me.X) ^ 2 + (first.Z - me.Z) ^ 2)
	if ahead < 0 and off > 2 then
		table.insert(way, 1, first)
	end
	return way
end

return {
	Build = Build,
	Nearest = Nearest,
	Step = Step,
}

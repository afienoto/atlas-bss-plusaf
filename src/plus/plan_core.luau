--!strict
-- The way through everything in a field: Precise targets until they are shot, falling stars and coconuts in the moment
-- they come down, lobs where they land, and tokens while they are there. No Roblox access.

export type PlanItem = {
	ID: any,
	X: number,
	Z: number,
	--- How close to the middle the way has to come
	Radius: number,
	--- Seconds from now: too early does not count, too late is missed
	From: number,
	To: number,
	--- How long to stay there
	Hold: number,
	Value: number,
	--- Targets of one bee belong together
	Group: any?,
	--- Only one of these counts, like the places where one lob comes down
	Either: any?,
	--- What it is, for the Farming Check
	Kind: string?,
}
export type Plan = {
	ID: any,
	--- Where to walk now
	X: number,
	Z: number,
	--- Seconds from now at which the way goes on
	Leave: number,
	--- The first one
	Item: PlanItem,
	--- The one after it, nil when it is the last
	Then: PlanItem?,
	--- Seconds that are left over before it is time to go to the first one. Only when it is too early for it now.
	Spare: number,
	Count: number,
	Value: number,
}
type Blocked = (from_x: number, from_z: number, to_x: number, to_z: number) -> boolean

--- More than this would take too long to look at, in a frame of a phone
const MOST = 14
--- How many steps ahead, and how many of the best ways so far go on with every step
const DEPTH, WIDTH = 6, 8
--- What comes later is worth less, because in the same time something else could be collected. After this many seconds
--- it is a bit more than a third. What can wait is left for later by that, and what is soon over goes first.
const PATIENCE = 5
--- The one it is walking to already is worth a bit more, so it does not turn around for nothing
const STAY = 1.12
--- What a second later on is worth about, and a part of a group that is not complete yet
const LATER, PART = 2, 0.5

const function length(x: number, z: number): number
	return math.sqrt(x * x + z * z)
end

--- The point of a circle that is best to pass on the way from one place to another: straight through when the line
--- crosses it, else the corner is cut as much as the circle allows.
const function Corner(
	from_x: number,
	from_z: number,
	x: number,
	z: number,
	radius: number,
	to_x: number,
	to_z: number
): (number, number)
	const ax, az = from_x - x, from_z - z
	const away = length(ax, az)
	if away <= radius then
		return from_x, from_z
	end

	const lx, lz = to_x - from_x, to_z - from_z
	const line = lx * lx + lz * lz
	if line > 0 then
		const part = math.clamp(-(ax * lx + az * lz) / line, 0, 1)
		const px, pz = from_x + lx * part, from_z + lz * part
		if length(px - x, pz - z) <= radius then
			return px, pz
		end
	end

	--between the two directions, found in a few steps
	const bx, bz = to_x - x, to_z - z
	const far = length(bx, bz)
	local ux, uz = ax / away, az / away
	if far > 0 then
		ux, uz = ux + bx / far, uz + bz / far
	end
	const size = length(ux, uz)
	if size < 0.01 then
		return x, z
	end
	return x + ux / size * radius, z + uz / size * radius
end

--- How far it is out of the circle from a place in it, in a direction of length 1
const function Exit(x: number, z: number, item: PlanItem, ux: number, uz: number): number
	const ax, az = x - item.X, z - item.Z
	const b = ax * ux + az * uz
	const inside = b * b - (ax * ax + az * az - item.Radius * item.Radius)
	return if inside <= 0 then 0 else math.max(-b + math.sqrt(inside), 0)
end

--- One way through some of the items. The last one of it is not passed yet: where to pass it depends on the next one.
type Way = {
	X: number,
	Z: number,
	Time: number,
	--- Without the last one
	Value: number,
	Used: number,
	Count: number,
	Last: number,
	First: number,
	Second: number,
	FirstX: number,
	FirstZ: number,
	FirstLeave: number,
	--- With the last one
	Total: number,
	Done: number,
	--- What it may still bring, to choose which ways go on
	Hope: number,
}

--- The items that are looked at: everything that is soon over, then what is worth the most for its way
const function choose(items: { PlanItem }, x: number, z: number, speed: number): { PlanItem }
	const list: { PlanItem } = {}
	const worth: { [PlanItem]: number } = {}
	for _, item in items do
		const way = math.max(length(item.X - x, item.Z - z) - item.Radius, 0) / speed
		if way <= item.To then
			table.insert(list, item)
			const group = if item.Group ~= nil then 1 else 0
			worth[item] = (item.Value + group) * math.exp(-math.max(way, item.From) / PATIENCE)
		end
	end
	if #list > MOST then
		table.sort(list, function(a: PlanItem, b: PlanItem): boolean
			return worth[a] > worth[b]
		end)
		for i = #list, MOST + 1, -1 do
			list[i] = nil
		end
	end
	return list
end

--- The best way through the items. `open` is how many of a group are not touched yet, `bonus` what a complete group
--- is worth on top, `heading` the ID of the one it is walking to.
const function Best(
	start_x: number,
	start_z: number,
	speed: number,
	items: { PlanItem },
	open: { [any]: number },
	bonus: number,
	blocked: Blocked?,
	heading: any?
): Plan?
	if speed <= 0 or #items == 0 then
		return nil
	end
	const list = choose(items, start_x, start_z, speed)
	const count = #list
	if count == 0 then
		return nil
	end

	--which ones are over with one of them, and which ones make a group complete
	const excludes: { number }, groups: { number } = table.create(count, 0), table.create(count, 0)
	for i, item in list do
		local out, group, members = bit32.lshift(1, i), 0, 0
		for j, other in list do
			if item.Either ~= nil and other.Either == item.Either then
				out = bit32.bor(out, bit32.lshift(1, j))
			end
			if item.Group ~= nil and other.Group == item.Group then
				group = bit32.bor(group, bit32.lshift(1, j))
				members += 1
			end
		end
		excludes[i] = out
		--one of them is out of reach: the group can't be completed any more
		groups[i] = if members > 0 and members >= (open[item.Group] or members) then group else 0
	end

	--- Puts a way into the list of the best ones, if it is one of them. `value` is what it is worth without the last one.
	--- The table is only made for those, a phone notices the difference.
	const function add(
		list_of: { Way },
		x: number,
		z: number,
		time: number,
		value: number,
		used: number,
		last: number,
		before: Way?,
		first_x: number,
		first_z: number,
		first_leave: number
	)
		const item = list[last]
		const away = length(item.X - x, item.Z - z)
		const arrival = time + math.max(away - item.Radius, 0) / speed
		if arrival > item.To then
			return
		end
		const done = math.max(arrival, item.From) + item.Hold
		const discount = math.exp(-done / PATIENCE)
		local worth = item.Value
		if not before and heading ~= nil and item.ID == heading then
			worth *= STAY
		end
		const group = groups[last]
		const complete = group ~= 0 and bit32.band(used, group) == group
		if complete then
			worth += bonus
		end
		const total = value + worth * discount
		local hope = total + LATER * discount
		if group ~= 0 and not complete then
			hope += PART * bonus * discount
		end

		local size = #list_of
		const worst = list_of[WIDTH]
		if worst and worst.Hope >= hope or blocked and blocked(x, z, item.X, item.Z) then
			return
		end
		for i, other in list_of do
			if other.Used == used and other.Last == last then
				--the same things in another order
				if other.Hope >= hope then
					return
				end
				table.remove(list_of, i)
				size -= 1
				break
			end
		end
		local index = size + 1
		while index > 1 and list_of[index - 1].Hope < hope do
			index -= 1
		end
		if index > WIDTH then
			return
		end
		table.insert(list_of, index, {
			X = x,
			Z = z,
			Time = time,
			Value = value,
			Used = used,
			Count = if before then before.Count + 1 else 1,
			Last = last,
			First = if before then before.First else last,
			Second = if before then if before.Count == 1 then last else before.Second else 0,
			FirstX = first_x,
			FirstZ = first_z,
			FirstLeave = first_leave,
			Total = total,
			Done = done,
			Hope = hope,
		})
		list_of[WIDTH + 1] = nil
	end

	local ways: { Way } = {}
	for i in list do
		add(ways, start_x, start_z, 0, 0, excludes[i], i, nil, 0, 0, 0)
	end
	local best: Way?
	for _, way in ways do
		if not best or way.Total > best.Total then
			best = way
		end
	end

	for _ = 2, DEPTH do
		const longer: { Way } = {}
		for _, way in ways do
			const last = list[way.Last]
			for i, item in list do
				if bit32.btest(way.Used, bit32.lshift(1, i)) then
					continue
				end
				local x, z = Corner(way.X, way.Z, last.X, last.Z, last.Radius, item.X, item.Z)
				const there = way.Time + length(x - way.X, z - way.Z) / speed
				if there > last.To then
					continue
				end
				const leave = math.max(there, last.From) + last.Hold
				if leave > item.To then
					continue
				end
				const first = way.Count == 1
				const first_x, first_z = if first then x else way.FirstX, if first then z else way.FirstZ
				if leave > there then
					--it does not stand still there, it goes on slowly as far as the circle goes
					const dx, dz = item.X - x, item.Z - z
					const far = length(dx, dz)
					if far > 0.01 then
						const step = math.min(speed * (leave - there), Exit(x, z, last, dx / far, dz / far), far)
						x, z = x + dx / far * step, z + dz / far * step
					end
				end
				add(
					longer,
					x,
					z,
					leave,
					way.Value + (way.Total - way.Value) * math.exp((way.Done - leave) / PATIENCE),
					bit32.bor(way.Used, excludes[i]),
					i,
					way,
					first_x,
					first_z,
					if first then leave else way.FirstLeave
				)
			end
		end
		if #longer == 0 then
			break
		end
		for _, way in longer do
			if not best or way.Total > best.Total then
				best = way
			end
		end
		ways = longer
	end
	if not best then
		return nil
	end

	const item = list[best.First]
	const away = length(item.X - start_x, item.Z - start_z)
	const way = math.max(away - item.Radius, 0) / speed
	local goal_x, goal_z, leave = best.FirstX, best.FirstZ, best.FirstLeave
	if best.Count == 1 then
		const part = if away > item.Radius then (away - item.Radius) / away else 0
		goal_x, goal_z = start_x + (item.X - start_x) * part, start_z + (item.Z - start_z) * part
		leave = best.Done
	end
	return {
		ID = item.ID,
		X = goal_x,
		Z = goal_z,
		Leave = leave,
		Item = item,
		Then = list[best.Second],
		Spare = if item.From > way then math.max(item.To - way, 0) else 0,
		Count = best.Count,
		Value = best.Total,
	}
end

return { Corner = Corner, Exit = Exit, Best = Best }

--!strict
-- The way through everything that has to be touched in time: Precise targets until they are shot, and falling stars
-- in the moment they come down. No Roblox access.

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
}
export type Plan = {
	ID: any,
	--- Where to walk now
	X: number,
	Z: number,
	--- Seconds from now at which the way goes on
	Leave: number,
	--- Seconds that are left over before it is time to go to the first one. Only when it is too early for it now.
	Spare: number,
	Count: number,
	Value: number,
}
type Blocked = (from_x: number, from_z: number, to_x: number, to_z: number) -> boolean

--- More than this would take too long to look at, in a frame of a phone
const MOST = 8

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

--- The best way through the items. `open` is how many of a group are not touched yet, `bonus` what a complete group
--- is worth on top.
const function Best(
	start_x: number,
	start_z: number,
	speed: number,
	items: { PlanItem },
	open: { [any]: number },
	bonus: number,
	blocked: Blocked?
): Plan?
	if speed <= 0 or #items == 0 then
		return nil
	end

	local list = items
	if #list > MOST then
		--the ones that are soon over and near go first
		list = table.clone(items)
		const function rank(item: PlanItem): number
			return item.To + length(item.X - start_x, item.Z - start_z) / speed
		end
		table.sort(list, function(a: PlanItem, b: PlanItem): boolean
			return rank(a) < rank(b)
		end)
		for i = #list, MOST + 1, -1 do
			list[i] = nil
		end
	end

	local best: Plan?
	local best_end = math.huge
	local first: PlanItem?
	local first_x, first_z, first_leave = 0, 0, 0
	const function spare(item: PlanItem): number
		const way = math.max(length(item.X - start_x, item.Z - start_z) - item.Radius, 0) / speed
		return if item.From > way then math.max(item.To - way, 0) else 0
	end
	const used: { [number]: boolean } = {}
	const left = table.clone(open)

	local visit: (number, number, number, number, number, PlanItem) -> ()
	--- `item` is the one being walked to from x, z. Everything before it is already counted
	visit = function(x: number, z: number, time: number, value: number, count: number, item: PlanItem)
		const way = math.max(length(item.X - x, item.Z - z) - item.Radius, 0)
		const arrival = time + way / speed
		if arrival > item.To or blocked and blocked(x, z, item.X, item.Z) then
			return
		end

		const group = item.Group
		const missing = if group ~= nil then (left[group] or 1) - 1 else -1
		const worth = value + item.Value + (if missing == 0 then bonus else 0)
		const done = math.max(arrival, item.From) + item.Hold
		if not best or worth > best.Value or worth == best.Value and done < best_end then
			const head = first or item
			local goal_x, goal_z, leave = first_x, first_z, first_leave
			if not first then
				const away = length(item.X - x, item.Z - z)
				const part = if away > item.Radius then (away - item.Radius) / away else 0
				goal_x, goal_z = x + (item.X - x) * part, z + (item.Z - z) * part
				leave = done
			end
			best = {
				ID = head.ID,
				X = goal_x,
				Z = goal_z,
				Leave = leave,
				Spare = spare(head),
				Count = count + 1,
				Value = worth,
			}
			best_end = done
		end

		if group ~= nil then
			left[group] = missing
		end
		for i, following in list do
			if used[i] then
				continue
			end
			const px, pz = Corner(x, z, item.X, item.Z, item.Radius, following.X, following.Z)
			const there = time + length(px - x, pz - z) / speed
			if there > item.To then
				continue
			end
			const leave = math.max(there, item.From) + item.Hold
			const was_first = first
			if not was_first then
				first, first_x, first_z, first_leave = item, px, pz, leave
			end
			used[i] = true
			visit(px, pz, leave, worth, count + 1, following)
			used[i] = false
			first = was_first
		end
		if group ~= nil then
			left[group] = missing + 1
		end
	end

	for i, item in list do
		used[i] = true
		visit(start_x, start_z, 0, 0, 0, item)
		used[i] = false
	end
	return best
end

return { Corner = Corner, Best = Best }

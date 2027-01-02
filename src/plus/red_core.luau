--!strict
-- Decisions for red hives: the way through Precise targets, when to refresh Precision and where to
-- stand in flames. No Roblox access.

export type RouteTarget = {
	ID: any,
	Group: number,
	X: number,
	Z: number,
	--- Seconds the target can still be activated
	Left: number,
}
export type FlatPoint = { X: number, Z: number }
type WayBlocked = (from_x: number, from_z: number, to_x: number, to_z: number) -> boolean

--- Targets are activated within 4.25 studs, this is how close a walk gets
const REACH = 2
const LATENCY = 0.15
--- Two bees can shoot at once. More than this would only cost time to look at.
const MOST_TARGETS = 6
--- All three targets of a bee give Precision, one or two only Focus tokens
const GROUP_VALUE = 2

--- The order that activates the most targets before they expire, complete groups first. `open` is how many
--- targets of a group are not activated yet, counting the ones left out of `targets`.
const function Route(
	start_x: number,
	start_z: number,
	speed: number,
	targets: { RouteTarget },
	open: { [number]: number },
	blocked: WayBlocked?
): { any }
	if speed <= 0 then
		return {}
	end

	const is_blocked: WayBlocked = blocked or function()
		return false
	end
	const list = table.clone(targets)
	if #list > MOST_TARGETS then
		table.sort(list, function(a: RouteTarget, b: RouteTarget): boolean
			const ax, az, bx, bz = a.X - start_x, a.Z - start_z, b.X - start_x, b.Z - start_z
			return ax * ax + az * az < bx * bx + bz * bz
		end)
		for i = #list, MOST_TARGETS + 1, -1 do
			list[i] = nil
		end
	end

	local best: { any } = {}
	local best_value, best_time = 0, math.huge
	const used: { [number]: boolean } = {}
	const order: { any } = {}
	const left = table.clone(open)

	const function visit(x: number, z: number, time: number, value: number)
		if value > best_value or value == best_value and time < best_time and value > 0 then
			best = table.clone(order)
			best_value, best_time = value, time
		end

		for i, target in list do
			if used[i] then
				continue
			end

			const dx, dz = target.X - x, target.Z - z
			const walk = math.max(math.sqrt(dx * dx + dz * dz) - REACH, 0) / speed
			const arrival = time + walk
			const cut_off = is_blocked(x, z, target.X, target.Z)
			if arrival + LATENCY > target.Left or cut_off then
				continue
			end

			const group = target.Group
			const missing = (left[group] or 1) - 1
			used[i] = true
			left[group] = missing
			table.insert(order, target.ID)
			visit(target.X, target.Z, arrival, value + 1 + (if missing == 0 then GROUP_VALUE else 0))
			table.remove(order)
			left[group] = missing + 1
			used[i] = false
		end
	end

	visit(start_x, start_z, 0, 0)
	return best
end

--- Follows which targets the server really activated. It sees the player a moment later than the player does, and
--- only a few times a second, so running over a target can miss it. A target that is not confirmed in time is
--- walked to again. How long the character stays on every target is found out from that: a bit longer after each one
--- the server missed, a bit shorter after each one it saw.
const FIRST_DELAY = 0.3
const LEAST_GRACE, MOST_GRACE = 0.25, 0.9
const MORE_STAY, LESS_STAY, MOST_STAY = 0.03, 0.006, 0.15

const function NewConfirm()
	local delay = FIRST_DELAY
	local stay = 0
	const reached: { [any]: number } = {}
	const again: { [any]: boolean } = {}
	const stood: { [any]: string? } = {}
	const self = {}

	const function grace(): number
		return math.clamp(delay * 1.3 + 0.1, LEAST_GRACE, MOST_GRACE)
	end

	--- The player stood on it. `left` is for how long it can still be touched.
	function self.Reached(id: any, now: number, left: number?)
		reached[id] = now
		if stood[id] ~= "server" then
			stood[id] = if left and left < delay then "late" else "server"
		end
	end

	--- "server" when the player was on a target in time, "late" when it was too late for the server to see it. It is
	--- forgotten with that.
	function self.Stood(id: any): string?
		const was = stood[id]
		stood[id] = nil
		return was
	end

	--- The server says it is active
	function self.Touched(id: any, now: number)
		const at = reached[id]
		if at then
			delay = delay * 0.8 + math.clamp(now - at, 0, MOST_GRACE) * 0.2
		end
		if not again[id] then
			stay = math.max(stay - LESS_STAY, 0)
		end
		reached[id], again[id] = nil, nil
	end

	--- Whether to leave a target alone: it was reached a moment ago and the answer can still come
	function self.Waiting(id: any, now: number): boolean
		const at = reached[id]
		if not at then
			return false
		elseif now - at < grace() then
			return true
		end
		if not again[id] then
			again[id] = true
			stay = math.min(stay + MORE_STAY, MOST_STAY)
		end
		reached[id] = nil
		return false
	end

	function self.Forget(id: any)
		reached[id], again[id] = nil, nil
	end

	--- Seconds to stay on a target that is not confirmed yet
	function self.Stay(): number
		return stay
	end

	--- Seconds from standing on a target to the answer of the server
	function self.Delay(): number
		return delay
	end

	return self
end

const PRECISION_SECONDS = 60
const MAX_COMBO = 10
const DEFAULT_GAP = 10

--- Whether Precision needs the next group of targets. `gap` is the usual time between two groups: with few
--- Precise Bees the refresh has to start earlier.
const function NeedsPrecision(started: number?, combo: number?, now: number, gap: number?): boolean
	if not started or not combo or combo < MAX_COMBO then
		return true
	end
	const left = PRECISION_SECONDS - (now - started)
	return left <= math.clamp((gap or DEFAULT_GAP) * 2, 20, 40)
end

--- A Precise Mark needs targets left out, so there must be time for another group before Precision ends
const function CanSpareForMark(started: number?, combo: number?, now: number, gap: number?): boolean
	if not started or not combo or combo < MAX_COMBO then
		return false
	end
	const left = PRECISION_SECONDS - (now - started)
	return left > math.clamp((gap or DEFAULT_GAP) * 2, 20, 40) + 10
end

--- Follows how often groups of targets appear
const function Gap(old: number?, since_last: number): number?
	if since_last < 1 or since_last > 60 then
		return old
	end
	return if old then old * 0.7 + since_last * 0.3 else since_last
end

--- The place with the most points within `range`, and the closest to them. The best circle can always be
--- moved until it touches two points or is centred on one, so only those places are looked at.
const function BestSpot(
	points: { FlatPoint },
	range: number,
	allowed: ((number, number) -> boolean)?
): (FlatPoint?, number)
	const total = #points
	const range_sq = range * range + 0.01
	local best: FlatPoint?
	local best_count, best_spread = 0, math.huge

	const function look(x: number, z: number)
		local count, spread, sum_x, sum_z = 0, 0, 0, 0
		for i = 1, total do
			--not enough points left to beat the best
			if count + total - i + 1 < best_count then
				return
			end
			const point = points[i]
			const dx, dz = point.X - x, point.Z - z
			const distance = dx * dx + dz * dz
			if distance <= range_sq then
				count += 1
				spread += distance
				sum_x += point.X
				sum_z += point.Z
			end
		end
		if count == 0 or count < best_count then
			return
		end

		--the middle of the points is closer to all of them, if it keeps every one in range
		const middle_x, middle_z = sum_x / count, sum_z / count
		local kept, middle_spread = 0, 0
		for i = 1, total do
			const dx, dz = points[i].X - middle_x, points[i].Z - middle_z
			const distance = dx * dx + dz * dz
			if distance <= range_sq then
				kept += 1
				middle_spread += distance
			end
		end
		if kept >= count then
			count, spread, x, z = kept, middle_spread, middle_x, middle_z
		end

		if (count > best_count or spread < best_spread - 0.01) and (not allowed or allowed(x, z)) then
			best = { X = x, Z = z }
			best_count, best_spread = count, spread
		end
	end

	for i = 1, total do
		look(points[i].X, points[i].Z)
	end
	for i = 1, total - 1 do
		for j = i + 1, total do
			const a, b = points[i], points[j]
			const dx, dz = b.X - a.X, b.Z - a.Z
			const apart = dx * dx + dz * dz
			if apart > 4 * range * range or apart < 0.01 then
				continue
			end
			const middle_x, middle_z = (a.X + b.X) / 2, (a.Z + b.Z) / 2
			const height = math.sqrt(math.max(range * range - apart / 4, 0) / apart)
			look(middle_x - dz * height, middle_z + dx * height)
			look(middle_x + dz * height, middle_z - dx * height)
		end
	end
	return best, best_count
end

return {
	NewConfirm = NewConfirm,
	Route = Route,
	NeedsPrecision = NeedsPrecision,
	CanSpareForMark = CanSpareForMark,
	Gap = Gap,
	BestSpot = BestSpot,
}

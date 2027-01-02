--!strict
-- Stays out of attacks, with no Roblox access. Every danger says where it will be and when it hurts. All places around
-- the player are tried: the walk there is played through together with the dangers, and the best one is taken.

export type DodgePoint = { read X: number, read Z: number }
--- Where a danger is after so many seconds from now
export type DodgeStep = { X: number, Z: number, T: number }
export type Danger = {
	Name: string,
	--- In order of time. After the last one it stays there
	Way: { DodgeStep },
	Radius: number,
	--- Seconds from now until it begins to hurt, and until that is over
	From: number,
	To: number,
	--- It walks after the player this fast, from the first place of its way
	Follow: number?,
	--- This many seconds before it hurts the player has to be on the way, when that is more than usual
	Early: number?,
	--- It waits at the first place, and when it begins to hurt it jumps this fast to where the player is then
	Leap: number?,
}
--- A place to be in while nothing is dangerous, like the good light
export type DodgeWish = { read X: number, read Z: number, read Range: number }
export type DodgeRoom = {
	--- Studs a second of the player
	read Speed: number,
	--- The field
	read X: number,
	read Z: number,
	read HalfX: number,
	read HalfZ: number,
	read Wish: DodgeWish?,
	--- How much being in that place counts: more with a lot of health left
	read Away: number?,
}

--- How far ahead everything is played, and in what steps
const SECONDS, TICK = 1.6, 0.1
--- A hit that is that close has to be walked away from now
const ALARM = 0.7
--- While it gets away, it goes on until no hit comes this soon
const CALM = 1.1
--- Studs around a danger that are avoided when there is another place
const MARGIN = 2.5
const DIRECTIONS = 16
--- These are tried in all directions, and the others only in the best one and next to it
const DISTANCES = { 10, 24 }
const FINER = { 5, 16, 34 }
--- How bad it is: being hit, being next to it, not being in the wanted place, and a stud of walking
const HIT, CLOSE, AWAY, WALK = 10, 0.6, 1.5, 0.004
--- The goal from before is kept until another one is this much better, so the player does not turn all the time
const KEEP = 0.5

--- A phone has no time for more of them, and the far ones change nothing
const MOST = 10

--- The dangers that can reach a place the player can reach, the closest ones when there are many
const function Near(me: DodgePoint, dangers: { Danger }, speed: number): { Danger }
	const reach = speed * SECONDS + MARGIN
	type Found = { Danger: Danger, Away: number }
	const found: { Found } = {}
	for _, danger in dangers do
		if danger.From > SECONDS or danger.To < 0 then
			continue
		end
		local closest = math.huge
		for i, step in danger.Way do
			local x, z = step.X, step.Z
			const before = danger.Way[i - 1]
			if before then
				--the closest place of this part of its way
				const dx, dz = step.X - before.X, step.Z - before.Z
				const length = dx * dx + dz * dz
				const part = if length > 0
					then math.clamp(((me.X - before.X) * dx + (me.Z - before.Z) * dz) / length, 0, 1)
					else 1
				x, z = before.X + dx * part, before.Z + dz * part
			end
			closest = math.min(closest, math.sqrt((x - me.X) ^ 2 + (z - me.Z) ^ 2))
		end
		const more = (danger.Follow or 0) * SECONDS
			+ (if danger.Leap then danger.Leap * math.min(danger.To, SECONDS) else 0)
		const away = closest - danger.Radius - more
		if away < reach then
			--one that hurts later can wait
			table.insert(found, { Danger = danger, Away = away + math.max(danger.From, 0) * speed })
		end
	end
	if #found > MOST then
		table.sort(found, function(a: Found, b: Found): boolean
			return a.Away < b.Away
		end)
	end
	const near: { Danger } = {}
	for i = 1, math.min(#found, MOST) do
		near[i] = found[i].Danger
	end
	return near
end

const function place_of(danger: Danger, time: number): (number, number)
	const way = danger.Way
	local before = way[1]
	if time <= before.T then
		return before.X, before.Z
	end
	for i = 2, #way do
		const step = way[i]
		if time <= step.T then
			const length = step.T - before.T
			const part = if length > 0 then (time - before.T) / length else 1
			return before.X + (step.X - before.X) * part, before.Z + (step.Z - before.Z) * part
		end
		before = step
	end
	return before.X, before.Z
end

--- Everything about the dangers that is the same for every goal, so it is worked out once: where the ones are that do
--- not care about the player, for every tick in which they hurt, as x, z, radius, early ...
type Ready = { Fixed: { { number } }, Movers: { Danger } }

const TICKS = math.round(SECONDS / TICK)

const function prepare(dangers: { Danger }): Ready
	const fixed: { { number } } = {}
	for tick = 1, TICKS + 1 do
		fixed[tick] = {}
	end
	const movers: { Danger } = {}
	for _, danger in dangers do
		if danger.Follow or danger.Leap then
			table.insert(movers, danger)
			continue
		end
		--a tick of room on both sides, the server is not exactly where the player sees things
		const first = math.max(math.ceil((danger.From - TICK) / TICK - 1e-6), 0)
		const last = if danger.To >= SECONDS then TICKS else math.floor((danger.To + TICK) / TICK + 1e-6)
		for tick = first, math.min(last, TICKS) do
			const x, z = place_of(danger, tick * TICK)
			const list = fixed[tick + 1]
			table.insert(list, x)
			table.insert(list, z)
			table.insert(list, danger.Radius)
			table.insert(list, danger.Early or 0)
		end
	end
	return { Fixed = fixed, Movers = movers }
end

--- Where each of the movers is in the game that is played now, and which way it jumps
const at_x: { number }, at_z: { number } = {}, {}
const leap_x: { number }, leap_z: { number } = {}, {}

--- Plays the walk to a goal. Returns how bad it is, and after how many seconds the first hit comes. `limit`: another
--- goal is this good already, so a worse one is not played to the end. `more`: where it goes on from there, as x, z, x,
--- z ...
const function play(
	me: DodgePoint,
	goal_x: number,
	goal_z: number,
	ready: Ready,
	room: DodgeRoom,
	limit: number,
	more: { number }?
): (number, number?)
	local x, z = me.X, me.Z
	local to_x, to_z = goal_x - x, goal_z - z
	const length = math.sqrt(to_x * to_x + to_z * to_z)
	if length > 0 then
		to_x /= length
		to_z /= length
	end
	const step = room.Speed * TICK
	local left, next_point = length, 1
	const fixed, movers = ready.Fixed, ready.Movers
	for i, danger in movers do
		const start = danger.Way[1]
		at_x[i], at_z[i] = start.X, start.Z
		leap_x[i], leap_z[i] = 0, 0
	end

	const wish = room.Wish
	const wish_x, wish_z = if wish then wish.X else 0, if wish then wish.Z else 0
	const wish_sq = if wish then wish.Range * wish.Range else math.huge
	const away = (room.Away or AWAY) * TICK
	local cost = length * WALK
	local first: number?, early = nil, 0
	for tick = 0, TICKS do
		const time = tick * TICK
		local walk = if tick > 0 then step else 0
		while walk > 0 and left > 0 do
			const part = math.min(walk, left)
			x += to_x * part
			z += to_z * part
			walk -= part
			left -= part
			while more and left <= 0 and more[next_point] do
				to_x, to_z = more[next_point] - x, more[next_point + 1] - z
				left = math.sqrt(to_x * to_x + to_z * to_z)
				if left > 0 then
					to_x /= left
					to_z /= left
				end
				next_point += 2
			end
		end

		--what comes soon is known for sure, and there is less time to do something about it
		const weight = 1.25 - time / SECONDS
		const list = fixed[tick + 1]
		for i = 1, #list, 4 do
			const dx, dz, radius = x - list[i], z - list[i + 1], list[i + 2]
			const far = dx * dx + dz * dz
			if far < radius * radius then
				cost += HIT * TICK * weight * (2 - math.sqrt(far) / radius)
				if not first then
					first, early = time, list[i + 3]
				end
			elseif far < (radius + MARGIN) * (radius + MARGIN) then
				cost += CLOSE * TICK * weight * (1 - (math.sqrt(far) - radius) / MARGIN)
			end
		end
		for i, danger in movers do
			local danger_x, danger_z = at_x[i], at_z[i]
			local dx, dz = x - danger_x, z - danger_z
			const leap = danger.Leap
			if leap then
				if time >= danger.From then
					if leap_x[i] == 0 and leap_z[i] == 0 then
						const far = math.max(math.sqrt(dx * dx + dz * dz), 0.01)
						leap_x[i], leap_z[i] = dx / far, dz / far
					end
					const gone = leap * (math.min(time, danger.To) - math.max(danger.From, 0))
					dx -= leap_x[i] * gone
					dz -= leap_z[i] * gone
				end
			elseif tick > 0 then
				const far = math.sqrt(dx * dx + dz * dz)
				if far > 0.01 then
					const part = math.min((danger.Follow or 0) * TICK / far, 1)
					danger_x += dx * part
					danger_z += dz * part
					at_x[i], at_z[i] = danger_x, danger_z
					dx, dz = x - danger_x, z - danger_z
				end
			end
			if time < danger.From - TICK or time > danger.To + TICK then
				continue
			end
			const radius = danger.Radius
			const far = dx * dx + dz * dz
			if far < radius * radius then
				cost += HIT * TICK * weight * (2 - math.sqrt(far) / radius)
				if not first then
					first, early = time, danger.Early or 0
				end
			elseif far < (radius + MARGIN) * (radius + MARGIN) then
				cost += CLOSE * TICK * weight * (1 - (math.sqrt(far) - radius) / MARGIN)
			end
		end
		if wish then
			const dx, dz = x - wish_x, z - wish_z
			const far = dx * dx + dz * dz
			if far > wish_sq then
				cost += away * math.min(1 + (math.sqrt(far) - wish.Range) / 20, 3)
			end
		end
		if cost >= limit then
			break
		end
	end
	return cost, if first then first - early else nil
end

const function Play(me: DodgePoint, goal: DodgePoint, dangers: { Danger }, room: DodgeRoom): (number, number?)
	return play(me, goal.X, goal.Z, prepare(dangers), room, math.huge)
end

--- For many ways between the same dangers: a way is x, z, x, z ... from the first point to the last
const function Judge(
	me: DodgePoint,
	dangers: { Danger },
	room: DodgeRoom
): (way: { number }, limit: number) -> (number, number?)
	const ready = prepare(Near(me, dangers, room.Speed))
	return function(way: { number }, limit: number): (number, number?)
		return play(me, way[1], way[2], ready, room, limit, table.move(way, 3, #way, 1, {}))
	end
end

--- Where to walk to now. Nil when the way the player is on is fine: `heading` is where that leads within a moment.
--- `before` is the answer from a moment ago, while it still gets away. Outside of the wanted place it says the way there
--- too, because the straight one can lead through a danger.
const function Goal(
	me: DodgePoint,
	heading: DodgePoint,
	dangers: { Danger },
	room: DodgeRoom,
	before: DodgePoint?
): DodgePoint?
	const near = Near(me, dangers, room.Speed)
	const wish = room.Wish
	const outside = wish ~= nil and (me.X - wish.X) ^ 2 + (me.Z - wish.Z) ^ 2 > wish.Range * wish.Range
	if #near == 0 then
		return if outside then wish else nil
	end
	const ready = prepare(near)
	if not outside then
		const _, hit = play(me, heading.X, heading.Z, ready, room, math.huge)
		if not hit or hit > (if before then CALM else ALARM) then
			return nil
		end
	end

	const least_x, most_x = room.X - room.HalfX, room.X + room.HalfX
	const least_z, most_z = room.Z - room.HalfZ, room.Z + room.HalfZ
	local best_x, best_z = me.X, me.Z
	local best_cost = play(me, best_x, best_z, ready, room, math.huge)
	const function try(goal_x: number, goal_z: number)
		const x, z = math.clamp(goal_x, least_x, most_x), math.clamp(goal_z, least_z, most_z)
		const cost = play(me, x, z, ready, room, best_cost)
		if cost < best_cost then
			best_x, best_z, best_cost = x, z, cost
		end
	end
	--the good ones first, then the others are seen to be worse sooner
	local before_cost = math.huge
	if before then
		before_cost = play(me, before.X, before.Z, ready, room, math.huge)
		if before_cost < best_cost then
			best_x, best_z, best_cost = before.X, before.Z, before_cost
		end
	end
	if wish then
		try(wish.X, wish.Z)
		for i = 1, 8 do
			const turn = i / 8 * 2 * math.pi
			try(wish.X + math.cos(turn) * wish.Range * 0.7, wish.Z + math.sin(turn) * wish.Range * 0.7)
		end
	end
	for _, distance in DISTANCES do
		for i = 1, DIRECTIONS do
			const turn = i / DIRECTIONS * 2 * math.pi
			try(me.X + math.cos(turn) * distance, me.Z + math.sin(turn) * distance)
		end
	end
	const way_x, way_z = best_x - me.X, best_z - me.Z
	const way = math.sqrt(way_x * way_x + way_z * way_z)
	if way > 1 then
		for side = -1, 1 do
			const turn = side * math.pi / DIRECTIONS
			const cos, sin = math.cos(turn) / way, math.sin(turn) / way
			const ux, uz = way_x * cos - way_z * sin, way_x * sin + way_z * cos
			for _, distance in FINER do
				try(me.X + ux * distance, me.Z + uz * distance)
			end
			if side ~= 0 then
				try(me.X + ux * way, me.Z + uz * way)
			end
		end
	end
	if before and before_cost < best_cost + KEEP then
		return before
	end
	return { X = best_x, Z = best_z }
end

--- How soon a danger has to hurt to walk around it, and how far ahead it is looked where it goes
const SOON, LOOK = 1.2, 0.6

--- Whether the straight way to something leads through a danger. Quick, for choosing between many things
const function Blocked(from: DodgePoint, to: DodgePoint, dangers: { Danger }): boolean
	const dx, dz = to.X - from.X, to.Z - from.Z
	const length = dx * dx + dz * dz
	for _, danger in dangers do
		if danger.From > SOON or danger.To <= 0 then
			continue
		end
		const radius = danger.Radius + 1
		for i = 1, 2 do
			const x, z = place_of(danger, if i == 1 then math.max(danger.From, 0) else math.max(danger.From, 0) + LOOK)
			const mx, mz = x - from.X, z - from.Z
			const part = if length > 0 then math.clamp((mx * dx + mz * dz) / length, 0, 1) else 0
			const far_x, far_z = mx - dx * part, mz - dz * part
			--who stands in it has to get out of it
			if part > 0 and far_x * far_x + far_z * far_z < radius * radius then
				return true
			end
		end
	end
	return false
end

return { Near = Near, Play = Play, Judge = Judge, Goal = Goal, Blocked = Blocked }

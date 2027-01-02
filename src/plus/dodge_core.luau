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
const DISTANCES = { 5, 10, 16, 24, 34 }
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

--- Plays the walk to a goal. Returns how bad it is, and after how many seconds the first hit comes. `limit`: another
--- goal is this good already, so a worse one is not played to the end.
const function Play(
	me: DodgePoint,
	goal: DodgePoint,
	dangers: { Danger },
	room: DodgeRoom,
	limit: number?
): (number, number?)
	local x, z = me.X, me.Z
	const to_x, to_z = goal.X - x, goal.Z - z
	const length = math.sqrt(to_x * to_x + to_z * to_z)
	const step = room.Speed * TICK
	const follow_x: { number }, follow_z: { number } = {}, {}
	const leap_x: { number? }, leap_z: { number } = {}, {}
	for i, danger in dangers do
		if danger.Follow or danger.Leap then
			follow_x[i], follow_z[i] = danger.Way[1].X, danger.Way[1].Z
		end
	end

	const wish = room.Wish
	const away = room.Away or AWAY
	local cost = length * WALK
	local first: number?
	local walked = 0
	const ticks = SECONDS / TICK
	for tick = 0, ticks do
		const time = tick * TICK
		if tick > 0 and walked < length then
			walked = math.min(walked + step, length)
			x, z = me.X + to_x / length * walked, me.Z + to_z / length * walked
		end

		--what comes soon is known for sure, and there is less time to do something about it
		const weight = 1.25 - time / SECONDS
		for i, danger in dangers do
			local danger_x, danger_z
			const follow, leap = danger.Follow, danger.Leap
			if leap then
				danger_x, danger_z = follow_x[i], follow_z[i]
				if time >= danger.From then
					if not leap_x[i] then
						const dx, dz = x - danger_x, z - danger_z
						const far = math.max(math.sqrt(dx * dx + dz * dz), 0.01)
						leap_x[i], leap_z[i] = dx / far, dz / far
					end
					const gone = leap * (math.min(time, danger.To) - math.max(danger.From, 0))
					danger_x += (leap_x[i] :: number) * gone
					danger_z += leap_z[i] * gone
				end
			elseif follow then
				danger_x, danger_z = follow_x[i], follow_z[i]
				if tick > 0 then
					const dx, dz = x - danger_x, z - danger_z
					const far = math.sqrt(dx * dx + dz * dz)
					if far > 0.01 then
						const part = math.min(follow * TICK / far, 1)
						danger_x += dx * part
						danger_z += dz * part
						follow_x[i], follow_z[i] = danger_x, danger_z
					end
				end
			else
				danger_x, danger_z = place_of(danger, time)
			end
			--a tick of room on both sides, the server is not exactly where the player sees things
			if time < danger.From - TICK or time > danger.To + TICK then
				continue
			end
			const dx, dz = x - danger_x, z - danger_z
			const free = math.sqrt(dx * dx + dz * dz) - danger.Radius
			if free < 0 then
				cost += HIT * TICK * weight * (1 - free / danger.Radius)
				first = first or time
			elseif free < MARGIN then
				cost += CLOSE * TICK * weight * (1 - free / MARGIN)
			end
		end
		if wish then
			const dx, dz = x - wish.X, z - wish.Z
			const off = math.sqrt(dx * dx + dz * dz) - wish.Range
			if off > 0 then
				cost += away * TICK * math.min(1 + off / 20, 3)
			end
		end
		if limit and cost >= limit then
			break
		end
	end
	return cost, first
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
	if not outside then
		const _, hit = Play(me, heading, near, room)
		if not hit or hit > (if before then CALM else ALARM) then
			return nil
		end
	end

	const least_x, most_x = room.X - room.HalfX, room.X + room.HalfX
	const least_z, most_z = room.Z - room.HalfZ, room.Z + room.HalfZ
	local best: DodgePoint = me
	local best_cost = Play(me, me, near, room)
	const function try(x: number, z: number)
		const goal = { X = math.clamp(x, least_x, most_x), Z = math.clamp(z, least_z, most_z) }
		const cost = Play(me, goal, near, room, best_cost)
		if cost < best_cost then
			best, best_cost = goal, cost
		end
	end
	for i = 1, DIRECTIONS do
		const turn = i / DIRECTIONS * 2 * math.pi
		const ux, uz = math.cos(turn), math.sin(turn)
		for _, distance in DISTANCES do
			try(me.X + ux * distance, me.Z + uz * distance)
		end
	end
	if wish then
		try(wish.X, wish.Z)
		for i = 1, 8 do
			const turn = i / 8 * 2 * math.pi
			try(wish.X + math.cos(turn) * wish.Range * 0.7, wish.Z + math.sin(turn) * wish.Range * 0.7)
		end
	end
	if before and Play(me, before, near, room) < best_cost + KEEP then
		return before
	end
	return best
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

return { Near = Near, Play = Play, Goal = Goal, Blocked = Blocked }

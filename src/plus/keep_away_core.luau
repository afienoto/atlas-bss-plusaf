--!strict
-- Where to go when a monster is too close, with no Roblox access. Every place of the field is tried out: the player
-- walks there, the monster follows, and what counts is how close it gets on the way.

export type Point = { X: number, Z: number }
export type Chase = {
	--- Studs a second of the player and the monster
	Speed: number,
	Follow: number,
}

--- Places that are tried, and how far from the edge of the field they are
const STEP = 8
const MARGIN = 4
--- How long the chase is played for, in steps of this length
const SECONDS, TICK = 1.5, 0.15
--- Keeping the distance on the way counts more than the distance at the end
const ON_THE_WAY = 3
--- The way that was chosen is kept until another one is this much better. Two ways that are as good would change
--- every frame, and the player would stay where the monster is
const KEEP = 4

--- Smallest distance between `mob` and the straight way from `from` to `to`
const function Closest(from: Point, to: Point, mob: Point): number
	const dx, dz = to.X - from.X, to.Z - from.Z
	const mx, mz = mob.X - from.X, mob.Z - from.Z
	const length_sq = dx * dx + dz * dz
	const part = if length_sq > 0 then math.clamp((mx * dx + mz * dz) / length_sq, 0, 1) else 0
	const x, z = mx - dx * part, mz - dz * part
	return math.sqrt(x * x + z * z)
end

--- How good a place is: how far the monster stays away on the way there, up to `radius`, and at the end
const function Score(me: Point, goal: Point, mob: Point, radius: number, chase: Chase): number
	local x, z, mob_x, mob_z = me.X, me.Z, mob.X, mob.Z
	local least, distance = math.huge, 0
	for _ = 1, SECONDS / TICK do
		const dx, dz = goal.X - x, goal.Z - z
		const left = math.sqrt(dx * dx + dz * dz)
		const step = math.min(chase.Speed * TICK, left)
		if left > 0.01 then
			x, z = x + dx / left * step, z + dz / left * step
		end
		const fx, fz = x - mob_x, z - mob_z
		const far = math.sqrt(fx * fx + fz * fz)
		const follow = math.min(chase.Follow * TICK, far)
		if far > 0.01 then
			mob_x, mob_z = mob_x + fx / far * follow, mob_z + fz / far * follow
		end
		distance = far - follow
		least = math.min(least, distance)
	end
	return math.min(least, radius) * ON_THE_WAY + math.min(distance, radius * 1.5)
end

--- The best place to run to. `before` is where it runs to already.
const function Escape(
	me: Point,
	mob: Point,
	center: Point,
	size: Point,
	radius: number,
	chase: Chase,
	before: Point?
): Point
	const half_x, half_z = math.max(size.X / 2 - MARGIN, 0), math.max(size.Z / 2 - MARGIN, 0)
	local best: Point = { X = me.X, Z = me.Z }
	local best_score, best_length = -1, math.huge

	for x = center.X - half_x, center.X + half_x, STEP do
		for z = center.Z - half_z, center.Z + half_z, STEP do
			const point = { X = x, Z = z }
			const score = Score(me, point, mob, radius, chase)
			const length = Closest(me, me, point)
			if score > best_score + 0.01 or score > best_score - 0.01 and length < best_length then
				best, best_score, best_length = point, score, length
			end
		end
	end
	if before and Closest(me, me, before) >= 2 and Score(me, before, mob, radius, chase) >= best_score - KEEP then
		return before
	end
	return best
end

export type Spot = { X: number, Z: number, Radius: number }

--- Directions that are tried to get out of a dangerous place
const DIRECTIONS = 16
--- This far outside of it is safe
const OUT = 1

--- The shortest way out of all dangerous places, as a direction of length 1. Nil when the player is in none.
const function StepOut(me: Point, spots: { Spot }, center: Point, size: Point): Point?
	const function inside(x: number, z: number, more: number): boolean
		for _, spot in spots do
			const dx, dz = x - spot.X, z - spot.Z
			if dx * dx + dz * dz < (spot.Radius + more) ^ 2 then
				return true
			end
		end
		return false
	end
	if not inside(me.X, me.Z, 0) then
		return nil
	end

	local best: Point?
	local best_far = math.huge
	for i = 1, DIRECTIONS do
		const turn = i / DIRECTIONS * 2 * math.pi
		const ux, uz = math.cos(turn), math.sin(turn)
		for far = 2, 40, 2 do
			const x, z = me.X + ux * far, me.Z + uz * far
			if math.abs(x - center.X) > size.X / 2 or math.abs(z - center.Z) > size.Z / 2 or far >= best_far then
				break
			elseif not inside(x, z, OUT) then
				best, best_far = { X = ux, Z = uz }, far
				break
			end
		end
	end
	return best
end

return { Closest = Closest, Escape = Escape, StepOut = StepOut }

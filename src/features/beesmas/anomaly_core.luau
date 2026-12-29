--!strict
-- Where to farm in the field of an anomaly, with no Roblox access. What fills the meters of all three is pollen, and
-- where it has to be collected is different: near a Bramble, under the good light, near a Bamboo Shoot.

--- A place to stay close to, and how far away from it is fine
export type AnomalySpot = { X: number, Z: number, Range: number }

--- A Bramble or Bamboo Shoot that needs pollen
export type AnomalyGoal = {
	ID: string,
	X: number,
	Z: number,
	--- 0 when it is new, 1 when it is done
	Done: number,
	--- Studs from its middle to where it still counts
	Reach: number,
}

--- One light of the Sunflower Beams. Outside of the good one there is no progress, and the others burn.
export type AnomalyLight = {
	Good: boolean,
	X: number,
	Z: number,
	VelX: number,
	VelZ: number,
	Radius: number,
	--- It shines, so it burns
	Lit: boolean,
}

--- A goal further away has to be this much closer to its end for every stud
const PER_STUD = 1 / 60
--- Somebody who changes the goal all the time finishes none
const STAY = 0.35

--- The goal that is finished soonest. `current` is the one that was worked on until now.
const function PickGoal(goals: { AnomalyGoal }, x: number, z: number, current: string?): AnomalyGoal?
	local best: AnomalyGoal?, best_cost = nil, math.huge
	for _, goal in goals do
		if goal.Done >= 1 then
			continue
		end
		const dx, dz = goal.X - x, goal.Z - z
		const cost = (1 - math.max(goal.Done, 0))
			+ math.sqrt(dx * dx + dz * dz) * PER_STUD
			- (if goal.ID == current then STAY else 0)
		if cost < best_cost then
			best, best_cost = goal, cost
		end
	end
	return best
end

--- Lights move, this is how far ahead to look
const LEAD = 0.5
--- Stay this far inside of the good light, and outside of the others
const INSIDE, OUTSIDE = 2, 2
const AROUND = 16

const function clearance(lights: { AnomalyLight }, x: number, z: number): number
	local least = math.huge
	for _, light in lights do
		if light.Good or not light.Lit then
			continue
		end
		for _, ahead in { 0, LEAD } do
			const dx = light.X + light.VelX * ahead - x
			const dz = light.Z + light.VelZ * ahead - z
			least = math.min(least, math.sqrt(dx * dx + dz * dz) - light.Radius - OUTSIDE)
		end
	end
	return least
end

--- The middle of the good light, or the part of it that no other light touches. nil when no light is good.
const function PickLight(lights: { AnomalyLight }): AnomalySpot?
	local good: AnomalyLight?
	for _, light in lights do
		if light.Good then
			good = light
		end
	end
	if not good then
		return nil
	end

	const x, z = good.X + good.VelX * LEAD, good.Z + good.VelZ * LEAD
	const inside = math.max(good.Radius - INSIDE, 2)
	const free = clearance(lights, x, z)
	if free >= inside then
		return { X = x, Z = z, Range = inside }
	end

	--somewhere else in the light with more room around it
	local best: AnomalySpot, best_range = { X = x, Z = z, Range = math.max(free, 2) }, free
	for _, part in { 0.4, 0.8 } do
		for i = 1, AROUND do
			const turn = i / AROUND * 2 * math.pi
			const px = x + math.cos(turn) * inside * part
			const pz = z + math.sin(turn) * inside * part
			const range = math.min(clearance(lights, px, pz), inside * (1 - part) + INSIDE)
			if range > best_range then
				best_range = range
				best = { X = px, Z = pz, Range = math.max(range, 2) }
			end
		end
	end
	return best
end

--- When Rune Shards may be used: enough of them, and long enough after the last time
const function MayUseShards(
	amount: number,
	keep: number,
	last: number?,
	every: number,
	now: number,
	running: boolean
): boolean
	return amount > keep and not running and (not last or now - last >= every)
end

return {
	PickGoal = PickGoal,
	PickLight = PickLight,
	MayUseShards = MayUseShards,
}

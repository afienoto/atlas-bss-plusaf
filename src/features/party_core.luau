--!strict
-- Where to fight in a Robo Party, with no Roblox access.

export type PartyMob = { Name: string, Field: string, Distance: number }

const WALK_SPEED = 40
const FIGHT_SECONDS = 6
--- Leaving a field with robots in it only pays when another one has clearly more
const STAY = 1.5

--- The field with the most robots for the time it takes to get there
const function Choose(mobs: { PartyMob }, current: string?): string?
	const count: { [string]: number } = {}
	const near: { [string]: number } = {}
	for _, mob in mobs do
		count[mob.Field] = (count[mob.Field] or 0) + 1
		near[mob.Field] = math.min(near[mob.Field] or math.huge, mob.Distance)
	end

	local best: string?
	local best_rate = 0
	for field, amount in count do
		local rate = amount / (near[field] / WALK_SPEED + FIGHT_SECONDS * amount)
		if field == current then
			rate *= STAY
		end
		if rate > best_rate or rate == best_rate and best and field < best then
			best = field
			best_rate = rate
		end
	end
	return best
end

return { Choose = Choose }

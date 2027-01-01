--!strict
-- Which field badge to work on, with no Roblox access.

export type BadgeState = {
	Name: string,
	Field: string,
	--- Tiers already claimed
	Tier: number,
	Current: number,
	Goal: number,
}

--- `mode` is "Highest Level", "Lowest Level" or "Lowest Pollen Needed"
const function Choose(badges: { BadgeState }, mode: string): BadgeState?
	const function left(badge: BadgeState): number
		return badge.Goal - badge.Current
	end

	local best: BadgeState?
	for _, badge in badges do
		if left(badge) <= 0 then
			continue
		elseif not best then
			best = badge
			continue
		end

		local better: boolean
		if mode ~= "Lowest Pollen Needed" and badge.Tier ~= best.Tier then
			better = if mode == "Highest Level" then badge.Tier > best.Tier else badge.Tier < best.Tier
		elseif left(badge) ~= left(best) then
			better = left(badge) < left(best)
		else
			better = badge.Name < best.Name
		end
		if better then
			best = badge
		end
	end
	return best
end

return { Choose = Choose }

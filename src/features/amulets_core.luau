--!strict
-- Whether a new amulet replaces the old one, with no Roblox access. Works with the text the game shows.

const TIERS: { [string]: number } = { Bronze = 1, Silver = 2, Gold = 3, Diamond = 4, Supreme = 5 }

export type AmuletChoice = "new" | "old" | "ask"

const function tier(name: string): number
	const word = string.match(name, "^%a+")
	return if word then TIERS[word] or 0 else 0
end

--- "+15% Red Pollen" becomes "+% Red Pollen" = 15. Lines without a number, like passives, count as 1.
const function parse(text: string): { [string]: number }
	const stats: { [string]: number } = {}
	for line in string.gmatch(text, "[^\n]+") do
		const number = string.match(line, "%-?[%d%.,]+")
		const label = string.gsub(line, "%-?[%d%.,]+", "")
		const value = if number then tonumber((string.gsub(number, ",", ""))) else nil
		stats[label] = (stats[label] or 0) + (value or 1)
	end
	return stats
end

--- "new" only when it cannot be worse: a higher tier of the same amulet, or every line at least as good.
--- "old" when the same is true the other way round. Everything else is up to the player.
const function Compare(new_name: string, new_text: string, old_name: string?, old_text: string): AmuletChoice
	const old_stats = parse(old_text)
	if not old_name or not next(old_stats) or string.find(old_text, "^%s*None%s*$") then
		return "new"
	end

	const new_stats = parse(new_text)
	local better, worse = false, false
	for label, value in new_stats do
		const other = old_stats[label] or 0
		better = better or value > other
		worse = worse or value < other
	end
	for label, value in old_stats do
		worse = worse or not new_stats[label] and value > 0
	end

	if not worse then
		return if better then "new" else "old"
	elseif not better then
		return "old"
	end

	const new_tier, old_tier = tier(new_name), tier(old_name)
	if new_tier ~= old_tier and new_tier > 0 and old_tier > 0 then
		return if new_tier > old_tier then "new" else "old"
	end
	return "ask"
end

return { Compare = Compare }

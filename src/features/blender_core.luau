--!strict
-- What to craft for a quest and how far the blender is, with no Roblox access.

export type Ingredient = { Category: string, Type: string, Amount: number }
export type Recipe = { Time: number, Ingredients: { Ingredient } }
export type BlenderOrder = { Recipe: string, Count: number, StartTime: number }

--- Cheapest first. Everything that needs wax, dice or Star Jelly is worth too much for a quest.
const RECIPES = { "Gumdrops", "MoonCharm", "RedExtract", "BlueExtract", "Enzymes", "Oil", "Glue" }
--- One order runs 5 minutes per item, so a long one would block the blender for half a day
const MOST = 24

--- How often a recipe can be made while `keep` of every ingredient stays
const function Affordable(recipe: Recipe, eggs: { [string]: number? }, keep: number): number
	local most = math.huge
	for _, part in recipe.Ingredients do
		if part.Category ~= "Eggs" then
			return 0
		end
		most = math.min(most, (math.max((eggs[part.Type] or 0) - keep, 0)) // part.Amount)
	end
	return if most == math.huge then 0 else most
end

--- The recipe and amount to order, nil when nothing can be made
const function Choose(
	get: (name: string) -> Recipe?,
	eggs: { [string]: number? },
	left: number,
	keep: number
): (string?, number)
	local best: string?
	local best_count = 0
	for _, name in RECIPES do
		const recipe = get(name)
		const count = if recipe then math.min(Affordable(recipe, eggs, keep), left, MOST) else 0
		--the first one that is enough, or the one that brings the quest furthest
		if count > best_count then
			best = name
			best_count = count
		end
		if best_count >= math.min(left, MOST) then
			break
		end
	end
	return best, best_count
end

--- Items that are done. The blender runs on playtime, not on the clock.
const function Done(order: BlenderOrder, recipe: Recipe?, playtime: number): number
	if not recipe or recipe.Time <= 0 then
		return 0
	end
	return math.clamp((playtime - order.StartTime) // recipe.Time, 0, order.Count)
end

return {
	Affordable = Affordable,
	Choose = Choose,
	Done = Done,
}

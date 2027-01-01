--!strict
-- When another die is worth it, with no Roblox access.

export type FieldBoost = { Stacks: number, Left: number }
export type DiceOptions = {
	--- Stacks to reach in one of the fields
	Wanted: number,
	--- Below this many seconds left a boost is as good as gone
	Time: number,
	Keep: number,
	--- Only roll on top of a boost that is already there
	Required: boolean,
}

--- Best die first, with the name the player chooses it by
const DICE = {
	{ Item = "LoadedDice", Name = "Loaded Dice" },
	{ Item = "SmoothDice", Name = "Smooth Dice" },
	{ Item = "FieldDice", Name = "Field Dice" },
}

--- The die to roll now, nil when the boost is good enough or no die may be used
const function Choose(
	boosts: { [string]: FieldBoost },
	fields_allowed: (field: string) -> boolean,
	dice_allowed: { [string]: boolean? },
	eggs: { [string]: number? },
	options: DiceOptions
): string?
	local best = 0
	local any = false
	for field, boost in boosts do
		if boost.Left <= options.Time then
			continue
		end
		any = true
		if fields_allowed(field) then
			best = math.max(best, boost.Stacks)
		end
	end
	if best >= options.Wanted or options.Required and not any then
		return nil
	end

	for _, die in DICE do
		if dice_allowed[die.Name] and (eggs[die.Item] or 0) > options.Keep then
			return die.Item
		end
	end
	return nil
end

const GLITTER_COOLDOWN = 905
--- One more stack starts the time of all stacks again, so a boost close to its end is worth a Glitter as well
const ENDING_SECONDS = 30

--- Whether to use Glitter in the field the player stands in. `since` is nil when it was never used.
const function WantsGlitter(boost: FieldBoost?, count: number, since: number?, options: DiceOptions): boolean
	if count <= options.Keep or since and since < GLITTER_COOLDOWN then
		return false
	elseif not boost then
		return not options.Required
	end
	return boost.Stacks < options.Wanted or boost.Left < ENDING_SECONDS
end

const WINDOW = 900

--- Fields are random, so there has to be an end: at most `most` rolls in 15 minutes
const function Limit(most: number)
	const rolls: { number } = {}
	return function(now: number): boolean
		while rolls[1] and now - rolls[1] > WINDOW do
			table.remove(rolls, 1)
		end
		if #rolls >= most then
			return false
		end
		table.insert(rolls, now)
		return true
	end
end

return { Choose = Choose, WantsGlitter = WantsGlitter, Limit = Limit }

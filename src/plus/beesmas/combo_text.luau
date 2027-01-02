--!strict
-- Reads the combo recipes: their bees, and what their words mean for a hive. No Roblox access.

export type RecipeSlot = { read Type: string, read Gifted: boolean, read Column: number, read Height: number }
export type Recipe = {
	read Name: string,
	read Mutation: string?,
	read Slots: { RecipeSlot },
	read Gives: { string },
	read Reward: string,
}
type Bonus = { Type: string?, Stat: string?, Op: string?, Value: number?, Params: { [string]: any }? }

const COLORS = { "Red", "Blue", "White" }

const function split(text: string, by: string): { string }
	const parts = {}
	for _, part in string.split(text, by) do
		table.insert(parts, string.match(part, "^%s*(.-)%s*$") :: string)
	end
	return parts
end

--- One line of the recipe file, nil when it can't be read
const function Read(line: string): Recipe?
	const parts = split(line, "|")
	if #parts ~= 5 then
		return nil
	end
	const slots: { RecipeSlot } = {}
	for _, text in split(parts[3], ",") do
		const bee, star, column, up = string.match(text, "^(%a+)(%*?) (-?%d+) (-?%d+)$")
		if not bee then
			return nil
		end
		table.insert(slots, {
			Type = bee :: string,
			Gifted = star == "*",
			Column = tonumber(column) :: number,
			Height = tonumber(up) :: number,
		})
	end
	return {
		Name = parts[1],
		Mutation = if parts[2] ~= "" then parts[2] else nil,
		Slots = slots,
		Gives = split(parts[4], ";"),
		Reward = parts[5],
	}
end

--- Words of the game for a bonus, and the name the game has for it in its code
const STATS: { { string } } = {
	{ "^Critical Chance$", "CriticalChance" },
	{ "^Critical Power$", "CriticalPower" },
	{ "^Super%-Crit Power$", "SuperCritPower" },
	{ "^Convert Rate [Aa]t Hive$", "ConversionAtHive" },
	{ "^Convert Rate$", "ConversionAtHive" },
	{ "^Honey At Hive$", "HoneyAtHive" },
	{ "^Honey From Tokens$", "HoneyFromTokens" },
	{ "^Honey From Instant Conversion$", "HoneyFromInstantConversion" },
	{ "^Honey Per Goo$", "HoneyPerGoo" },
	{ "^Ability Token Lifespan$", "AbilityTokenLifespan" },
	{ "^Loot Luck$", "Luck" },
	{ "Nectar$", "NectarMultiplier" },
	{ "^Collector Speed$", "CollectorSpeed" },
	{ "^Bee Movespeed$", "BeeMovespeedMultiplier" },
	{ "^Bee Attack$", "BeeAttackMultiplier" },
	{ "Color Boost [Dd]uration$", "ColorBoostDuration" },
	{ " Duration$", "BuffDuration" },
}

const function color_in(text: string): string?
	for _, color in COLORS do
		if string.find(text, color, 1, true) then
			return color
		end
	end
	return nil
end

--- "+15% Red Pollen" the way the game keeps it, nil for a text that is not a number with a stat
const function bonus_of(text: string): Bonus?
	const sign, percent, what = string.match(text, "^([%+%-])(%d+%.?%d*)%% (.+)$")
	const times, multiplied = string.match(text, "^x(%d+%.?%d*) (.+)$")
	const stacks, buff = string.match(text, "^%+(%d+) Max (.+) Stacks$")
	if stacks and buff then
		return { Type = "MaxComboStacks", Op = "Add", Value = tonumber(stacks), Params = { Buff = buff } }
	end

	const stat = (what or multiplied) :: string?
	if not stat or string.find(stat, "chance", 1, true) then
		return nil
	end
	local value, op = 0, "Mul"
	if what then
		value = (tonumber(percent) or 0) / 100 * (if sign == "-" then -1 else 1)
		op = "Add"
	else
		value = tonumber(times) or 1
	end

	const color = color_in(stat)
	if string.find(stat, "Instant.*Conversion$") and stat ~= "Honey From Instant Conversion" then
		const tag = string.match(stat, "Instant (.+) Conversion$")
		const params = if color then { Color = color } elseif tag then { Tag = tag } else nil
		--the game keeps the part that is left
		return { Type = "PollenPreserved", Op = "Mul", Value = 1 - value, Params = params :: any }
	elseif string.find(stat, "Capacity$") then
		const params = if color then { Color = color } else nil
		return { Type = "ContainerSpaceMultiplier", Op = op, Value = value, Params = params :: any }
	elseif string.find(stat, "Field Pollen$") then
		return { Type = "PollenBonus", Op = op, Value = value, Params = { Zone = string.gsub(stat, " Pollen$", "") } }
	elseif string.find(stat, "^%a+ Bee Pollen$") then
		return { Type = "BeePollenBonus", Op = op, Value = value, Params = { Kind = string.match(stat, "^%a+") } }
	elseif string.find(stat, "Pollen$") then
		const tag = string.match(stat, "^(.+) Pollen$")
		const params: { [string]: any }? = if tag and tag == color
			then { Color = color }
			elseif tag then { Tag = tag }
			else nil
		return { Type = "PollenBonus", Op = op, Value = value, Params = params }
	end
	for _, entry in STATS do
		if string.find(stat, entry[1]) then
			return { Type = entry[2], Op = op, Value = value }
		end
	end
	return nil
end

--- The bonuses of a recipe like the game keeps them
const function Bonuses(gives: { string }): { HiveBonus: { Bonus } }
	const list = {}
	for _, text in gives do
		const bonus = bonus_of(text)
		if bonus then
			table.insert(list, bonus)
		end
	end
	return { HiveBonus = list }
end

--- What a bonus without a number is worth to a hive of a color: 0.05 is about a twentieth more honey. It is a guess,
--- in the order in which players rated these combos in December 2026 (bssmeta.org/guides/hive-combos).
const RATED: { [string]: { [string]: number } } = {
	Red = {
		["Flames of Fury"] = 0.06,
		["Cosmic Coconuts"] = 0.045,
		["Fervent Wish"] = 0.045,
		["Rock Star"] = 0.045,
		["Forest Fire"] = 0.035,
		["The Kindlers"] = 0.025,
		["Red Buds"] = 0.025,
		["Candlestack"] = 0.02,
		["My Mixtape"] = 0.02,
		["Anger Unmanagement"] = 0.02,
		["The Furious"] = 0.02,
		["Red Riches"] = 0.02,
		["Rascal Traps"] = 0.01,
		["Pyronado"] = 0.01,
	},
	Blue = {
		["Emboldening Song"] = 0.07,
		["Floating Wish"] = 0.05,
		["Dazzling Drain"] = 0.03,
		["Hot Air Balloon"] = 0.03,
		["Fleeting Marks"] = 0.03,
		["Blue Barrage"] = 0.02,
		["Hyper Pop"] = 0.02,
		["Blue Buds"] = 0.015,
	},
	White = {
		["Gummy Force"] = 0.05,
		["Wish Upon a Mark"] = 0.04,
		["Wishful Wealth"] = 0.03,
		["Winds Of Wealth"] = 0.03,
		["Honey Fountain"] = 0.02,
		["Teddy Toss"] = 0.02,
	},
	Any = {
		["Wish Upon A Star"] = 0.035,
		["Leader's Wish"] = 0.01,
		["Chain Of Stars"] = 0.03,
		["Fertile Fields"] = 0.05,
		["The Accelerators"] = 0.14,
		["Tenuous Collaboration"] = 0.08,
		["Walk On The Wild Side"] = 0.03,
		["Double Time"] = 0.02,
	},
}
--- The others, by a word in what they give
const WORDS: { { any } } = {
	{ "Shooting Star", 0.02 },
	{ "Inspire", 0.015 },
	{ "Crit", 0.015 },
	{ "Mark Stacks", 0.015 },
	{ "Color Boost", 0.01 },
	{ "Focus", 0.008 },
	{ "Red Boost", 0.01, "Red" },
	{ "Blue Boost", 0.01, "Blue" },
	{ "White Boost", 0.01, "White" },
	{ "Buzz Bomb", 0.004 },
	{ "Bomb", 0.004 },
}
--- Things only a hive of one color has, or has enough of
const ONLY: { [string]: { string } } = {
	Red = { "Flame", "Inferno", "Red Bomb", "Rage" },
	Blue = { "Bubble", "Tidal Wave", "Balloon", "Frog", "Diamond Drain", "Blue Bomb", "Blue Boost" },
	White = { "Goo", "Glob", "Gummyball", "White Boost" },
}

const function fits_color(text: string, color: string): boolean
	local other = false
	for owner, words in ONLY do
		for _, word in words do
			if string.find(text, word, 1, true) then
				if owner == color then
					return true
				end
				other = true
			end
		end
	end
	return not other
end

--- The part of a combo that is not a number
const function Extra(name: string, gives: { string }, color: string): number
	const rated = RATED[color]
	const known = rated and rated[name] or RATED.Any[name]
	if known then
		return known
	end
	local best = 0
	for _, text in gives do
		if bonus_of(text) or not fits_color(text, color) then
			continue
		end
		for _, entry in WORDS do
			if string.find(text, entry[1], 1, true) and (not entry[3] or entry[3] == color) then
				best = math.max(best, entry[2])
			end
		end
	end
	return best
end

return {
	Read = Read,
	Bonuses = Bonuses,
	Extra = Extra,
}

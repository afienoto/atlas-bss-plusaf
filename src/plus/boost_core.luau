--!strict
-- What Boost Mode does and in which order, with no Roblox access.

--- "Watch" is a boost the player made, with dice or Glitter: only what runs all the time is used in it. "Ready" gets
--- everything free ready before one, and ends then.
export type BoostLevel = "Easy" | "Medium" | "Max" | "Watch" | "Ready"
export type BoostPhase = "Fetch" | "Convert" | "Booster" | "Prepare" | "Dice" | "Boost" | "Finish"

type Rule = {
	read Drink: string,
	--- Used all the time as well, as far as the drink does not already have their effect
	read Extras: { string },
	--- Dice this level may roll, best first
	read Dice: { string },
	read Glitter: boolean,
	--- Stacks of the field boost to reach
	read Stacks: number,
	read Saw: boolean,
	--- Snowflakes, while there are any
	read Breeze: boolean?,
	read Lower: BoostLevel?,
}

const LEVELS: { read [string]: Rule } = {
	Easy = {
		Drink = "Red Extract",
		Extras = { "Glue", "Enzymes", "Oil" },
		Dice = {},
		Glitter = false,
		Stacks = 1,
		Saw = false,
	},
	Medium = {
		Drink = "Purple Potion",
		Extras = { "Enzymes", "Oil", "Tropical Drink" },
		Dice = { "Smooth Dice", "Field Dice" },
		Glitter = true,
		Stacks = 2,
		Saw = true,
		Breeze = true,
		Lower = "Easy",
	},
	Max = {
		Drink = "Super Smoothie",
		Extras = {},
		Dice = { "Loaded Dice", "Smooth Dice" },
		Glitter = true,
		Stacks = 4,
		Saw = true,
		Breeze = true,
		Lower = "Medium",
	},
	Watch = {
		Drink = "",
		Extras = {},
		Dice = {},
		Glitter = false,
		Stacks = 1,
		Saw = true,
		Breeze = true,
	},
	Ready = {
		Drink = "",
		Extras = {},
		Dice = {},
		Glitter = false,
		Stacks = 0,
		Saw = false,
	},
}
const NAMES: { BoostLevel } = { "Easy", "Medium", "Max" }

--- Seconds, from the buffs of the game
const SECONDS: { read [string]: number } = {
	["Red Extract"] = 600,
	["Blue Extract"] = 600,
	Glue = 600,
	Enzymes = 600,
	Oil = 600,
	["Tropical Drink"] = 600,
	["Purple Potion"] = 900,
	["Super Smoothie"] = 1200,
	["Marshmallow Bee"] = 1800,
}
--- The game refuses these while the other one is active, and a stronger drink ends them
const COVERED: { read [string]: { string } } = {
	["Red Extract"] = { "Purple Potion", "Super Smoothie" },
	["Blue Extract"] = { "Purple Potion", "Super Smoothie" },
	Glue = { "Purple Potion", "Super Smoothie" },
	Enzymes = { "Super Smoothie" },
	Oil = { "Super Smoothie" },
	["Tropical Drink"] = { "Super Smoothie" },
	["Purple Potion"] = { "Super Smoothie" },
}

--- Fields a die picks and the stacks each of them gets
const DICE: { read [string]: { read Fields: number, read Stacks: number } } = {
	["Field Dice"] = { Fields = 1, Stacks = 1 },
	["Smooth Dice"] = { Fields = 2, Stacks = 2 },
	["Loaded Dice"] = { Fields = 3, Stacks = 3 },
}
const ALL_FIELDS = 17

--- The booster of a field and its chance to pick that field, from the game
const BOOSTERS: { read [string]: { read Toy: string, read Fields: { read [string]: number } } } = {
	Red = {
		Toy = "Red Field Booster",
		Fields = { ["Mushroom Field"] = 3, ["Strawberry Field"] = 1, ["Rose Field"] = 1, ["Pepper Patch"] = 1 },
	},
	Blue = {
		Toy = "Blue Field Booster",
		Fields = { ["Blue Flower Field"] = 3, ["Bamboo Field"] = 1, ["Pine Tree Forest"] = 1, ["Stump Field"] = 1 },
	},
	White = {
		Toy = "Field Booster",
		Fields = {
			["Sunflower Field"] = 3,
			["Dandelion Field"] = 3,
			["Clover Field"] = 2,
			["Spider Field"] = 2,
			["Pineapple Patch"] = 2,
			["Pumpkin Patch"] = 2,
			["Cactus Field"] = 1,
		},
	},
}

const GLITTER_COOLDOWN = 905
--- A field boost this close to its end is saved by one more stack
const ENDING_SECONDS = 30
--- No Glitter and no dice for less than this
const LEAST_SECONDS = 90
--- The result of a die needs a moment to show up
const DIE_SECONDS = 3.5
--- A buff that did not show up is tried again after this, but not forever
const RETRY_SECONDS = 8
const TRIES = 3
--- A new one is not opened for less than this part of its time
const WORTH = 0.4
--- Every third Stinger comes back and brings a Star Saw for 30 seconds: it collects tokens, and converts as much from
--- the bag as it gathers. So one every 10 seconds keeps it there, and two of three are gone
const SAW_SECONDS, SAW_TRIPLE = 10, 3
--- Jelly Beans can be used every 30 seconds. With fewer than that takes, one right before or in every star
const BEANS_EVERY, BEANS_SECONDS = 30.5, 60
--- Every Snowflake makes the Cool Breeze 10 seconds longer, up to 15 minutes, and the longer it is the more it gives:
--- up to 25% more from bees and tools, 5% more honey from pollen and a bag that is a quarter bigger. One every 3
--- seconds is the most the game takes
const BREEZE, BREEZE_MOST, FLAKE_SECONDS, FLAKE_EVERY = "Cool Breeze", 900, 10, 3.3
--- So many without any breeze, and they do nothing: after Beesmas they melt at once
const FLAKES_TRIED = 4
--- Later than this in a boost it is not worth another one
const FLAKES_END = 60

export type BoostOptions = {
	--- Seconds of the boost itself
	Length: number,
	DiceAllowed: { [string]: boolean? },
	MostDice: number,
	--- The drink waits for this many stacks on the field. 0 never waits.
	DrinkFrom: number,
	--- Stingers that are gone afterwards, without the ones that come back
	MostStingers: number,
	MostBeans: number?,
	--- Keeps a boost of the player alive with Glitter
	Glitter: boolean?,
	MostSnowflakes: number?,
	--- How many of these may be used, 0 for none
	MostGumdrops: number?,
	MostCoconuts: number?,
	MostClouds: number?,
	--- How full the bag is before a Coconut is worth it, 1 is full
	CoconutFrom: number?,
	Beans: boolean,
	Marshmallow: boolean,
	Blue: boolean?,
}

export type BoostLook = {
	--- Seconds of the boost that are left
	Left: number,
	--- Seconds left of every buff that is active
	Buffs: { [string]: number? },
	--- How many may be used, without the ones to keep
	Have: { [string]: number },
	Stacks: number,
	--- Seconds left of the field boost
	StacksLeft: number,
	InField: boolean,
	--- Seconds since an item was last used, nil for never
	Since: { [string]: number? },
	--- Times an item was used in this boost
	Used: { [string]: number },
	--- Times in a row an item was used and nothing happened
	Failed: { [string]: number },
	Star: boolean,
	--- A star is about to start
	Nearly: boolean?,
	--- The player has the Star Saw
	Saw: boolean,
	--- How full the bag is, and the clouds over the field
	Bag: number?,
	Clouds: number?,
	--- The player lets Glitter keep a boost of their own going
	KeepAlive: boolean?,
}

const function DrinkOf(level: string, blue: boolean?): string
	const drink = LEVELS[level].Drink
	return if drink == "Red Extract" and blue then "Blue Extract" else drink
end

--- How many of an item are gone after it was used `times` times
const function Spent(item: string, times: number, saw: boolean): number
	return if item == "Stinger" and saw then times - times // SAW_TRIPLE else times
end

const function covered(item: string, active: (name: string) -> boolean): boolean
	const by = COVERED[item]
	if by then
		for _, name in by do
			if active(name) then
				return true
			end
		end
	end
	return false
end

const function dice_used(used: { [string]: number }): number
	local rolls = 0
	for die in DICE do
		rolls += used[die] or 0
	end
	return rolls
end

--- A new stack starts the 15 minutes of all stacks again. Glitter can be used every 905 seconds and a boost lasts
--- 900, so when a die hits after it, the next Glitter still finds the stacks and keeps them for another 15 minutes.
const function wants_glitter(rule: Rule, look: BoostLook): boolean
	return (rule.Glitter or look.KeepAlive == true and look.Stacks > 0)
		and (look.Have.Glitter or 0) > 0
		and (look.Since.Glitter or math.huge) >= GLITTER_COOLDOWN
		and (look.Failed.Glitter or 0) < TRIES
		and (look.Stacks < rule.Stacks or look.StacksLeft < ENDING_SECONDS)
		and (look.KeepAlive or look.Left >= LEAST_SECONDS)
end

--- The next die, or nil when the field has enough stacks or no more may be rolled
const function next_die(rule: Rule, look: BoostLook, options: BoostOptions): string?
	if look.Stacks >= rule.Stacks or look.Left < LEAST_SECONDS or dice_used(look.Used) >= options.MostDice then
		return nil
	end
	for _, die in rule.Dice do
		if options.DiceAllowed[die] and (look.Have[die] or 0) > 0 then
			return die
		end
	end
	return nil
end

const function die_rolling(look: BoostLook): boolean
	for name in DICE do
		if (look.Since[name] or math.huge) < DIE_SECONDS then
			return true
		end
	end
	return false
end

--- Whether the field still gets stacks. The time of the boost starts after that, so luck does not cost any of it.
const function Rolling(level: string, look: BoostLook, options: BoostOptions): boolean
	const rule = LEVELS[level]
	return wants_glitter(rule, look) or next_die(rule, look, options) ~= nil or die_rolling(look)
end

--- The item to use now, or nil. First Glitter, then dice until the field has enough stacks, and only then the drink:
--- its time starts on a field that is ready.
const function Next(level: string, look: BoostLook, options: BoostOptions): string?
	const rule = LEVELS[level]
	const function usable(item: string): boolean
		const since = look.Since[item] or math.huge
		return (look.Have[item] or 0) > 0 and since >= RETRY_SECONDS and (look.Failed[item] or 0) < TRIES
	end
	const function active(item: string): boolean
		return (look.Buffs[item] or 0) > 2
	end
	const function wanted(item: string): boolean
		return not active(item)
			and not covered(item, active)
			and usable(item)
			and ((look.Used[item] or 0) == 0 or look.Left >= SECONDS[item] * WORTH)
	end

	if look.Left <= 0 then
		return nil
	end

	if wants_glitter(rule, look) then
		--it boosts the field the player stands in, so wait for that
		return if look.InField and usable("Glitter") then "Glitter" else nil
	elseif die_rolling(look) then
		return nil
	end
	const die = next_die(rule, look, options)
	if die then
		return die
	end

	const drink = DrinkOf(level, options.Blue)
	if look.Stacks >= options.DrinkFrom then
		if wanted(drink) then
			return drink
		end
	end
	for _, item in rule.Extras do
		--the drink would end it again at once
		if wanted(item) and not covered(item, function(name)
			return name == drink and usable(drink)
		end) then
			return item
		end
	end
	if options.Marshmallow and wanted("Marshmallow Bee") then
		return "Marshmallow Bee"
	end
	return nil
end

--- Whether to use a Snowflake now. That works from anywhere, so it starts before the field is ready: the breeze needs
--- minutes to grow.
const function WantsSnowflake(level: string, look: BoostLook, options: BoostOptions): boolean
	const used = look.Used.Snowflake or 0
	const breeze = look.Buffs[BREEZE] or 0
	return LEVELS[level].Breeze == true
		and (look.Have.Snowflake or 0) > 0
		and used < (options.MostSnowflakes or 0)
		and (look.Since.Snowflake or math.huge) >= FLAKE_EVERY
		and breeze <= BREEZE_MOST - FLAKE_SECONDS
		and look.Left >= FLAKES_END
		and not (used >= FLAKES_TRIED and breeze <= 0)
end

--- The game takes one Gumdrop every 2 seconds and one Coconut every 10. A cloud of a vial stays for 3 minutes, and a
--- field holds 6 of them
const DROP_EVERY, NUT_EVERY, CLOUD_EVERY = 2.2, 10.3, 1.5
const CLOUD_SECONDS, MOST_CLOUDS = 180, 6
--- The part of a boost that is in a star
const STAR_PART = 0.45

--- What is used again and again, only in the boost itself. They do not wait for each other: the game has a time for
--- each. Stingers keep the Star Saw there all the time, or only in stars when there are not enough for that.
--- Gumdrops, Coconuts and Cloud Vials only when the player turned them on.
---
--- Goo adds to the honey of what is collected from it, and that is several times more in a star. So with fewer
--- Gumdrops than the boost has room for they are kept for stars. A Coconut empties the bag, which only helps when it is
--- nearly full. Vials are spread, so that there are as many clouds as possible all the time.
const function Streams(level: string, look: BoostLook, options: BoostOptions): { string }
	const list: { string } = {}
	if not look.InField or look.Left <= 0 then
		return list
	end
	const function left_of(item: string, most: number?): number
		return math.min((most or 0) - Spent(item, look.Used[item] or 0, look.Saw), look.Have[item] or 0)
	end
	const star = look.Star or look.Nearly == true

	if LEVELS[level].Saw and look.Saw and (look.Since.Stinger or math.huge) >= SAW_SECONDS then
		const stings = left_of("Stinger", options.MostStingers)
		if stings > 0 and (star or stings >= look.Left / SAW_SECONDS * (1 - 1 / SAW_TRIPLE) - 1) then
			table.insert(list, "Stinger")
		end
	end
	if options.Beans then
		const beans = left_of("Jelly Beans", options.MostBeans or math.huge)
		const since = look.Since["Jelly Beans"] or math.huge
		const enough = beans >= look.Left / BEANS_EVERY - 1
		if beans > 0 and since >= (if enough then BEANS_EVERY else BEANS_SECONDS) and (enough or star) then
			table.insert(list, "Jelly Beans")
		end
	end

	const drops = left_of("Gumdrops", options.MostGumdrops)
	if drops > 0 then
		--what the stars do not need is spread over the time between them
		const in_stars = look.Left * STAR_PART
		const spare = drops - in_stars / DROP_EVERY
		const every = if look.Star then DROP_EVERY else math.max((look.Left - in_stars) / spare, DROP_EVERY)
		if (look.Star or spare > 0) and (look.Since.Gumdrops or math.huge) >= every then
			table.insert(list, "Gumdrops")
		end
	end
	if
		left_of("Coconut", options.MostCoconuts) > 0
		and (look.Bag or 0) >= (options.CoconutFrom or 1)
		and (look.Since.Coconut or math.huge) >= NUT_EVERY
	then
		table.insert(list, "Coconut")
	end
	const vials = left_of("Cloud Vial", options.MostClouds)
	if vials > 0 and (look.Since["Cloud Vial"] or math.huge) >= CLOUD_EVERY then
		--how many times the clouds still have to be made new, this time included
		const times = math.max(math.ceil(look.Left / CLOUD_SECONDS - 0.2), 1)
		if (look.Clouds or 0) < math.clamp(math.ceil(vials / times), 1, MOST_CLOUDS) then
			table.insert(list, "Cloud Vial")
		end
	end
	return list
end

--- How often something that lasts `seconds` is used in a boost
const function uses(seconds: number, length: number): number
	local times, left = 1, length - seconds
	while left >= seconds * WORTH do
		times += 1
		left -= seconds
	end
	return times
end

export type BoostLine = { Item: string, Most: number, Have: number }

--- The most a boost can use of every item, before it starts. `have` is without the ones to keep.
const function Preview(level: string, have: { [string]: number }, options: BoostOptions, saw: boolean): { BoostLine }
	const rule = LEVELS[level]
	const lines: { BoostLine } = {}
	const function add(item: string, most: number)
		const there = have[item] or 0
		if there > 0 and most > 0 then
			table.insert(lines, { Item = item, Most = math.min(most, there), Have = there })
		end
	end

	const drink = DrinkOf(level, options.Blue)
	if SECONDS[drink] then
		add(drink, uses(SECONDS[drink], options.Length))
	end
	for _, item in rule.Extras do
		add(item, uses(SECONDS[item], options.Length))
	end
	if rule.Glitter then
		add("Glitter", 1 + math.max(options.Length - 1, 0) // GLITTER_COOLDOWN)
	end
	local dice = options.MostDice
	for _, die in rule.Dice do
		if options.DiceAllowed[die] then
			const most = math.min(dice, have[die] or 0)
			add(die, most)
			dice -= most
		end
	end
	if rule.Breeze then
		add("Snowflake", options.MostSnowflakes or 0)
	end
	add("Gumdrops", math.min(options.MostGumdrops or 0, math.ceil(options.Length / DROP_EVERY)))
	add("Coconut", math.min(options.MostCoconuts or 0, math.ceil(options.Length / NUT_EVERY)))
	add("Cloud Vial", options.MostClouds or 0)
	if options.Marshmallow then
		add("Marshmallow Bee", uses(SECONDS["Marshmallow Bee"], options.Length))
	end
	if rule.Saw and saw then
		add("Stinger", math.min(options.MostStingers, math.ceil(options.Length / SAW_SECONDS * (1 - 1 / SAW_TRIPLE))))
	end
	if options.Beans then
		add("Jelly Beans", math.min(options.MostBeans or math.huge, math.ceil(options.Length / BEANS_EVERY)))
	end
	return lines
end

--- Why a level can't start, and the best lower one that can. Nil when it can.
const function Missing(level: string, have: { [string]: number }, blue: boolean?): (string?, BoostLevel?)
	const drink = DrinkOf(level, blue)
	if (have[drink] or 0) > 0 then
		return nil, nil
	end
	local lower = LEVELS[level].Lower
	while lower and (have[DrinkOf(lower, blue)] or 0) <= 0 do
		lower = LEVELS[lower].Lower
	end
	return drink, lower
end

--- Chance that at least one of the dice picks the field, if every field is as likely as the others
const function DiceChance(dice: { [string]: number }): number
	local miss = 1
	for die, count in dice do
		const data = DICE[die]
		if data then
			miss *= (1 - data.Fields / ALL_FIELDS) ^ count
		end
	end
	return 1 - miss
end

--- The booster that can pick a field, its chance for it and the fields it can pick
const function BoosterOf(field: string): (string?, number, { string })
	for _, booster in BOOSTERS do
		const weight = booster.Fields[field]
		if weight then
			local sum = 0
			const fields = {}
			for name, amount in booster.Fields do
				sum += amount
				table.insert(fields, name)
			end
			return booster.Toy, weight / sum, fields
		end
	end
	return nil, 0, {}
end

export type BoostPhaseLook = {
	--- Seconds in this phase
	Since: number,
	--- How full the bag is, 1 is full
	Bag: number,
	--- Mondo Chick and the toys that help a boost were there, or can't be used now
	Fetched: boolean,
	BoosterDone: boolean,
	InField: boolean,
	--- Seconds since it came to the field in this phase
	Here: number,
	Sprinklers: boolean,
	--- Precision has all its stacks, or is not wanted
	Ready: boolean,
	Rolling: boolean,
	Star: boolean,
}

--- With less in the bag the way to the hive and back costs more than it brings
const EMPTY = 0.2
const CONVERT_SECONDS, BOOSTER_SECONDS, DICE_SECONDS, FINISH_SECONDS = 240, 150, 240, 300
--- Mondo Chick may have to be waited for, and has a lot of health
const FETCH_SECONDS = 1500

--- The phase that follows now, or the same one. Every phase ends by itself. "Finish" to nil is the end.
const function NextPhase(phase: BoostPhase, look: BoostPhaseLook, length: number, prepare: number): BoostPhase?
	if phase == "Fetch" then
		return if look.Fetched or look.Since >= FETCH_SECONDS then "Convert" else phase
	elseif phase == "Convert" then
		return if look.Bag <= EMPTY or look.Since >= CONVERT_SECONDS then "Booster" else phase
	elseif phase == "Booster" then
		return if look.BoosterDone or look.Since >= BOOSTER_SECONDS then "Prepare" else phase
	elseif phase == "Prepare" then
		if look.InField and look.Sprinklers and look.Ready then
			return "Dice"
		end
		--without a way to the field everything would be wasted, and the way there is not part of the waiting
		return if look.InField and look.Here >= prepare then "Dice" else phase
	elseif phase == "Dice" then
		return if not look.Rolling or look.Since >= DICE_SECONDS then "Boost" else phase
	elseif phase == "Boost" then
		return if look.Since >= length then "Finish" else phase
	end
	return if not look.Star and look.Bag <= EMPTY or look.Since >= FINISH_SECONDS then nil else phase
end

return {
	EMPTY = EMPTY,
	Levels = LEVELS,
	Names = NAMES,
	Dice = DICE,
	Seconds = SECONDS,
	DrinkOf = DrinkOf,
	Next = Next,
	Breeze = BREEZE,
	WantsSnowflake = WantsSnowflake,
	Streams = Streams,
	Spent = Spent,
	Rolling = Rolling,
	Preview = Preview,
	Missing = Missing,
	DiceChance = DiceChance,
	BoosterOf = BoosterOf,
	NextPhase = NextPhase,
}

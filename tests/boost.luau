-- Run from the repo root with lune run tests/boost.luau
-- Boost Mode: what it uses, what it never uses, and whether its order is better than others.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local Core = luau.load(fs.readFile("src/plus/boost_core.luau"))()

local ALL_DICE = { ["Field Dice"] = true, ["Smooth Dice"] = true, ["Loaded Dice"] = true }
local function options(changes)
	local result = {
		Length = 900,
		DiceAllowed = ALL_DICE,
		MostDice = 10,
		DrinkFrom = 0,
		MostStingers = 60,
		MostSnowflakes = 130,
		Beans = false,
		Marshmallow = false,
	}
	for key, value in changes or {} do
		result[key] = value
	end
	return result
end
local PLENTY = {}
for _, item in
	{
		"Red Extract",
		"Blue Extract",
		"Purple Potion",
		"Super Smoothie",
		"Glue",
		"Enzymes",
		"Oil",
		"Tropical Drink",
		"Glitter",
		"Field Dice",
		"Smooth Dice",
		"Loaded Dice",
		"Stinger",
		"Jelly Beans",
		"Marshmallow Bee",
		"Snowflake",
	}
do
	PLENTY[item] = 500
end

-- The rules of the server: what is refused, what a stronger drink ends, how stacks run
local ENDS = {
	["Purple Potion"] = { "Red Extract", "Blue Extract", "Glue" },
	["Super Smoothie"] = { "Red Extract", "Blue Extract", "Glue", "Enzymes", "Oil", "Purple Potion", "Tropical Drink" },
}
local function play(level, settings, have, seed, choose)
	have = table.clone(have)
	local start = table.clone(have)
	local buffs, last, used, refused = {}, {}, {}, {}
	local stacks, stacks_end = 0, 0
	local total, field_sum = 0, 0
	local function roll()
		seed = (seed * 1103515245 + 12345) % 2147483648
		return (seed // 65536 % 10000) / 10000
	end
	local STEP = 1
	-- everybody gets the same minutes, so time that is lost before the boost counts too
	local window = settings.Length + 60
	local boost_from
	for step = 0, window / STEP - 1 do
		local now = step * STEP
		local star = now % 110 >= 65
		local look = {
			Left = settings.Length - (if boost_from then now - boost_from else 0),
			Buffs = {},
			Have = have,
			Stacks = if stacks_end > now then stacks else 0,
			StacksLeft = math.max(stacks_end - now, 0),
			InField = true,
			Since = {},
			Used = used,
			Failed = {},
			Star = star,
			Saw = true,
		}
		for name, ends in buffs do
			look.Buffs[name] = if ends > now then ends - now else nil
		end
		for name, at in last do
			look.Since[name] = now - at
		end
		if not boost_from and (choose or not Core.Rolling(level, look, settings)) then
			boost_from = now
		end
		local item = if look.Left > 0 then (choose or Core.Next)(level, look, settings) else nil
		if item then
			assert((have[item] or 0) > 0, `{item} is used up`)
			last[item] = now
			used[item] = (used[item] or 0) + 1
			have[item] -= 1
			local die = Core.Dice[item]
			if die then
				local fields = 17
				for _ = 1, die.Fields do
					if roll() < 1 / fields then
						stacks = math.min((if stacks_end > now then stacks else 0) + die.Stacks, 4)
						stacks_end = now + 900
						break
					end
					fields -= 1
				end
			elseif item == "Glitter" then
				stacks = math.min((if stacks_end > now then stacks else 0) + 1, 4)
				stacks_end = now + 900
			elseif Core.Seconds[item] then
				for strong, weak in ENDS do
					if table.find(weak, item) and (buffs[strong] or 0) > now then
						table.insert(refused, item)
					end
				end
				for _, weak in ENDS[item] or {} do
					if (buffs[weak] or 0) > now + 1 then
						table.insert(refused, `{weak} ended by {item}`)
					end
					buffs[weak] = nil
				end
				buffs[item] = now + Core.Seconds[item]
			end
		end
		--Snowflakes do not wait for the other items
		if Core.WantsSnowflake(level, look, settings) then
			last.Snowflake = now
			used.Snowflake = (used.Snowflake or 0) + 1
			have.Snowflake -= 1
			buffs[Core.Breeze] = math.min(math.max(buffs[Core.Breeze] or 0, now) + 10, now + 900)
		end
		local function on(name)
			return (buffs[name] or 0) > now
		end
		local drink = if on("Super Smoothie")
			then 1.6
			elseif on("Purple Potion") then 1.5
			elseif on("Red Extract") then 1.25
			else 1
		local field = 1 + (if stacks_end > now then stacks else 0)
		local breeze = math.max((buffs[Core.Breeze] or 0) - now, 0)
		local wind = if breeze > 0 then (1.05 + 0.2 * breeze / 900) * (1.01 + 0.04 * breeze / 900) else 1
		total += field * drink * wind * STEP / window
		field_sum += (field - 1) * STEP / window
	end
	for item, count in used do
		assert(start[item] - count == have[item])
	end
	return total, field_sum, used, refused
end

for _, level in Core.Names do
	local total, field, sums = 0, 0, {}
	for seed = 1, 60 do
		local gain, stacks, used, refused = play(level, options(), PLENTY, seed * 7919)
		assert(#refused == 0, `{level} wastes {refused[1]}`)
		total += gain / 60
		field += stacks / 60
		for item, count in used do
			sums[item] = (sums[item] or 0) + count / 60
		end
		local rolls = 0
		for die in Core.Dice do
			rolls += used[die] or 0
		end
		assert(rolls <= 10 and (used.Glitter or 0) <= 1 and not used.Stinger)
		assert((used[Core.DrinkOf(level)] or 0) >= 1, `{level} without its drink`)
		-- the preview is the most that can be used
		local most = {}
		for _, line in Core.Preview(level, PLENTY, options(), true) do
			most[line.Item] = line.Most
		end
		for item, count in used do
			assert(
				rolls <= 10 and count <= (most[item] or 0) or Core.Dice[item],
				`{level} uses more {item} than it says`
			)
		end
	end
	local list = {}
	for item, count in sums do
		table.insert(list, string.format("%.1f %s", count, item))
	end
	table.sort(list)
	print(
		string.format("%-7s x%.2f red pollen, field boost %.1f, uses %s", level, total, field, table.concat(list, ", "))
	)
end

-- the order: Glitter, dice, drink. Against the drink first, and Glitter last.
local function order(first)
	return function(level, look, settings)
		local rule = Core.Levels[level]
		if first == "Drink" and not look.Used[rule.Drink] then
			return rule.Drink
		elseif first == "Dice" and not look.Used.Glitter then
			local have = table.clone(look.Have)
			have.Glitter = 0
			local without = setmetatable({ Have = have, Stacks = look.Stacks + 1 }, { __index = look })
			if Core.Rolling(level, without, settings) then
				return Core.Next(level, without, settings)
			end
			return "Glitter"
		end
		return Core.Next(level, look, settings)
	end
end
local GAMES = 150
for _, level in { "Medium", "Max" } do
	for _, length in { 900, 1200, 1800 } do
		local ours, drink, last = 0, 0, 0
		for seed = 1, GAMES do
			local settings = options({ Length = length })
			ours += play(level, settings, PLENTY, seed * 7919) / GAMES
			drink += play(level, settings, PLENTY, seed * 7919, order("Drink")) / GAMES
			last += play(level, settings, PLENTY, seed * 7919, order("Dice")) / GAMES
		end
		print(
			string.format(
				"%s for %d min: ours x%.3f, drink first x%.3f, Glitter last x%.3f",
				level,
				length / 60,
				ours,
				drink,
				last
			)
		)
		assert(ours >= drink * 0.99 and ours >= last * 0.99, "another order earns more")
	end
end

-- limits
local few = table.clone(PLENTY)
few["Smooth Dice"], few["Field Dice"], few["Purple Potion"] = 2, 0, 1
local _, _, used = play("Medium", options({ Length = 3600 }), few, 5)
assert(used["Purple Potion"] == 1 and (used["Smooth Dice"] or 0) <= 2 and not used["Field Dice"])
_, _, used = play("Max", options({ DiceAllowed = {}, MostStingers = 0 }), PLENTY, 5)
assert(not used["Loaded Dice"] and not used.Stinger and used.Glitter == 1)
_, _, used = play("Max", options({ DrinkFrom = 4, DiceAllowed = {} }), PLENTY, 5)
assert(not used["Super Smoothie"], "the drink did not wait for the field")
_, _, used = play("Easy", options({ Blue = true }), PLENTY, 5)
assert(used["Blue Extract"] == 2 and not used["Red Extract"] and not used.Glitter)
_, _, used = play("Max", options({ Marshmallow = true }), PLENTY, 5)
assert(used["Marshmallow Bee"] == 1)
assert(not play("Medium", options(), few, 5, function(level, look, settings)
	look.Failed["Purple Potion"] = 3
	assert(Core.Next(level, look, settings) ~= "Purple Potion", "a drink that does not work is tried forever")
	return nil
end) == false)

-- Snowflakes: as many as allowed, only in the strong levels, and not when they melt
local without = play("Max", options({ MostSnowflakes = 0 }), PLENTY, 5)
local with, _, flakes = play("Max", options(), PLENTY, 5)
print(string.format("%d Snowflakes: x%.2f more", flakes.Snowflake, with / without))
assert(flakes.Snowflake == 130 and with > without * 1.15, "Snowflakes are worth it")
_, _, used = play("Easy", options(), PLENTY, 5)
assert(not used.Snowflake, "not on Easy")
local melts = { Left = 900, Buffs = {}, Have = PLENTY, Since = {}, Used = { Snowflake = 4 } }
assert(not Core.WantsSnowflake("Max", melts, options()), "they melt")
melts.Buffs[Core.Breeze] = 40
assert(Core.WantsSnowflake("Max", melts, options()), "they do not melt")
melts.Buffs[Core.Breeze] = 895
assert(not Core.WantsSnowflake("Max", melts, options()), "the breeze is full")

-- Gumdrops, Coconuts and Cloud Vials: a boost of 15 minutes with a star of 45 seconds in every 110. Goo stays for a
-- while where it fell. What it is worth is from players: about 40% more honey from the flowers that have it
local GOO_STAYS = 15
local function stream(settings, have, spread)
	local used, last, clouds = {}, {}, {}
	local plain, sweet, goo, under = 0, 0, {}, 0
	local bag, wasted = 0, 0
	local STEP = 0.5
	for step = 0, settings.Length / STEP - 1 do
		local now = step * STEP
		local star = now % 110 >= 65
		for i = #clouds, 1, -1 do
			if clouds[i] <= now then
				table.remove(clouds, i)
			end
		end
		local since = {}
		for item, at in last do
			since[item] = now - at
		end
		local look = {
			Left = settings.Length - now,
			Buffs = {},
			Have = {},
			InField = now % 60 > 1,
			Since = since,
			Used = used,
			Failed = {},
			Star = star,
			Bag = bag,
			Clouds = #clouds,
		}
		for item, count in have do
			look.Have[item] = count - (used[item] or 0)
		end
		local items = Core.Streams("Easy", look, settings)
		if spread then
			items = if look.InField and (last.Gumdrops or -99) + math.max(settings.Length / have.Gumdrops, 2.2) <= now then { "Gumdrops" } else {}
		end
		for _, item in items do
			assert(look.InField and look.Have[item] > 0, `{item} outside of the field or without one`)
			assert(not last[item] or now - last[item] >= ({ Gumdrops = 2, Coconut = 10, ["Cloud Vial"] = 1 })[item], item)
			used[item] = (used[item] or 0) + 1
			last[item] = now
			if item == "Gumdrops" then
				table.insert(goo, now + GOO_STAYS)
			elseif item == "Cloud Vial" then
				table.insert(clouds, now + 180)
			elseif item == "Coconut" then
				bag = math.max(bag - 0.3, 0)
			end
		end
		local rate = if star then 3.5 else 1
		wasted += if bag >= 1 then STEP else 0
		bag = math.min(bag + rate * STEP / 60, 1)
		bag = if now % 110 == 0 then 0 else bag
		plain += rate
		while goo[1] and goo[1] <= now do
			table.remove(goo, 1)
		end
		--a Gumdrop is five spots, a small part of what the bees reach
		sweet += rate * (1 + 0.4 * math.min(#goo * 0.06, 1))
		under += if #clouds > 0 then STEP else 0
	end
	return used, sweet / plain, under / settings.Length, wasted
end
for _, drops in { 60, 150, 300, 500 } do
	local settings = options({ MostGumdrops = drops })
	local taken, gain = stream(settings, { Gumdrops = drops })
	local _, even = stream(settings, { Gumdrops = drops }, true)
	print(string.format("%d Gumdrops: x%.3f honey, spread evenly x%.3f", taken.Gumdrops, gain, even))
	assert(taken.Gumdrops <= drops and gain >= even * 0.998, "Gumdrops")
end
do
	local taken, _, under = stream(options({ MostClouds = 5 }), { ["Cloud Vial"] = 9 })
	assert(taken["Cloud Vial"] == 5 and under > 0.97, `clouds for {under} of the time`)
	taken = stream(options({ MostClouds = 10 }), { ["Cloud Vial"] = 4 })
	assert(taken["Cloud Vial"] == 4, "no more than there are")
	local _, _, _, without_nuts = stream(options(), { Coconut = 99 })
	local nuts, _, _, with_nuts = stream(options({ MostCoconuts = 60, CoconutFrom = 0.85 }), { Coconut = 99 })
	print(string.format("%d Coconuts: bag full for %.0f s, %.0f s without", nuts.Coconut, with_nuts, without_nuts))
	assert(nuts.Coconut <= 60 and with_nuts < without_nuts * 0.6, "Coconuts")
	assert(#Core.Streams("Easy", { InField = true, Left = 900, Used = {}, Have = PLENTY, Since = {}, Bag = 1 }, options()) == 0, "off")
end

-- The Star Saw and Jelly Beans: every third Stinger comes back and keeps the saw there for 30 seconds
local function saw(level, have_stingers, have_beans, settings, length)
	local have = { Stinger = have_stingers, ["Jelly Beans"] = have_beans }
	local used, last, saw_until, shines, beans_star = {}, {}, 0, 0, 0
	local STEP = 0.5
	for step = 0, length / STEP - 1 do
		local now = step * STEP
		local star = now % 110 >= 65
		local since = {}
		for item, at in last do
			since[item] = now - at
		end
		local look = {
			Left = length - now,
			Buffs = {},
			Have = have,
			InField = true,
			Since = since,
			Used = used,
			Failed = {},
			Star = star,
			Nearly = now % 110 >= 60,
			Saw = true,
		}
		for _, item in Core.Streams(level, look, settings) do
			assert(have[item] > 0 and (not last[item] or now - last[item] >= (if item == "Stinger" then 10 else 30)), item)
			used[item] = (used[item] or 0) + 1
			last[item] = now
			have[item] -= 1
			if item == "Stinger" and used.Stinger % 3 == 0 then
				have.Stinger += 1
				saw_until = now + 30
			elseif item == "Jelly Beans" and now % 110 >= 60 then
				beans_star += 1
			end
		end
		shines += if saw_until > now then STEP else 0
	end
	return shines / length, have_stingers - have.Stinger, used, beans_star
end
for _, level in { "Medium", "Max", "Watch" } do
	local part, gone, taken = saw(level, 500, 500, options({ Beans = true, MostBeans = 30 }), 900)
	print(string.format("%s: Star Saw for %.0f%% of the boost with %d Stingers, %d Jelly Beans", level, part * 100, gone, taken["Jelly Beans"]))
	assert(part > 0.9 and gone <= 60 and taken["Jelly Beans"] >= 28 and taken["Jelly Beans"] <= 30, level)
end
do
	local part, gone, taken, in_star = saw("Watch", 24, 9, options({ Beans = true, MostBeans = 30 }), 900)
	print(string.format("few: Star Saw for %.0f%% of the boost with %d Stingers, %d of %d Jelly Beans for stars", part * 100, gone, in_star, taken["Jelly Beans"]))
	assert(gone <= 24 and part > 0.25 and in_star >= taken["Jelly Beans"] - 1 and in_star >= 8, "few of them are for stars")
	local _, none, easy = saw("Easy", 500, 500, options(), 900)
	assert(none == 0 and not easy["Jelly Beans"], "not on Easy")
	assert(Core.Spent("Stinger", 9, true) == 6 and Core.Spent("Stinger", 9, false) == 9 and Core.Spent("Glitter", 3, true) == 3)
end

-- A boost the player made: no drinks, no dice, and Glitter only when it is asked to keep the boost going
do
	_, _, used = play("Watch", options(), PLENTY, 5)
	for item in used do
		assert(item == "Snowflake", `{item} in a boost that is only watched`)
	end
	local look = { Left = 20, Buffs = {}, Have = PLENTY, Stacks = 3, StacksLeft = 20, InField = true, Since = {}, Used = {}, Failed = {} }
	assert(Core.Next("Watch", look, options()) == nil, "Glitter without being asked")
	look.KeepAlive = true
	assert(Core.Next("Watch", look, options()) == "Glitter", "the boost ends")
	look.StacksLeft = 400
	assert(Core.Next("Watch", look, options()) == nil, "Glitter too early")
	look.StacksLeft, look.Since.Glitter = 20, 300
	assert(Core.Next("Watch", look, options()) == nil, "Glitter before it is ready")
end

-- nothing that a drink from before already covers
for _, level in { "Easy", "Medium" } do
	local view = {
		Left = 900,
		Buffs = { ["Super Smoothie"] = 900 },
		Have = PLENTY,
		Stacks = 2,
		StacksLeft = 900,
		InField = true,
		Since = {},
		Used = {},
		Failed = {},
		Star = true,
		Saw = true,
	}
	assert(Core.Next(level, view, options()) == nil, `{level} uses items below a Super Smoothie`)
	view.Buffs = { ["Purple Potion"] = 900 }
	assert(Core.Next(level, view, options()) == "Enzymes")
end

-- something is missing
local drink, lower = Core.Missing("Max", { ["Red Extract"] = 1 })
assert(drink == "Super Smoothie" and lower == "Easy")
drink, lower = Core.Missing("Max", { ["Purple Potion"] = 1 })
assert(drink == "Super Smoothie" and lower == "Medium")
drink, lower = Core.Missing("Easy", {})
assert(drink == "Red Extract" and lower == nil)
assert(Core.Missing("Medium", PLENTY) == nil)

-- odds
local toy, chance = Core.BoosterOf("Pepper Patch")
assert(toy == "Red Field Booster" and math.abs(chance - 1 / 6) < 1e-9)
assert(Core.BoosterOf("Coconut Field") == nil)
assert(math.abs(Core.DiceChance({ ["Smooth Dice"] = 1 }) - 2 / 17) < 1e-9 and Core.DiceChance({}) == 0)

-- every phase ends, and nothing starts far from the field
local function look(changes)
	local result = {
		Since = 0,
		Bag = 0.5,
		BoosterDone = false,
		InField = false,
		Here = 0,
		Sprinklers = false,
		Ready = false,
		Rolling = false,
		Star = false,
	}
	for key, value in changes do
		result[key] = value
	end
	return result
end
assert(Core.NextPhase("Convert", look({}), 900, 90) == "Convert")
assert(Core.NextPhase("Convert", look({ Bag = 0 }), 900, 90) == "Booster")
assert(Core.NextPhase("Convert", look({ Since = 500 }), 900, 90) == "Booster")
assert(Core.NextPhase("Booster", look({ BoosterDone = true }), 900, 90) == "Prepare")
assert(Core.NextPhase("Prepare", look({ InField = true, Sprinklers = true, Ready = true }), 900, 90) == "Dice")
assert(Core.NextPhase("Prepare", look({ InField = true, Since = 200, Here = 90 }), 900, 90) == "Dice")
assert(Core.NextPhase("Prepare", look({ InField = true, Since = 200, Here = 60 }), 900, 90) == "Prepare")
assert(Core.NextPhase("Dice", look({ Rolling = true }), 900, 90) == "Dice")
assert(Core.NextPhase("Dice", look({}), 900, 90) == "Boost")
assert(Core.NextPhase("Prepare", look({ Since = 2000 }), 900, 90) == "Prepare")
assert(Core.NextPhase("Boost", look({ Since = 899 }), 900, 90) == "Boost")
assert(Core.NextPhase("Boost", look({ Since = 900 }), 900, 90) == "Finish")
assert(Core.NextPhase("Finish", look({ Bag = 0, Star = true }), 900, 90) == "Finish")
assert(Core.NextPhase("Finish", look({ Bag = 0 }), 900, 90) == nil)
assert(Core.NextPhase("Finish", look({ Since = 301 }), 900, 90) == nil)
print("Boost tests passed")

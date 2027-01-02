-- Run from the repo root with lune run tests/hive_maker.luau
-- Changing bees with Royal Jellies, eggs and treats: the odds against a game that rolls, and what is never touched.
local fs = require("@lune/fs")
local luau = require("@lune/luau")

local function load(path)
	return luau.load(fs.readFile(path), { debugName = path })()
end
local Core = load("src/plus/hive_maker_core.luau")
local Goal = load("src/plus/hive_goal_core.luau")
local Goals = load("src/plus/constants/hive_goals.luau")

-- the bees of the game (BeeTypes, December 2026) and the odds of a Royal Jelly (EggTypes)
local RARITY = {}
for rarity, names in
	{
		Common = "Basic",
		Rare = "Bomber Rascal Bumble Cool Brave Hasty Rad Looker Stubborn",
		Epic = "Shocked Demo Bubble Rage Frosty Exhausted Bucko Riley Honey Fire Commander",
		Legendary = "Baby Diamond Lion Shy Demon Ninja Music Carpenter",
		Event = "Bear Photon Tabby Gummy Cobalt Crimson Puppy Vicious Festive Windy Digital",
		Mythic = "Tadpole Vector Spicy Fuzzy Buoyant Precise",
	}
do
	for name in names:gmatch("%a+") do
		RARITY[name] = rarity
	end
end
local POOLS, LISTS = {}, {}
for name, rarity in RARITY do
	POOLS[rarity] = (POOLS[rarity] or 0) + 1
	LISTS[rarity] = LISTS[rarity] or {}
	table.insert(LISTS[rarity], name)
end
local RATES = { Common = 0, Rare = 0.69996, Epic = 0.27, Legendary = 0.03, Mythic = 0.00004, Event = 0 }
local ODDS = { Rates = RATES, Pools = POOLS }
local random = Random and Random.new(7) or { NextNumber = function() return math.random() end }
local function jelly()
	local luck = random:NextNumber()
	for _, rarity in { "Mythic", "Legendary", "Epic", "Rare" } do
		luck -= RATES[rarity]
		if luck < 0 then
			local list = LISTS[rarity]
			return list[math.floor(random:NextNumber() * #list) + 1]
		end
	end
	return LISTS.Rare[1]
end
local function need(text)
	local list = {}
	for name, count in text:gmatch("(%a+) ?(%d*)") do
		table.insert(list, { Bee = name, Count = tonumber(count) or 1, Rarity = RARITY[name] })
	end
	return list
end

-- what it says and what a game that rolls does
for _, text in { "Carpenter", "Rad", "Carpenter 3,Rad,Stubborn,Shocked,Lion,Baby 2,Riley 2" } do
	local missing = need(text)
	local chance = Core.Chance(missing, ODDS)
	local first, all, GAMES = 0, 0, 1500
	for _ = 1, GAMES do
		local left, wanted, count = {}, 0, 0
		for _, entry in missing do
			left[entry.Bee] = entry.Count
			wanted += entry.Count
		end
		local total = wanted
		while wanted > 0 do
			count += 1
			local bee = jelly()
			if (left[bee] or 0) > 0 then
				left[bee] -= 1
				if wanted == total then
					first += count
				end
				wanted -= 1
			end
		end
		all += count
	end
	local says, says_all = 1 / chance, Core.ForAll(missing, ODDS)
	print(string.format("%s: first one %.0f (says %.0f), all %.0f (says %.0f)", text, first / GAMES, says, all / GAMES, says_all))
	assert(math.abs(first / GAMES / says - 1) < 0.15, "jellies for the first one")
	assert(math.abs(all / GAMES / says_all - 1) < 0.15, "jellies for all")
end
assert(Core.Within(0.00375, 600) > 0.89 and Core.Within(0.00375, 600) < 0.9)
assert(Core.Chance(need("Precise"), ODDS) < 1e-5 and #Core.Rollable(need("Precise,Bear,Basic,Rad"), ODDS) == 1)
assert(Core.ForAll(need("Precise,Bear"), ODDS) == 0, "nothing a jelly can do")

-- a hive, and what may go of it
local function member(x, y, kind, extra)
	local bee = { X = x, Y = y, Type = kind, Level = 18, Gifted = false, Mutated = false, Equipped = false, Busy = false, Rarity = RARITY[kind] }
	for key, value in extra or {} do
		bee[key] = value
	end
	return bee
end
local RULES = { Gifted = true, Mutated = true, Equipped = true, Types = {} }
local LIMITS = { Jellies = 5000, MostForOne = 600, LeastChance = 0.8, UseOwn = true, UseMythic = true, UseTreats = true }
local function limits(extra)
	local copy = table.clone(LIMITS)
	for key, value in extra do
		copy[key] = value
	end
	return copy
end
do
	local bees = {
		member(1, 1, "Bomber"),
		member(2, 1, "Shy", { Gifted = true }),
		member(3, 1, "Shy", { Gifted = true }),
		member(4, 1, "Rad", { Gifted = true }),
		member(5, 1, "Cool", { Mutated = true }),
		member(1, 2, "Brave", { Equipped = true }),
		member(2, 2, "Hasty", { Busy = true }),
		member(3, 2, "Precise"),
		member(4, 2, "Bear"),
		member(5, 2, "Bumble"),
	}
	local function names(rules)
		local free, kept = Core.Free(bees, bees, rules)
		local list, count = {}, 0
		for i, bee in free do
			list[i] = bee.Type
		end
		for _, number in kept do
			count += number
		end
		return table.concat(list, " "), count
	end
	assert(names(RULES) == "Bomber Bumble", names(RULES))
	assert(select(2, names(RULES)) == 8)
	--everything allowed: a spare gifted bee may go, the last of its kind, mythic, event and combo bees never
	local all = { Gifted = false, Mutated = false, Equipped = false, Types = { Bumble = true } }
	assert(names(all) == "Bomber Shy Cool Brave", names(all))
end

-- the order: what is free, mythic eggs for what is missing the most, then jellies for all others at once
do
	local free = {}
	for i = 1, 8 do
		free[i] = member(i, 1, "Bomber")
	end
	local missing = need("Precise 4,Spicy 8,Carpenter 2,Rad,Photon")
	local wanted = { Precise = 11, Spicy = 11, Carpenter = 3, Rad = 1, Photon = 1 }
	local items = { PhotonBeeJelly = 1, ["Choose-A-Mythic"] = 1, MythicJelly = 1 }
	local steps = Core.Steps(missing, free, items, ODDS, LIMITS, wanted)
	local text = {}
	for i, step in steps do
		text[i] = `{step.Item}:{table.concat(step.With, "/")}`
		assert(step.X == i and step.Ready, text[i])
	end
	assert(
		table.concat(text, " ")
			== "PhotonBeeJelly:Photon Choose-A-Mythic:Spicy MythicJelly:Precise/Spicy "
				.. "RoyalJelly:Carpenter/Rad RoyalJelly:Carpenter/Rad RoyalJelly:Carpenter/Rad",
		table.concat(text, " ")
	)
	assert(steps[2].Choice == "Spicy" and missing[2].Count == 8, "the list of the goal is left as it was")
	-- limits
	for _, case in
		{
			{ { Jellies = 0 }, false },
			{ { Jellies = 20 }, true },
			{ { MostForOne = 5 }, false },
			{ { MostForOne = 5, LeastChance = 0.3 }, true },
		}
	do
		local step = Core.Steps(need("Rad"), free, {}, ODDS, limits(case[1]), {})[1]
		assert(step and step.Ready == case[2], `{step.Budget} jellies: {step.Chance}`)
	end
	local off = Core.Steps(missing, free, items, ODDS, limits({ UseOwn = false, UseMythic = false }), wanted)
	assert(not off[1].Ready and not off[2].Ready and not off[3].Ready and off[4].Ready, "switches")
	assert(#Core.Steps(missing, {}, items, ODDS, LIMITS, wanted) == 0, "no bee may go")
	assert(#Core.Steps(missing, { free[1] }, items, ODDS, LIMITS, wanted) == 1)
	local function name_of(item)
		return item
	end
	local said = Core.Describe(steps[4], name_of)
	assert(said:find("Bomber 18 (column 4, row 1) to Carpenter or Rad: about 12 Royal Jellies, 100% with 600", 1, true), said)
end
assert(Core.NumberText(1234567) == "1,234,567" and Core.NumberText(999) == "999" and Core.NumberText(123456) == "123,456")

-- Star Treats: a kind without a gifted bee first, then the rare ones, and never one that goes
do
	local bees = {
		member(1, 1, "Spicy", { Gifted = true }),
		member(2, 1, "Spicy"),
		member(3, 1, "Rad"),
		member(4, 1, "Precise"),
		member(5, 1, "Bomber"),
	}
	local gifts = Core.Gifts(bees, { [501] = true })
	assert(#gifts == 3 and gifts[1].Type == "Precise" and gifts[2].Type == "Rad" and gifts[3].X == 2)
	assert(#Core.Treats(gifts, 2, true) == 2 and not Core.Treats(gifts, 1, false)[1].Ready)
end
-- Mutations: a combo wants one kind, the others any good one. The chances are the ones of the game
do
	local SHARES = { Attack = 1.25 / 5.8, ["Convert Rate"] = 1.5 / 5.8, Movespeed = 0.1 / 5.8, ["Critical Chance"] = 0.1 / 5.8 }
	local function good()
		return { "Movespeed", "Attack" }
	end
	local bees = {
		member(1, 1, "Spicy", { Level = 15, Gifted = true }),
		member(2, 1, "Spicy", { Level = 20 }),
		member(3, 1, "Spicy", { Level = 21, Gifted = true, Mutated = true }),
		member(4, 1, "Precise", { Level = 19, Gifted = true }),
	}
	local wishes = {
		{ Bee = "Precise", Count = 1, Mutation = "Movespeed", Combo = false },
		{ Bee = "Spicy", Count = 1, Mutation = "Critical Chance", Combo = true },
		{ Bee = "Spicy", Count = 1, Mutation = "Movespeed", Combo = false },
	}
	local rules = { Berries = 2000, MostForOne = 1000, Neons = 2, LeastChance = 0.8, Allowed = true }
	local steps = Core.Mutations(bees, wishes, good, SHARES, rules)
	assert(#steps == 3 and steps[1].X == 1 and steps[1].With[1] == "Critical Chance", "the combo first, with the gifted one")
	assert(math.abs(steps[1].Expected - 5800) < 1 and not steps[1].Ready, `{steps[1].Expected} Bitterberries for one kind`)
	assert(steps[2].Type == "Precise" and math.abs(steps[2].Expected - 430) < 1 and steps[2].Ready, `{steps[2].Expected}`)
	assert(steps[3].X == 2 and not steps[3].Ready, "two Neonberries are not enough for three bees")
	rules.Neons, rules.Berries = 9, 300
	steps = Core.Mutations(bees, wishes, good, SHARES, rules)
	assert(steps[2].Budget == 0 and not steps[2].Ready and steps[1].Budget == 300, "no more berries than there are")
	local text = Core.Describe(steps[1], function(item)
		return item
	end)
	assert(text:find("Spicy 15 (column 1, row 1) with Critical Chance: a Neonberry and about 5,800 Bitterberries, 5% with 300", 1, true), text)
end
assert(table.concat(Core.PlainBees({ "Rad Bee", "Fire Bee" }), " ") == "Rad Fire")
assert(Core.PlainBees({ "Gifted Rad Bee" }) == nil and Core.PlainBees({ "Critical Chance Spicy Bee" }) == nil)

-- whole hives: change until nothing is left to do. It ends, comes closer to the goal with every bee, keeps what is
-- protected and stays within the jellies it has
local done, closer, spent_all = 0, 0, 0
local KINDS = {}
for name in RARITY do
	table.insert(KINDS, name)
end
table.sort(KINDS)
for game = 1, 60 do
	local goal = Goals.Goals[if game % 2 == 0 then "Red Meta" else "Red Combos"]
	local bees = {}
	for i = 0, 49 do
		local kind = if random:NextNumber() < 0.5
			then goal.Bees[math.floor(random:NextNumber() * #goal.Bees) + 1].Bee
			else KINDS[math.floor(random:NextNumber() * #KINDS) + 1]
		bees[i + 1] = member(i % 5 + 1, i // 5 + 1, kind, {
			Gifted = random:NextNumber() < 0.3,
			Mutated = random:NextNumber() < 0.1,
			Equipped = random:NextNumber() < 0.1,
			Busy = random:NextNumber() < 0.1,
			Color = "White",
			Level = math.floor(random:NextNumber() * 20) + 1,
		})
	end
	local wanted = {}
	for _, entry in goal.Bees do
		wanted[entry.Bee] = entry.Count
	end
	local jellies, before = math.floor(random:NextNumber() * 6000), nil
	local started = jellies
	local protected = {}
	for _, bee in bees do
		if bee.Gifted or bee.Mutated or bee.Equipped or bee.Busy or bee.Rarity == "Mythic" or bee.Rarity == "Event" then
			protected[bee] = bee.Type
		end
	end
	local rounds = 0
	while true do
		rounds += 1
		assert(rounds < 200, "it never ends")
		local progress = Goal.Compare(bees, goal, {}, function(bee)
			return RARITY[bee]
		end)
		before = before or progress.Have
		assert(progress.Have >= before, "further away from the goal")
		closer += progress.Have - before
		before = progress.Have
		local free = Core.Free(progress.Surplus, bees, RULES)
		local step = Core.Steps(progress.Missing, free, {}, ODDS, limits({ Jellies = jellies }), wanted)[1]
		if not step or not step.Ready then
			break
		end
		local target
		for _, bee in bees do
			if bee.X == step.X and bee.Y == step.Y then
				target = bee
			end
		end
		assert(target.Type == step.Type and not protected[target], `{step.Type} is protected`)
		for _ = 1, step.Budget do
			jellies -= 1
			target.Type = jelly()
			target.Rarity = RARITY[target.Type]
			if table.find(step.With, target.Type) or target.Rarity == "Mythic" then
				done += 1
				break
			end
		end
		assert(jellies >= 0, "more jellies than there are")
	end
	spent_all += started - jellies
	for bee, kind in protected do
		assert(bee.Type == kind, `a protected {kind} became a {bee.Type}`)
	end
end
print(`60 hives: {done} bees changed for {math.floor(spent_all / done)} Royal Jellies each, {closer} closer to the goal`)
assert(done > 60 and closer >= done * 0.95)
print("Hive maker tests passed")

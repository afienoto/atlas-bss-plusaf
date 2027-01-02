-- Run from the repo root with lune run tests/meta_hive.luau
-- The recipes of all combos, layouts with many combos at once, and the way to the hives of guides.
local fs = require("@lune/fs")
local luau = require("@lune/luau")

local function load(path)
	return luau.load(fs.readFile(path), {
		debugName = path,
		environment = {
			require = function()
				return {}
			end,
		},
		injectGlobals = true,
	})()
end

local Text = load("src/plus/beesmas/combo_text.luau")
local Value = load("src/plus/beesmas/combo_value.luau")
local Core = load("src/plus/beesmas/combos_core.luau")
local Layout = load("src/plus/beesmas/layout_core.luau")
local Goal = load("src/plus/hive_goal_core.luau")
local Goals = load("src/plus/constants/hive_goals.luau")
local Key = Core.Key

local function equal(actual, expected, what)
	if actual ~= expected then
		error(`{what or "value"}: expected {expected}, got {actual}`, 2)
	end
end

-- the list leaves out the Digital Bee, because it has no priority in the Robo Bear Challenge
local bees_file = fs.readFile("src/plus/constants/bees.luau") .. '"Digital"'

-- every recipe can be read, has bees of the game that touch each other, and fits into the hive
local recipes, combos = {}, {}
do
	for _, line in load("src/plus/constants/combo_recipes.luau") do
		local recipe = assert(Text.Read(line), `not a recipe: {line}`)
		assert(not recipes[recipe.Name], `{recipe.Name} is there twice`)
		recipes[recipe.Name] = recipe
		assert(#recipe.Slots >= 3 and #recipe.Gives >= 1 and recipe.Reward ~= "", recipe.Name)
		local reached, more = { [1] = true }, true
		while more do
			more = false
			for i in reached do
				for j, to in recipe.Slots do
					local from = recipe.Slots[i]
					local dx, dy = math.abs(from.Column - to.Column), math.abs(from.Height - to.Height)
					if not reached[j] and (dx == 0 and dy == 2 or dx == 1 and dy == 1) then
						reached[j], more = true, true
					end
				end
			end
		end
		for i, slot in recipe.Slots do
			assert(reached[i], `{recipe.Name}: the {slot.Type} Bee touches no other`)
			assert(bees_file:find(`"{slot.Type}"`, 1, true), `there is no {slot.Type} Bee`)
		end
		local combo = assert(Core.FromGuide(recipe), `{recipe.Name} is not on the slots of a hive`)
		table.insert(combos, combo)
	end
	equal(#combos, 204, "combos of the game")
	equal(Text.Read("no recipe"), nil)
	equal(Text.Read("Name||Rad 0|+5% Pollen|1 Glue"), nil, "a bee without a place")
end

-- a published hive of 50 slots (hivecombos.org/red-hive-combos) runs these fifteen. Found with our places, so the
-- places are right, and not turned or mirrored
local PUBLISHED = {
	"Normies",
	"The Radicals",
	"Safari",
	"Red Team Go!",
	"Red Handed",
	"Hateful Heart",
	"Cayennester",
	"Red Buds",
	"Rascal Traps",
	"Mischief Maker",
	"Candlestack",
	"Molotovers",
	"My Mixtape",
	"Microboosters",
	"The Three Kings",
}
local published = {}
for y, row in
	{
		"Lion Lion Riley Spicy Hasty",
		"Lion Fire Rad Bumble Stubborn",
		"- Fire Shy Spicy Bomber",
		"Rad Fire Rascal Basic Bumble",
		"Rad Riley Shy Rascal Brave",
		"Rad Looker Rad Lion Riley",
		"Hasty Demo Shocked Bumble Demon",
		"Rascal Music Demon Basic Demon",
		"Spicy Rascal Cool Bumble Rad",
		"Fire Rascal Rascal Shy Shy",
	}
do
	for x, name in string.split(row, " ") do
		if name ~= "-" then
			published[Key(x, y)] = { Type = name, Level = 20, Gifted = false }
		end
	end
end

--- Places of a hive where a combo is complete, without the planner
local function complete(hive, combo)
	local found = {}
	for x = 1, 5 do
		for y = 1, 10 do
			local spots = Core.Place(combo.Slots, x, y)
			local good = spots ~= nil
			for i, spot in spots or {} do
				local bee, slot = hive[Key(spot.X, spot.Y)], combo.Slots[i]
				good = good
					and bee ~= nil
					and bee.Type == slot.Type
					and (not slot.Gifted or bee.Gifted)
					and (not combo.Mutation or (bee.Mutations or {})[combo.Mutation] == true)
			end
			if good then
				table.insert(found, spots)
			end
		end
	end
	return found
end
do
	local runs = {}
	for _, combo in combos do
		if #complete(published, combo) > 0 then
			runs[combo.Name] = true
		end
	end
	for _, name in PUBLISHED do
		assert(runs[name], `{name} does not run in the published hive`)
	end
end

-- what the words of a combo mean
do
	local function bonus(text)
		return Text.Bonuses({ text }).HiveBonus[1]
	end
	local red = bonus("+15% Red Pollen")
	assert(red.Type == "PollenBonus" and red.Op == "Add" and red.Value == 0.15 and red.Params.Color == "Red")
	assert(bonus("-30% Blue Pollen").Value == -0.3)
	assert(bonus("x1.1 Red Field Capacity").Value == 1.1 and bonus("x1.1 Red Field Capacity").Params.Color == "Red")
	assert(math.abs(bonus("+20% Unique Instant Conversion").Value - 0.8) < 1e-9, "the part that is left")
	assert(bonus("x1.2 Coconut Field Pollen").Params.Zone == "Coconut Field")
	assert(bonus("+1 Max Red Boost Stacks").Params.Buff == "Red Boost")
	equal(bonus("Inferno lobs Rage"), nil)
	equal(bonus("+10% chance for Blue Bomb to lob Blue Bomb"), nil)

	local function score(name, color)
		local recipe = recipes[name]
		return Value.Score(Text.Bonuses(recipe.Gives), { Color = color, Field = "Pepper Patch", Bees = 50, Slots = 3 })
			+ Text.Extra(name, recipe.Gives, color)
	end
	for _, name in { "Flames of Fury", "Red Faction", "Fervent Wish", "Red Team Go!", "Getting Revenge", "Hot Shot" } do
		assert(score(name, "Red") > score(name, "Blue") * 2, `{name} is for red hives`)
	end
	for _, name in { "Floating Wish", "Blue Team Go!", "True Blue", "Dazzling Drain" } do
		assert(score(name, "Blue") > score(name, "Red") * 2, `{name} is for blue hives`)
	end
	assert(score("Inciner-Hate", "Red") > 0.02, "pollen that is converted at once is good")
	assert(score("The Accelerators", "Red") < score("Red Faction", "Red"), "boosts that end twice as fast")
end

local seed = 1
local function random(most)
	seed = seed * 16807 % 2147483647
	return seed % most + 1
end
local function shuffled(hive)
	local keys, bees = {}, {}
	for x = 1, 5 do
		for y = 1, 10 do
			if hive[Key(x, y)] then
				table.insert(keys, Key(x, y))
				table.insert(bees, hive[Key(x, y)])
			end
		end
	end
	for i = #bees, 2, -1 do
		local j = random(i)
		bees[i], bees[j] = bees[j], bees[i]
	end
	local result = {}
	for i, key in keys do
		result[key] = bees[i]
	end
	return result
end

--- Does the swaps, and looks at the hive without trusting the layout
local function check(hive, layout, most, locked, what)
	assert(#layout.Swaps <= most, `{what}: {#layout.Swaps} swaps, {most} are allowed`)
	local now = table.clone(hive)
	for _, swap in layout.Swaps do
		local from, to = Key(swap.FromX, swap.FromY), Key(swap.ToX, swap.ToY)
		assert(from ~= to and now[from] and now[to], `{what}: a swap with an empty slot`)
		assert(not locked[from] and not locked[to], `{what}: a swap with a locked slot`)
		equal(now[from].Type, swap.Bee, `{what}: bee of a swap`)
		now[from], now[to] = now[to], now[from]
	end
	local taken, names = {}, {}
	for _, combo in layout.Combos do
		assert(not names[combo.Name], `{what}: {combo.Name} twice`)
		names[combo.Name] = true
		for _, slot in combo.Slots do
			local key = Key(slot.X, slot.Y)
			assert(not taken[key], `{what}: two combos in one slot`)
			taken[key] = true
		end
		local there = false
		for _, known in combos do
			for _, spots in if known.Name == combo.Name then complete(now, known) else {} do
				local same = true
				for i, spot in spots do
					same = same and spot.X == combo.Slots[i].X and spot.Y == combo.Slots[i].Y
				end
				there = there or same
			end
		end
		assert(there, `{what}: {combo.Name} is not complete after the swaps`)
	end
	for key, bee in now do
		equal(layout.Hive[key], bee, `{what}: the hive that is shown`)
	end
end

local function make(hive, worth, most, locked, more)
	local rules = { Worth = worth, Place = Core.Place, MaxSwaps = most, SwapCost = 0.0005, Locked = locked }
	for key, value in more or {} do
		rules[key] = value
	end
	return Layout.Make(hive, combos, rules)
end

-- the bees of the published hive in any order: the planner finds about as many combos again
do
	local wanted = {}
	for _, name in PUBLISHED do
		wanted[name] = true
	end
	local function worth(name)
		return if wanted[name] then 0.03 else 0
	end
	local fewest = math.huge
	for round = 1, 3 do
		local hive = shuffled(published)
		local layout = make(hive, worth, math.huge, {})
		check(hive, layout, math.huge, {}, `published {round}`)
		fewest = math.min(fewest, #layout.Combos)
	end
	assert(fewest >= 12, `only {fewest} of 15 combos found`)

	--in place already: nothing moves
	local layout = make(published, worth, math.huge, {}, { SwapCost = 0.002 })
	check(published, layout, math.huge, {}, "in place")

	--few swaps, locked slots, and the same answer every time
	local hive = shuffled(published)
	for _, most in { 0, 1, 3, 8, 15 } do
		local locked = { [Key(1, 1)] = true, [Key(3, 5)] = true }
		local small = make(hive, worth, most, locked)
		if small then
			check(hive, small, most, locked, `{most} swaps`)
		end
		local again = make(hive, worth, most, locked)
		equal(small and #small.Swaps, again and #again.Swaps, "the same search")
	end
	equal(
		make(hive, function()
			return 0
		end, 50, {}),
		nil,
		"no combo that helps"
	)
end

-- random hives with gifted and mutated bees, few of each
do
	local kinds = { "Precise", "Spicy", "Vector", "Rad", "Riley", "Rage", "Fire", "Diamond", "Bucko", "Demon", "Shy" }
	local function worth(name)
		return #name / 500
	end
	for round = 1, 12 do
		local hive = {}
		for x = 1, 5 do
			for y = 1, 10 do
				if random(12) > 1 then
					local mutation = ({ "Critical Chance", "Ability Rate", "Gather Amount" })[random(6)]
					hive[Key(x, y)] = {
						Type = kinds[random(#kinds)],
						Level = 20,
						Gifted = random(2) == 1,
						Mutations = if mutation then { [mutation] = true } else nil,
					}
				end
			end
		end
		local most = random(25)
		local layout = make(hive, worth, most, {}, { Tries = 2500 })
		if layout then
			check(hive, layout, most, {}, `random {round}`)
		end
	end
end

-- the goals: full hives, and the one for combos runs what it promises
do
	local function rarity()
		return "Epic"
	end
	for name, goal in Goals.Goals do
		local total, seen = 0, {}
		for _, entry in goal.Bees do
			assert(bees_file:find(`"{entry.Bee}"`, 1, true), `{name}: there is no {entry.Bee} Bee`)
			assert(not seen[entry.Bee], `{name}: {entry.Bee} twice`)
			seen[entry.Bee] = true
			total += entry.Count
		end
		assert(total == 50 or name == "White Meta" and total == 49, `{name} has {total} bees`)
		assert(Goals.Guides[goal.Color], name)
	end
	for color, guide in Goals.Guides do
		for _, entry in guide.Beequips do
			for _, bee in entry.On do
				assert(bees_file:find(`"{bee}"`, 1, true), `{color}: {entry.Name} on no bee`)
			end
		end
	end

	--a hive of ordinary bees becomes the combo hive
	local bees = {}
	for x = 1, 5 do
		for y = 1, 10 do
			table.insert(bees, {
				X = x,
				Y = y,
				Type = if y <= 2 then "Precise" else "Bomber",
				Level = 10 + y,
				Gifted = y == 1,
				Color = if y <= 2 then "Red" else "White",
				Rarity = if y <= 2 then "Mythic" else "Rare",
			})
		end
	end
	local progress = Goal.Compare(bees, Goals.Goals["Red Combos"], Goals.Guides.Red.Mutations, rarity)
	equal(progress.Have, 10, "Precise Bees that stay")
	equal(#progress.Changes, 40, "all others go")
	equal(progress.Changes[1].Level, 13, "the lowest first")
	equal(progress.Plain[1].Bee .. progress.Plain[1].Count, "Precise5", "not gifted yet")
	local layout = make(progress.Hive, function(name)
		return Text.Extra(name, recipes[name].Gives, "Red")
			+ Value.Score(
				Text.Bonuses(recipes[name].Gives),
				{ Color = "Red", Field = "Pepper Patch", Bees = 50, Slots = 3 }
			)
	end, math.huge, {})
	check(progress.Hive, layout, math.huge, {}, "combo hive")
	local runs = {}
	for _, combo in layout.Combos do
		runs[combo.Name] = true
	end
	for _, name in
		{
			"Flames of Fury",
			"Red Faction",
			"Fervent Wish",
			"Getting Revenge",
			"Cosmic Coconuts",
			"Hot Shot",
			"Cayennester",
		}
	do
		assert(runs[name], `{name} is not in the combo hive`)
	end
	assert(#layout.Combos >= 8, `{#layout.Combos} combos in the combo hive`)
	local text = table.concat(Goal.Steps(progress, 4, true), "\n")
	for _, part in
		{ "Hatch: Precise, 11 Spicy", "Make gifted: 5 Precise", "Mutations for combos: 2 Spicy Critical Chance" }
	do
		assert(text:find(part, 1, true), `{part} is not in:\n{text}`)
	end
	assert(
		text:find("Change: ", 1, true) and not table.concat(Goal.Steps(progress, 4, false)):find("Change: ", 1, true)
	)
	equal(progress.Hive[Key(1, 1)].Gifted, true)
	assert(not bees[1].Groups, "the hive of the player is not changed")

	--a gifted or mutated bee, a mythic and an event bee are missed more than a plain one
	local few = {
		{ X = 1, Y = 1, Type = "Buoyant", Level = 20, Gifted = true, Color = "Blue", Rarity = "Mythic" },
		{ X = 2, Y = 1, Type = "Cobalt", Level = 20, Gifted = false, Color = "Blue", Rarity = "Event" },
		{ X = 3, Y = 1, Type = "Bumble", Level = 20, Gifted = false, Color = "Blue", Rarity = "Rare" },
		{ X = 4, Y = 1, Type = "Rage", Level = 20, Gifted = true, Color = "Red", Rarity = "Epic" },
		{ X = 5, Y = 1, Type = "Rascal", Level = 20, Gifted = false, Color = "Red", Rarity = "Rare" },
	}
	local order = {}
	for i, change in Goal.Compare(few, Goals.Goals["Red Meta"], Goals.Guides.Red.Mutations, rarity).Changes do
		order[i] = change.Type
	end
	equal(table.concat(order, " "), "Bumble Rascal Rage Cobalt Buoyant", "who goes first")

	--done: nothing is left to say
	local full = {}
	for _, entry in Goals.Goals["Red Meta"].Bees do
		for _ = 1, entry.Count do
			table.insert(full, {
				X = #full % 5 + 1,
				Y = #full // 5 + 1,
				Type = entry.Bee,
				Level = 20,
				Gifted = true,
				Color = "Red",
				Rarity = "Epic",
				Groups = { Movespeed = true },
			})
		end
	end
	local finished = Goal.Compare(full, Goals.Goals["Red Meta"], Goals.Guides.Red.Mutations, rarity)
	equal(finished.Have, 50)
	equal(#Goal.Steps(finished, 4, true), 0, "steps of a hive that is done")
end

print("Meta hive tests passed")

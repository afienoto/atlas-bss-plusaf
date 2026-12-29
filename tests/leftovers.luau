-- Run from the repo root with lune run tests/leftovers.luau
-- Blender, amulets, Royal Jelly, bee levels and Robo Party.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local function load(name)
	return luau.load(fs.readFile(`src/features/{name}.luau`))()
end

-- Blender
do
	local core = load("blender_core")
	local function part(name, amount)
		return { Category = "Eggs", Type = name, Amount = amount }
	end
	local recipes = {
		Gumdrops = { Time = 300, Ingredients = { part("Blueberry", 3), part("Strawberry", 3), part("Pineapple", 3) } },
		RedExtract = { Time = 300, Ingredients = { part("Strawberry", 50), part("RoyalJelly", 10) } },
	}
	local function get(name)
		return recipes[name]
	end
	local eggs = { Blueberry = 130, Strawberry = 500, Pineapple = 112, RoyalJelly = 200 }
	local name, count = core.Choose(get, eggs, 4, 100)
	assert(name == "Gumdrops" and count == 4, "the cheapest when it is enough")
	name, count = core.Choose(get, eggs, 10, 100)
	assert(name == "RedExtract" and count == 8, `{name} {count}`)
	name, count = core.Choose(get, eggs, 500, 0)
	assert(name == "Gumdrops" and count == 24, "never an endless order")
	assert(core.Choose(get, { Blueberry = 99 }, 5, 100) == nil, "the ones to keep are kept")
	local order = { Recipe = "Gumdrops", Count = 5, StartTime = 1000 }
	assert(core.Done(order, recipes.Gumdrops, 1000 + 299) == 0 and core.Done(order, recipes.Gumdrops, 1000 + 601) == 2)
	assert(core.Done(order, recipes.Gumdrops, 99999) == 5 and core.Done(order, nil, 99999) == 0)

	-- every recipe in the list exists in the game, when its code is around
	local game_file = "bss/scripts/ReplicatedStorage/BlenderRecipes.luau"
	if fs.isFile(game_file) then
		local real = luau.load(fs.readFile(game_file))()
		for listed in fs.readFile("src/features/blender_core.luau"):match("RECIPES = {(.-)}"):gmatch('"(%w+)"') do
			assert(real.Get(listed), listed)
		end
	end
end

-- Amulets
do
	local compare = load("amulets_core").Compare
	local gold, silver = "Gold Ant Amulet", "Silver Ant Amulet"
	assert(compare(silver, "\n+5% Pollen", nil, "None") == "new", "the first one")
	assert(compare(gold, "\n+10% Pollen\n+3% Capacity", silver, "\n+5% Pollen\n+3% Capacity") == "new")
	assert(compare(gold, "\n+4% Pollen", gold, "\n+5% Pollen\n+3% Capacity") == "old")
	assert(compare(gold, "\n+5% Pollen", gold, "\n+5% Pollen") == "old", "the same is no reason to change")
	assert(compare(gold, "\n+9% Pollen\n+1% Capacity", silver, "\n+5% Pollen\n+3% Capacity") == "new", "a higher tier")
	assert(compare(silver, "\n+9% Pollen\n+1% Capacity", gold, "\n+5% Pollen\n+3% Capacity") == "old")
	assert(compare(gold, "\n+9% Pollen\n+1% Capacity", gold, "\n+5% Pollen\n+3% Capacity") == "ask")
	local passive = "\n+5% Pollen\nPassive: Something"
	assert(compare(gold, "\n+9% Pollen", gold, passive) == "ask", "losing a passive is never decided alone")
	assert(compare(gold, "\n+1,200 Capacity", gold, "\n+900 Capacity") == "new")
end

-- Royal Jelly and levels
do
	local core = load("quest_items_core")
	local function bee(x, type, level, extra)
		local entry = { X = x, Y = 1, Type = type, Level = level, Gifted = false, Mutated = false, Busy = false }
		for key, value in extra or {} do
			entry[key] = value
		end
		return entry
	end
	local allowed = { Bomber = true, Cool = true, Rad = true }
	local bees = {
		bee(1, "Tadpole", 1),
		bee(2, "Bomber", 2, { Gifted = true }),
		bee(3, "Cool", 2, { Mutated = true }),
		bee(4, "Cool", 3, { Busy = true }),
		bee(5, "Rad", 7),
		bee(6, "Bomber", 5),
	}
	assert(core.PickJelly(bees, allowed).X == 6, "never a gifted, mutated or combo bee, nor another type")
	assert(core.PickJelly(bees, {}) == nil)
	assert(core.PickLevel(bees, 7).X == 6 and core.PickLevel(bees, 1) == nil, "the one closest to the level")
	assert(core.TreatsFor(1000, 2, 10, 500, 100) == 50 and core.TreatsFor(100000, 1, 10, 500, 100) == 400)
	assert(core.TreatsFor(nil, 1, 10, 500, 0) == 0 and core.TreatsFor(5, nil, 10, 50, 100) == 0)
end

-- Emptying the bag without the hive, Mondo Chick and winds
do
	local core = load("instant_core")
	local both = { ["Micro Converter"] = true, ["Ticket Converters"] = true }
	local near = { Name = "B", Distance = 80, Cost = 1, Ready = true }
	local far = { Name = "A", Distance = 300, Cost = 1, Ready = true }
	local function choose(allowed, micros, since, converters, tickets, hive)
		local how, converter = core.Choose(allowed, micros, 2, since, converters, tickets, 500, hive)
		return how, converter and converter.Name
	end
	assert(core.MayUseMicro(false, nil, 5) and not core.MayUseMicro(true, nil, 5), "they can be kept for boosts")
	assert(core.MayUseMicro(true, 0, 5) and core.MayUseMicro(true, 4, 5) and not core.MayUseMicro(true, 5, 5))
	assert(not core.MayUseMicro(false, 5, 5) and not core.MayUseMicro(true, 0, 0), "a boost has a limit")
	assert(choose(both, 3, 100, { near }, 900, 400) == "micro", "the one in the bag goes first")
	assert(select(2, choose(both, 2, 100, { far, near }, 900, 400)) == "B", "two are kept, so the nearest machine")
	assert(choose(both, 3, 2, {}, 900, 400) == nil, "still on cooldown")
	assert(choose(both, 0, 100, { near }, 500, 400) == nil, "500 tickets are kept")
	assert(choose(both, 0, 100, { far }, 900, 100) == nil, "much further than the hive")
	near.Ready = false
	assert(choose(both, 0, 100, { near }, 900, 400) == nil)
	near.Ready = true
	assert(choose({ ["Micro Converter"] = true }, 0, 100, { near }, 900, 400) == nil, "tickets were not allowed")
	assert(choose({}, 9, 100, { near }, 900, 400) == nil)

	assert(core.MondoIn(7200 - 25, nil) == 25 and core.MondoIn(9000, 5430) == 30, "the full hour, or as he came last")
	assert(core.WaitForMondo(7200 - 25, nil, 30) and not core.WaitForMondo(7200 - 35, nil, 30))
	assert(
		core.WaitForMondo(7200 + 20, nil, 30) and not core.WaitForMondo(7200 + 60, nil, 30),
		"not longer than he may be late"
	)

	local windiest = load("boosts_core").Windiest
	local function any()
		return true
	end
	local winds =
		{ Rose = { Stacks = 3, Left = 900 }, Cactus = { Stacks = 5, Left = 20 }, Pepper = { Stacks = 3, Left = 900 } }
	assert(windiest(winds, "Clover", nil, any) == "Pepper", "Cactus is almost over")
	assert(windiest(winds, "Pepper", nil, any) == nil, "home wins with as many")
	assert(windiest(winds, "Clover", "Cactus", any) == "Cactus", "but nobody leaves for the last seconds")
	assert(windiest(winds, "Clover", nil, function(field)
		return field == "Rose"
	end) == "Rose")
	assert(windiest({}, "Clover", nil, any) == nil)
end

-- Stick Bug
do
	local core = load("stick_core")
	local level, field = core.ParseTarget("Lvl 12 at Pine Tree Forest")
	assert(level == 12 and field == "Pine Tree Forest" and core.ParseTarget("Nowhere") == nil)
	assert(core.ParseClock("9:32") == 572 and core.ParseClock("1:00:05") == 3605 and core.ParseClock("") == nil)
	assert(core.ParseScore("1,234,567") == 1234567 and core.ParseScore("-") == nil)
	assert(core.Radius("Stick Bug (Lvl 3)") == 21 and core.Radius("Festive Nymph (Lvl 2)") == 7.5)
	assert(core.Radius("Ladybug (Lvl 5)") == nil)

	local function any()
		return true
	end
	local near, far = { Field = "Rose", Distance = 60, Key = 1 }, { Field = "Cactus", Distance = 900, Key = 2 }
	local goal, totem = core.Goal("Clover", "Spider", { far, near }, 500, true, any)
	assert(goal == "Rose" and totem == near, "the nearest totem first")
	goal, totem = core.Goal("Clover", "Spider", { near }, 500, false, any)
	assert(goal == "Clover" and totem == nil, "where he was seen goes before what the window says")
	assert(core.Goal("Clover", nil, { near }, 40, true, any) == "Clover", "too late for a totem")
	assert(core.Goal(nil, "Spider", {}, 500, true, any) == "Spider")
	assert(core.Goal("Locked", "Locked", {}, 500, true, function()
		return false
	end) == nil)
	-- the rule for totems against every second played out: 3/4 of the damage with one, none on the way
	for _, distance in { 30, 100, 260, 500 } do
		for left = 10, 600, 10 do
			local away = 2 * distance / 35 + 10
			local go, stay = math.max(left - away, 0), left * 0.75
			assert(core.TotemPays(distance, left) == (go >= stay), `{distance} studs, {left} s`)
		end
	end

	local free = "Use free entry to start the challenge."
	local pay = "Pay 50 Tickets to start the challenge."
	assert(core.Choice({ free, pay, "Cancel" }) == 1)
	assert(core.Choice({ free:sub(1, -2) .. ". (12:01:00)", pay, "Cancel" }) == nil, "never the tickets")
	assert(core.Choice({ "Give Present to Stick Bug.", "Talk to Stick Bug." }) == 2)
	assert(core.Choice({ "Give Translator to Stick Bug.", "Leave" }) == nil)

	local function step(x, y, half)
		return { X = x, Y = y, Z = 0, Half = half or 2 }
	end
	local height, reach = core.Jump(65, 196.2, 30)
	assert(height > 9 and height < 11 and reach > 10 and reach < 16)
	local steps = { step(52, 24), step(20, 8), step(36, 16), step(500, 5) }
	local way = core.Climb(steps, step(5, 0, 0), step(66, 32, 5), height, reach)
	assert(way and table.concat(way, " ") == "2 3 1", "one jump after the other")
	assert(#core.Climb(steps, step(60, 30, 0), step(66, 32, 5), height, reach) == 0, "already close enough")
	assert(core.Climb(steps, step(5, 0, 0), step(66, 60, 5), height, reach) == nil, "too high")
	assert(core.Climb({}, step(5, 0, 0), step(66, 32, 5), height, reach) == nil)
end

-- Robo Party
do
	local choose = load("party_core").Choose
	local function mob(field, distance)
		return { Name = "Party Cogmower", Field = field, Distance = distance }
	end
	assert(choose({}, "Rose") == nil)
	assert(choose({ mob("Rose", 400), mob("Clover", 20) }, nil) == "Clover")
	assert(choose({ mob("Rose", 5), mob("Clover", 60) }, "Rose") == "Rose")
	assert(choose({ mob("Clover", 200), mob("Clover", 200), mob("Clover", 210), mob("Rose", 300) }, nil) == "Clover")
end

-- Dice
do
	local core = load("dice_core")
	local function allowed(field)
		return field ~= "Dandelion Field"
	end
	local options = { Wanted = 2, Time = 90, Keep = 1, Required = false }
	local eggs = { FieldDice = 5, SmoothDice = 1, LoadedDice = 9 }
	local dice = { ["Field Dice"] = true, ["Smooth Dice"] = true }
	assert(
		core.Choose({}, allowed, dice, eggs, options) == "FieldDice",
		"only allowed dice, and one Smooth Dice is kept"
	)
	assert(core.Choose({ Rose = { Stacks = 2, Left = 400 } }, allowed, dice, eggs, options) == nil)
	assert(
		core.Choose({ Rose = { Stacks = 2, Left = 30 } }, allowed, dice, eggs, options) == "FieldDice",
		"almost over"
	)
	local wrong = { ["Dandelion Field"] = { Stacks = 4, Left = 400 } }
	assert(core.Choose(wrong, allowed, dice, eggs, options) == "FieldDice", "a boost in a blocked field is no use")

	local glitter = { Wanted = 2, Time = 90, Keep = 1, Required = false }
	assert(core.WantsGlitter(nil, 2, nil, glitter), "Glitter gives the first stack")
	assert(not core.WantsGlitter(nil, 1, nil, glitter), "the last one is kept")
	assert(not core.WantsGlitter(nil, 2, 904, glitter) and core.WantsGlitter(nil, 2, 905, glitter))
	assert(not core.WantsGlitter({ Stacks = 2, Left = 500 }, 9, nil, glitter), "enough stacks")
	assert(core.WantsGlitter({ Stacks = 4, Left = 20 }, 9, nil, glitter), "one more stack saves a boost that ends")
	glitter.Required = true
	assert(not core.WantsGlitter(nil, 9, nil, glitter), "only on top of a boost")
	options.Required = true
	assert(core.Choose({}, allowed, dice, eggs, options) == nil and core.Choose(wrong, allowed, dice, eggs, options))
	assert(core.Choose(wrong, allowed, {}, eggs, options) == nil)

	local may = core.Limit(3)
	assert(may(0) and may(1) and may(2) and not may(3) and not may(900) and may(901) and not may(901))
end
-- Stuck Recovery never blocks farming itself, whatever the task is called
do
	local source = fs.readFile("src/core/stall_core.luau")
	local core = source:match("const CORE[^{]*(%b{})")
	local names = {}
	for _, entry in fs.readDir("src/tasks/main") do
		for name in fs.readFile(`src/tasks/main/{entry}`):gmatch('Manager%.Add%(%s*"([%w_]+)"') do
			names[name] = true
		end
	end
	for name in core:gmatch("([%w_]+) = true") do
		assert(names[name], `{name} is protected but there is no such task`)
	end
	for name in source:match("const SLOW: [^=]*=%s*(%b{})"):gmatch("([%w_]+) = true") do
		assert(names[name], `{name} is slow but there is no such task`)
	end
end

-- Amulets that are better in some lines and worse in others
do
	local compare = load("amulets_core").Compare
	local gold = "Gold Ant Amulet"
	local red, blue = "\n+9% Red Pollen\n+1% Capacity", "\n+5% Red Pollen\n+3% Capacity"
	assert(compare(gold, red, gold, blue) == "ask", "nothing is preferred")
	assert(compare(gold, red, gold, blue, { ["Red Pollen"] = true }) == "new")
	assert(compare(gold, blue, gold, red, { ["Red Pollen"] = true }) == "old")
	assert(compare(gold, red, gold, blue, { ["Red Pollen"] = true, Capacity = true }) == "ask")
	assert(compare(gold, red, gold, blue, { ["Blue Pollen"] = true }) == "ask")
	local passive = blue .. "\n+Passive: Something"
	assert(compare(gold, red, gold, passive, { ["Red Pollen"] = true }) == "ask", "a passive is never given away")
end

-- Dapper Bear's shop
do
	local core = load("dapper_core")
	local function ticket(amount)
		return { { Category = "Eggs", Type = "Ticket", Amount = amount } }
	end
	local function beequip(name, amount, count)
		local file = { Category = "Beequip", File = { T = name } }
		return { Packs = { file }, Cost = ticket(amount), CycleCount = count or 0, CycleLimit = 1 }
	end
	local cache = {
		["Dapper Bundle 1"] = beequip("Thimble", 100, 1),
		["Dapper Bundle 2"] = beequip("Paperclip", 200),
		["Dapper Bundle 3"] = { Packs = { { Category = "Eggs", Type = "SoftWax" } }, Cost = ticket(5) },
		["Dapper Bundle 5"] = {
			Packs = { { Category = "Beequip", Type = "Candy Ring" } },
			Cost = { { Category = "Robux" } },
		},
	}
	local offers = core.Offers(cache)
	assert(#offers == 2 and offers[1].Beequip == "Paperclip" and offers[2].Beequip == "Candy Ring")
	local wanted = { Paperclip = true, Thimble = true, ["Candy Ring"] = true }
	local eggs = { Ticket = 650 }
	assert(core.Pick(offers, wanted, {}, 0, eggs, 450).Bundle == "Dapper Bundle 2")
	assert(core.Pick(offers, wanted, {}, 0, eggs, 451) == nil, "the tickets to keep are kept, and Robux is never spent")
	assert(core.Pick(offers, {}, {}, 0, eggs, 0) == nil, "nothing was chosen")
	assert(core.Pick(offers, wanted, { [offers[1].Key] = true }, 0, eggs, 0) == nil, "refused once")
	assert(not core.CanPay({}, 1e9, eggs, 0), "no price is no reason to buy")
end

-- Stickers that are too many
do
	local extra = load("stickers_core").Extra
	local function sticker(key, name, kind, placed)
		return { Key = key, Name = name, Kind = kind or "Sticker", Placed = placed == true }
	end
	local book = { sticker("a", "Dot"), sticker("b", "Dot", nil, true), sticker("c", "Dot"), sticker("d", "Bee") }
	assert(table.concat(extra(book, { Dot = true }, 1)) == "ac", "the placed one is the one to keep")
	assert(table.concat(extra(book, { Dot = true }, 2)) == "a")
	assert(#extra(book, { Dot = true }, 3) == 0 and #extra(book, {}, 0) == 0)
	assert(table.concat(extra(book, { Dot = true, Bee = true }, 0)) == "acd", "never a placed one")
	assert(
		#extra({ sticker("a", "Cub", "Skin"), sticker("b", "Pass", "Voucher") }, { Cub = true, Pass = true }, 0) == 0
	)
end

print("Leftover tests passed")

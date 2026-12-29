-- Run from the repo root with lune run tests/beesmas.luau
local fs = require("@lune/fs")
local luau = require("@lune/luau")

local function load(path)
	return luau.load(fs.readFile(path), { debugName = path })()
end

local function equal(actual, expected, what)
	assert(actual == expected, `{what}: expected {expected}, got {actual}`)
end

-- What combos are worth, and the picture of the hive
do
	local value = load("src/features/beesmas/combo_value.luau")
	local core = load("src/features/beesmas/combos_core.luau")
	local function look(color, now)
		return { Color = color, Field = "Pepper Patch", Bees = 50, Slots = 3, Now = now }
	end
	local function red_pollen(op, amount, params)
		return { HiveBonus = { { Type = "PollenBonus", Op = op, Value = amount, Params = params } } }
	end
	local red = { Color = "Red" }
	-- +15% on a sum that is already x6 is little, x1.15 is a lot
	local function now(kind)
		if kind == "PollenBonus" then
			return 12, 6
		elseif kind == "CriticalChance" then
			return 0.95, 0.95
		end
		return nil, nil
	end
	local multiplied = value.Score(red_pollen("Mul", 1.15, red), look("Red", now))
	local added = value.Score(red_pollen("Add", 0.15, red), look("Red", now))
	assert(math.abs(multiplied / added - 6) < 0.01, `x1.15 gives {multiplied}, +15% {added}`)
	equal(value.Grade(multiplied), "great", "x1.15 red pollen in a red hive")
	assert(value.Score(red_pollen("Mul", 1.15, red), look("Blue", now)) < multiplied / 10, "red pollen in a blue hive")
	equal(value.Score(red_pollen("Mul", 2, { Zone = "Rose Field" }), look("Red", now)), 0, "another field")
	assert(value.Score(red_pollen("Mul", 1.1, { Zone = "Pepper Patch" }), look("Red", now)) > 0.09)
	-- a chance stops at 100%
	local crit = { HiveBonus = { { Type = "CriticalChance", Op = "Add", Value = 0.2 } } }
	assert(value.Score(crit, look("Red", now)) < value.Score(crit, look("Red")) / 3, "crit above 100%")
	-- something bad stays bad
	assert(value.Score(red_pollen("Mul", 0.9, red), look("Red", now)) < 0)
	equal(value.Grade(-0.1), "bad", "a loss")
	-- one more stack of Red Boost, and bonuses that only some bees get
	local stack = { HiveBonus = { { Type = "MaxComboStacks", Op = "Add", Value = 1, Params = { Buff = "Red Boost" } } } }
	assert(value.Score(stack, look("Red")) > value.Score(stack, look("Blue")) * 5)
	local bees = { BeeBonus = { { Stat = "GatherAmount", Op = "Mul", Value = 1.5 } } }
	assert(value.Score(bees, look("Red")) < 0.02 and value.Score(bees, look("Red")) > 0.005)
	equal(value.Score({}, look("Red")), 0, "nothing known")

	local function plan(name, swaps, missing, low)
		return { Name = name, Swaps = table.create(swaps, 0), Missing = table.create(missing or 0, "x"), LowLevel = low or 0 }
	end
	local scores = { Blue = 0, Near = 0.02, Strong = 0.06, Later = 0.2 }
	local ordered = value.Order({ plan("Blue", 0), plan("Later", 1, 1), plan("Near", 1), plan("Strong", 4) }, function(name)
		return scores[name]
	end)
	local names = {}
	for i, entry in ordered do
		names[i] = entry.Name
	end
	equal(table.concat(names, " "), "Strong Near Later Blue", "order of suggestions")

	local tip = { Name = "Fury", Bees = { "Spicy", "Rage", "Spicy" }, Gifted = true, Gives = "" }
	equal(
		table.concat(value.TipMissing(tip, function(bee)
			return if bee == "Rage" then 0 else 1
		end), ", "),
		"Gifted Spicy, Gifted Rage",
		"missing bees"
	)

	-- the picture shows the hive after the swaps
	local function bee(name)
		return { Type = name, Level = 20, Gifted = false }
	end
	local key = core.Key
	local hive = { [key(1, 1)] = bee("Precise"), [key(1, 2)] = bee("Spicy"), [key(3, 3)] = bee("Rage") }
	local combo = { Name = "T", Level = 1, Slots = { { X = 1, Y = 1, Type = "Rage" }, { X = 1, Y = 2, Type = "Spicy" } } }
	local best = core.PlanCombo(hive, combo, {})
	equal(#best.Slots, 2, "slots of the plan")
	local cells = core.Picture(hive, best, function()
		return "Red"
	end, function(_, y)
		return y > 3
	end)
	local shown = {}
	for _, slot in best.Slots do
		local cell = cells[key(slot.X, slot.Y)]
		equal(cell.Mark, "Combo", "mark of the combo")
		table.insert(shown, (cell.Text:gsub("^%d+ ", "")))
	end
	table.sort(shown)
	equal(table.concat(shown, " "), "Rage Spicy", "bees in the combo after the swaps")
	equal(cells[key(5, 9)].Color, "Locked", "a slot that is not bought")
	equal(cells[key(5, 1)].Color, "Empty", "an empty slot")
	equal(core.Picture(hive, nil, function()
		return "Red"
	end, function()
		return false
	end)[key(3, 3)].Text, "Rage", "without a plan")

	for color, tips in load("src/utils/constants/combo_tips.luau") do
		assert(#tips <= 5, `{color} has more tips than lines`)
		for _, entry in tips do
			assert(#entry.Bees >= 3 and entry.Name ~= "" and entry.Gives ~= "")
		end
	end
end

-- Hive Combos
do
	local core = load("src/features/beesmas/combos_core.luau")
	local function bee(name, level, gifted, mutations)
		return { Type = name, Level = level or 1, Gifted = gifted == true, Mutations = mutations }
	end
	local key = core.Key

	--an even column sits half a slot higher, so a shape has different rows there
	local pair = { { X = 1, Y = 1 }, { X = 2, Y = 1 } }
	local moved = core.Place(pair, 2, 1)
	equal(moved[2].X, 3, "moved column")
	equal(moved[2].Y, 2, "moved row")
	equal(core.Place(pair, 5, 1), nil, "outside the columns")
	equal(core.Place(pair, 2, 10), nil, "outside the rows")

	local combo = {
		Name = "Test",
		Level = 5,
		Slots = { { X = 1, Y = 1, Type = "Bomber" }, { X = 1, Y = 2, Type = "Rage" } },
	}

	--already placed
	local hive = { [key(3, 4)] = bee("Bomber", 5), [key(3, 5)] = bee("Rage", 5) }
	local plan = core.PlanCombo(hive, combo, {})
	equal(#plan.Swaps, 0, "swaps when placed")
	equal(#plan.Missing, 0, "missing when placed")
	equal(core.Describe(plan), "Test: 0 swaps", "text when placed")

	--one swap is enough
	hive = { [key(3, 4)] = bee("Bomber", 5), [key(5, 9)] = bee("Rage", 5), [key(3, 5)] = bee("Basic", 9) }
	plan = core.PlanCombo(hive, combo, {})
	equal(#plan.Swaps, 1, "one swap")
	equal(core.Describe(plan), "Test: 1 swap", "text of one swap")

	--reversed pair: a single swap puts both right, and the plan must not count two
	hive = { [key(1, 1)] = bee("Rage", 5), [key(1, 2)] = bee("Bomber", 5) }
	plan = core.PlanCombo(hive, combo, {})
	equal(#plan.Missing, 0, "missing when reversed")
	equal(#plan.Swaps, 1, "swaps when reversed")

	--the bee that a swap pushes into place counts for the level too
	local pushed = { [key(1, 1)] = bee("Rage", 1), [key(1, 2)] = bee("Bomber", 5) }
	equal(core.PlanCombo(pushed, combo, {}).LowLevel, 1, "level of a bee moved by the other half of a swap")

	--slots of a running combo are never touched
	plan = core.PlanCombo(hive, combo, { [key(1, 1)] = true })
	equal(#plan.Missing, 1, "a busy bee does not count")

	--missing, gifted, mutation and level
	plan = core.PlanCombo({ [key(1, 1)] = bee("Bomber", 5) }, combo, {})
	equal(plan.Missing[1], "Rage Bee", "missing bee")
	local gifted = { Name = "G", Level = 1, Slots = { { X = 1, Y = 1, Type = "Rage", Gifted = true } } }
	equal(core.PlanCombo({ [key(1, 1)] = bee("Rage") }, gifted, {}).Missing[1], "Gifted Rage Bee", "gifted")
	local mutated = { Name = "M", Level = 1, Mutation = "Attack", Slots = { { X = 1, Y = 1, Type = "Rage" } } }
	equal(#core.PlanCombo({ [key(1, 1)] = bee("Rage") }, mutated, {}).Missing, 1, "without the mutation")
	equal(
		#core.PlanCombo({ [key(1, 1)] = bee("Rage", 1, false, { Attack = true }) }, mutated, {}).Missing,
		0,
		"mutation"
	)
	plan = core.PlanCombo({ [key(1, 1)] = bee("Bomber", 5), [key(1, 2)] = bee("Rage", 4) }, combo, {})
	equal(plan.LowLevel, 1, "low level")

	--applying the swaps of a plan always gives the combo
	local seed = 7
	local function roll(n)
		seed = (seed * 1103515245 + 12345) % 2147483648
		return seed // 65536 % n + 1
	end
	local names = { "Bomber", "Rage", "Basic", "Cool" }
	for _ = 1, 200 do
		local h = {}
		for x = 1, 5 do
			for y = 1, 10 do
				if roll(5) > 1 then
					h[key(x, y)] = bee(names[roll(4)], roll(10))
				end
			end
		end
		local slots = {}
		for i, s in { { 2, 3 }, { 2, 4 }, { 3, 4 }, { 1, 4 } } do
			slots[i] = { X = s[1], Y = s[2], Type = names[roll(4)] }
		end
		local c = { Name = "R", Level = 1, Slots = slots }
		local p = core.PlanCombo(h, c, {})
		if p and #p.Missing == 0 then
			for _, s in p.Swaps do
				local a, b = key(s.FromX, s.FromY), key(s.ToX, s.ToY)
				h[a], h[b] = h[b], h[a]
			end
			local done = core.PlanCombo(h, c, {})
			equal(#done.Swaps, 0, "swaps left after following the plan")
		end
	end

	--closest first, running combos left out
	hive = { [key(1, 1)] = bee("Bomber", 5), [key(1, 2)] = bee("Rage", 5) }
	local far = { Name = "Far", Level = 1, Slots = { { X = 1, Y = 1, Type = "Cool" } } }
	local plans = core.PlanAll(hive, { far, combo }, {}, {})
	equal(plans[1].Name, "Test", "closest first")
	equal(#core.PlanAll(hive, { far, combo }, {}, { Test = true }), 1, "running combo left out")
end

-- Runes
do
	local core = load("src/features/beesmas/runes_core.luau")
	local entry = { ID = 1, Shape = "x", LastUsed = 1000, Cooldown = 100 }
	equal(core.CooldownLeft(entry, 1040), 60, "cooldown left")
	equal(core.CooldownLeft(entry, 5000), 0, "cooldown over")
	equal(core.CooldownLeft({ ID = 1, Shape = "x" }, 5), 0, "never used")
	equal(core.CooldownLeft({ ID = 1, Shape = "x", LastUsed = 0, Cooldown = -1 }, 200), 43000, "bad cooldown")

	equal(core.GetStatus(entry, true, 1040), "Cooldown", "asleep")
	equal(core.GetStatus(entry, true, 2000), "Ready", "ready")
	equal(core.GetStatus(entry, false, 2000), "NoCombo", "no combo")
	equal(core.GetStatus({ ID = 1, Shape = "x", Busy = true }, true, 0), "Busy", "busy")
	equal(core.GetStatus({ ID = 1, Shape = "x", Closed = true }, true, 0), "Busy", "closed")

	local centers = { A = { X = 0, Z = 0 }, B = { X = 100, Z = 0 } }
	equal(core.NearestField(60, 0, centers, 160), "B", "nearest field")
	equal(core.NearestField(900, 0, centers, 160), nil, "too far")

	local woke = core.WakeWatch()
	equal(woke(1, 0), false, "ready when joining")
	equal(woke(1, 50), false, "asleep")
	equal(woke(1, 0), true, "woke up")
	equal(woke(1, 0), false, "told once")
end

-- Catalog
do
	local core = load("src/features/beesmas/catalog_core.luau")
	local offers = {
		{ ID = "a", Name = "A", Cost = { Snowflake = 100 }, Limit = 1, Bought = 1 },
		{ ID = "b", Name = "B", Cost = { Snowflake = 300, GingerbreadBear = 2 }, Limit = 5, Bought = 1 },
		{ ID = "c", Name = "C", Cost = { Snowflake = 50 }, Bought = 9 },
	}
	local all = { A = true, B = true, C = true }

	equal(core.Next(offers, all, { Snowflake = 300, GingerbreadBear = 2 }, {}).ID, "b", "sold out one skipped")
	equal(core.Next(offers, all, { Snowflake = 300, GingerbreadBear = 1 }, {}).ID, "c", "second currency short")
	equal(core.Next(offers, all, { Snowflake = 300, GingerbreadBear = 2 }, { Snowflake = 260 }), nil, "reserve kept")
	equal(core.Next(offers, {}, { Snowflake = 999 }, {}), nil, "nothing chosen")
	equal(core.Next(offers, all, {}, {}), nil, "no currency")
	equal(core.Shortage(offers[2], {}, {}).Snowflake, 300, "shortage")
	equal(core.Total(offers, all).Snowflake, 350, "total without the sold out one")
end

print("Beesmas tests passed")

-- Run from the repo root with lune run tests/beesmas.luau
local fs = require("@lune/fs")
local luau = require("@lune/luau")

local function load(path)
	return luau.load(fs.readFile(path), { debugName = path })()
end

local function equal(actual, expected, what)
	assert(actual == expected, `{what}: expected {expected}, got {actual}`)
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

-- Run from the repo root with lune run tests/rbc_plan.luau
-- Fields and order of a round of the Robo Bear Challenge, and which upgrade is kept for later.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local Plan = luau.load(fs.readFile("src/plus/rbc_plan.luau"))()
local function load_rbc()
	local source = fs.readFile("src/plus/rbc.luau"):gsub('const Types = require[^\n]*\n', "")
	return luau.load(source)()
end
local RBC = load_rbc()

local function place(name, color, x, z, quality)
	return { Name = name, Color = color, X = x, Y = 0, Z = z, Quality = quality or 1 }
end
local FIELDS = {
	place("Pepper", "Red", 1000, 0, 1),
	place("Rose", "Red", 100, 0, 0.9),
	place("Pine", "Blue", 0, 200, 1),
	place("Pumpkin", "White", -200, 0, 1),
}
local home = { X = 0, Y = 0, Z = 0 }

-- a little red is not worth the way to the best field, a lot is
assert(Plan.Best({ { Color = "Red", Seconds = 60 } }, FIELDS, home, home, 30) == "Rose")
assert(Plan.Best({ { Color = "Red", Seconds = 900 } }, FIELDS, home, home, 30) == "Pepper")
-- it stays where it is for the rest
assert(Plan.Best({ { Color = "Red", Seconds = 60 } }, FIELDS, FIELDS[1], home, 30, "Pepper") == "Pepper")
-- a field the quest names also counts for its color
do
	local both, seconds = Plan.Best({ { Field = "Rose", Seconds = 60 }, { Color = "Red", Seconds = 50 } }, FIELDS, home, home, 30)
	local _, alone = Plan.Best({ { Field = "Rose", Seconds = 60 } }, FIELDS, home, home, 30)
	assert(both == "Rose" and seconds == alone, "red is done on the way")
end
-- the order with the shortest way, back to Robo Bear at the end
do
	local first = Plan.Best({ { Field = "Pumpkin", Seconds = 30 }, { Field = "Pine", Seconds = 30 } }, FIELDS, FIELDS[3], home, 30, "Pine")
	assert(first == "Pine", "first what is here")
end
-- tokens come in while pollen is collected
do
	local _, seconds = Plan.Best({ { Field = "Rose", Seconds = 60 }, { Seconds = 40 } }, FIELDS, home, home, 30)
	local _, alone = Plan.Best({ { Field = "Rose", Seconds = 60 } }, FIELDS, home, home, 30)
	assert(seconds == alone)
	local field, only = Plan.Best({ { Seconds = 40 } }, FIELDS, home, home, 30)
	assert(field == nil and only == 40)
end
assert(Plan.Best({ { Field = "Locked", Seconds = 10 } }, FIELDS, home, home, 30) == nil)

-- three tasks of every color with many fields, often enough for a phone
do
	local many = {}
	for i = 1, 17 do
		many[i] = place(`F{i}`, ({ "Red", "Blue", "White" })[i % 3 + 1], i * 37 % 300, i * 91 % 400, 0.5 + i / 40)
	end
	local before = os.clock()
	for _ = 1, 50 do
		Plan.Best({ { Color = "Red", Seconds = 60 }, { Color = "Blue", Seconds = 60 }, { Color = "White", Seconds = 60 } }, many, home, home, 30)
	end
	local ms = (os.clock() - before) / 50 * 1000
	print(string.format("%.2f ms for the worst round", ms))
	--a busy computer takes longer
	assert(ms < 8)
end

-- what was farmed is known, the rest is guessed from it
do
	local rates = Plan.NewRates()
	assert(rates.Seconds("Red", 1e6, "Red") < rates.Seconds("Blue", 1e6, "Red"), "red is faster for a red hive")
	rates.Add("Red", 1e6, 20)
	assert(rates.Seconds("Red", 1e6, "Red") == 20)
	assert(rates.Seconds("Blue", 1e6, "Red") > 30)
	rates.Age()
	rates.Add("Red", 2e6, 10)
	assert(math.abs(rates.Rate("Red") - 2.5e6 / 20) < 1, "the last round counts more")
	rates.Clear()
	assert(rates.Rate("Red") == nil)
end

-- the quest that is done sooner wins, a rich one only while it is not much longer
do
	local config = { rbc_highest_cog = false, rbc_cog_max_round = 6, rbc_preset = "Red", rbc_cog_convert = false }
	local options = {
		{ Tasks = { { Type = "Collect Pollen", Color = "Red", Amount = 1 } }, Reward = 10, Takes = 60 },
		{ Tasks = { { Type = "Collect Pollen", Color = "Blue", Amount = 1 } }, Reward = 12, Takes = 140 },
		{ Tasks = { { Type = "Collect Pollen", Color = "Blue", Amount = 1 } }, Reward = 40, Takes = 290 },
	}
	local function choose(highest, list)
		config.rbc_highest_cog = highest
		return RBC.ChooseQuest(list, config, 3, function()
			return true
		end, function()
			return nil
		end, function(quest)
			return quest.Takes
		end)
	end
	assert(choose(false, options) == 1)
	options[1].Takes, options[2].Takes = 60, 70
	assert(choose(false, options) == 2)
	assert(choose(true, options) == 2, "a round that can be lost is not worth any Cogs")
end

-- an upgrade that is too expensive now and will not be after this round
do
	local upgrades = {
		Big = { MaxStacks = 3, BuffMods = { { Type = "PollenBonus", MinValue = 2, MaxValue = 4, Op = "Mul" } } },
		Small = { MaxStacks = 3, BuffMods = { { Type = "PollenBonus", MinValue = 1.05, MaxValue = 2, Op = "Mul" } } },
	}
	local config = { rbc_upgrades = true, rbc_cog_upgrades = true, rbc_homepage = false, rbc_preset = "Red" }
	local function lock(options, cogs, round)
		return RBC.ChooseLock(options, { Round = round or 3, ActiveUpgrades = {} }, cogs, config, upgrades, function()
			return 5
		end, function()
			return 0.1
		end)
	end
	assert(lock({ { "Small", 7 }, { "Big", 16 }, "None" }, 8) == 2)
	assert(lock({ { "Big", 16, true } }, 8) == nil, "it is locked already")
	assert(lock({ { "Big", 30 } }, 8) == nil, "the next round does not bring that much")
	assert(lock({ { "Small", 7 } }, 8) == nil, "that one can be bought")
	assert(lock({ { "Big", 16 } }, 8, 25) == nil, "there is no next round")
end
print("RBC plan tests passed")

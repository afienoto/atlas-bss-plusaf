-- Run from the repo root with lune run tests/plus.luau
-- Decisions of the auto combo, quest, mob and Robo Bear Challenge features.
local fs = require("@lune/fs")
local luau = require("@lune/luau")

local function load(path, modules)
	return luau.load(fs.readFile(path), {
		environment = {
			require = function(name)
				return modules and modules[name] or {}
			end,
		},
	})()
end

-- Quests: what counts in any field. The tags are from quests of the game.
do
	local extra = load("src/plus/quests_core.luau").Extra
	local field = load("src/plus/quests_core.luau").TokenField
	assert(extra("Collect Tokens", "Lob").Kind == "Lobs" and extra("Collect Tokens", "Lob").Names == nil)
	local bombs = extra("Collect Tokens", nil, { "Buzz Bomb Lob", "Red Bomb+ Lob" })
	assert(bombs.Kind == "Lobs" and table.concat(bombs.Names, ",") == "Buzz Bomb,Red Bomb+")
	assert(extra("Have Total", "LobBounces").Kind == "LobBounces")
	assert(extra("Have Total", "BubblegumGrenadeLobsCaught").Kind == "Lobs")
	assert(extra("Collect Tokens", "Honey").Kind == "Honey" and extra("Collect Tokens", "Leaves").Kind == "Leaves")
	assert(extra("Catch Falling Beesmas Lights").Kind == "Showers" and extra("Collect Flame Heat").Kind == "Flames")
	assert(extra("Have Total", { "RuneAnomalies", "BramblesDefeated" }).Names[1] == "Rose Field")
	assert(extra("Have Total", { "RuneAnomalies", "Activated" }).Kind == "Anomaly")
	assert(extra("Collect Tokens", "Red Boost").Names[1] == "Red Boost")
	assert(extra("Collect Tokens", "Red Ability").Kind == "Nothing" and extra("Make Honey").Kind == "Nothing")
	assert(extra("Have Total", { "Petals", "Caught", "Any" }) == nil, "petals have a task of their own")
	assert(extra("Collect Tokens", "In Rose Field") == nil and extra("Collect Tokens", "Planter In Rose Field") == nil)
	assert(extra("Defeat Snowbear").Option == "snowbear" and extra("Give Presents").Option == "presents_give")
	assert(extra("Collect Tokens", "Stick Bug").Option == "stick_bug" and extra("Have Total", "RBCRound5+Completions").Option == "rbc_enabled")
	assert(extra("Earn Badges") == nil and extra("Discover Hive Combos") == nil)
	assert(field("In Mushroom Field") == "Mushroom Field" and field("Lob") == nil and field({}) == nil)
end

-- Quests: one field for as many quests as possible
do
	local core = load("src/plus/quests_core.luau")
	local colors = { Clover = "White", ["Pine Tree"] = "Blue", Bamboo = "Blue", Rose = "Red" }
	local function color_of(field)
		return colors[field]
	end
	local function work(index, field, extra)
		local entry = { Index = index, Field = field, Score = 2, Amount = 100, Current = false }
		for key, value in extra or {} do
			entry[key] = value
		end
		return entry
	end

	local ranked = core.Rank({
		work(1, "Rose"),
		work(2, "Bamboo"),
		work(3, "Pine Tree", { Color = "Blue", Score = 1 }),
	}, color_of)
	assert(ranked[1].Field == "Bamboo" and #ranked[1].Matched == 2, "the field that helps two quests goes first")
	assert(ranked[1].Leader == 2 and #ranked == 3)

	ranked = core.Rank({ work(1, "Rose", { Current = true }), work(2, "Bamboo"), work(3, "Bamboo") }, color_of)
	assert(ranked[1].Field == "Rose", "one extra quest is not worth leaving the current field")

	ranked = core.Rank({ work(1, "Rose", { Current = true }), work(2, "Clover", { Score = 20 }) }, color_of)
	assert(ranked[1].Field == "Clover", "duped tokens do not wait")

	ranked = core.Rank({ work(1, "Rose", { Tool = "Scythe" }), work(2, "Rose") }, color_of)
	assert(#ranked == 2, "a tool quest is a place of its own")
	assert(ranked[1].Tool == "Scythe" and #ranked[1].Matched == 2, "the tool collects for both")
	assert(#core.Rank({}, color_of) == 0)
	assert(core.Left({ 0.5, 5.2, 10 }) == 5 and core.Left(nil) == 0 and core.Left({ 1, 12, 10 }) == 0)
end

-- Quest items
do
	local core = load("src/plus/quest_items_core.luau")
	local items = {
		Snowflake = { Usable = true, UseCooldown = 3 },
		JellyBeans = { Usable = true, UseCooldown = 30 },
		MagicBean = { Usable = true },
		Treat = {},
	}
	local function info(item)
		return items[item]
	end
	local function never()
		return nil
	end
	local eggs = { Snowflake = 2, JellyBeans = 1, MagicBean = 5, Treat = 40 }

	assert(core.Next({ { Type = "Items", Item = "MagicBean", Left = 1 } }, eggs, info, never, true) == nil)
	assert(
		core.Next({ { Type = "Mob" }, { Type = "Items", Item = "Unknown", Left = 1 } }, eggs, info, never, true) == nil
	)
	assert(core.Next({ { Type = "Items", Item = "Snowflake", Left = 0 } }, eggs, info, never, true) == nil)

	local quests = {
		{ Type = "Items", Item = "Snowflake", Left = 9 },
		{ Type = "Share", Left = 9 },
		{ Type = "Feed", Item = "Treat", Left = 100 },
	}
	assert(core.Next(quests, eggs, info, never, true).Item == "Snowflake")
	local use = core.Next(quests, eggs, info, function(item)
		return if item == "Snowflake" then 2 else nil
	end, true)
	assert(use.Kind == "use" and use.Item == "JellyBeans", "the next item while one is on cooldown")
	use = core.Next(quests, eggs, info, function()
		return 2
	end, true)
	assert(use.Kind == "feed" and use.Amount == 40, "never more treats than there are")
	assert(core.Next(quests, eggs, info, function()
		return 2
	end, false) == nil)

	local bees = {
		{ X = 1, Y = 1, Level = 9, Mutated = false },
		{ X = 2, Y = 1, Level = 4, Mutated = true },
		{ X = 3, Y = 1, Level = 5, Mutated = false },
	}
	assert(core.PickBee(bees, false).X == 2)
	assert(core.PickBee(bees, true).X == 3, "a mutation is not put at risk")
	assert(core.PickBee({}, true) == nil)
end

-- Combos: what may be built
do
	local core = load("src/plus/beesmas/combos_core.luau")
	local function plan(name, swaps, missing, low)
		return {
			Name = name,
			Swaps = table.create(swaps, {}),
			Missing = table.create(missing or 0, "x"),
			LowLevel = low or 0,
		}
	end
	local plans = { plan("Missing", 1, 1), plan("Low", 1, 0, 2), plan("A", 2), plan("B", 4), plan("Done", 0) }
	assert(core.Choose(plans, 5, {}, {}).Name == "A")
	assert(core.Choose(plans, 5, {}, { B = true }).Name == "B", "a combo for a rune goes first")
	assert(core.Choose(plans, 3, {}, { B = true }).Name == "A", "not more swaps than there are")
	assert(core.Choose(plans, 5, { B = true }, {}).Name == "B")
	assert(core.Choose(plans, 1, {}, {}) == nil)
	assert(core.Choose(plans, 5, {}, {}, function(entry)
		return entry.Name ~= "A"
	end).Name == "B", "the next plan when the game does not allow the first")

	local groups = { { [core.Key(1, 1)] = true, [core.Key(2, 1)] = true } }
	assert(core.Share(groups, { [core.Key(1, 1)] = true }, 2, 1) == 1)
	assert(core.Share(groups, {}, 2, 1) == 0.5 and core.Share(groups, {}, 5, 5) == 0)
end

-- Robo Bear Challenge
do
	local core = load("src/plus/rbc.luau")
	local colors = { Rose = "Red", Pepper = "Red", Clover = "White", Cactus = "Red" }
	local options = {
		available = function(field)
			return field ~= "Pepper"
		end,
		best = function(color)
			return if color == "Red" then "Cactus" else "Clover"
		end,
		monster = function()
			return "Clover"
		end,
		color = function(field)
			return colors[field]
		end,
		current = nil,
	}
	local quest = { Tasks = { { Type = "Collect Pollen", Color = "Red" }, { Type = "Collect Pollen", Zone = "Rose" } } }
	assert(core.ChooseField(quest, {}, "Red", options) == "Rose", "red pollen counts in Rose as well")
	assert(core.ChooseField(quest, { [2] = { 1 } }, "Red", options) == "Cactus")
	assert(
		core.ChooseField({ Tasks = { { Type = "Collect Pollen", Zone = "Pepper" } } }, {}, "Red", options) == "Cactus"
	)
	quest = { Tasks = { { Type = "Collect Pollen", Zone = "Clover" }, { Type = "Collect Pollen", Zone = "Rose" } } }
	assert(core.ChooseField(quest, {}, "Red", options) == "Clover")
	options.current = "Rose"
	assert(core.ChooseField(quest, {}, "Red", options) == "Rose", "no walking between equal fields")
	assert(core.ChooseField({ Tasks = {} }, {}, "Red", options) == "Cactus")

	local bees = { { Lvl = 10 }, { Lvl = 12 }, { Lvl = 9 } }
	local function get_bee(option)
		return bees[option[1]], ({ "White", "White", "Red" })[option[1]]
	end
	local picks = { { 1, 1 }, { 2, 1 }, { 3, 1 } }
	assert(core.ChooseBee(picks, "Red", get_bee) == 3)
	assert(core.ChooseBee(picks, "Red", get_bee, function(option)
		return if option[1] == 1 then 1 else 0
	end) == 3, "color stays more important than a combo")
	assert(core.ChooseBee(picks, "Blue", get_bee, function(option)
		return if option[1] == 1 then 1 else 0
	end) == 1, "a combo decides between bees of equal color")

	-- what the player chose comes first, a Digital Bee even before that
	local types = { "Tabby", "Basic", "Spicy" }
	local wishes = { Tabby = 9 }
	local function get_typed(option)
		return { Type = types[option[1]], Lvl = bees[option[1]].Lvl }, ({ "White", "White", "Red" })[option[1]]
	end
	local function wish(name)
		return wishes[name] or core.AUTOMATIC
	end
	assert(core.ChooseBee(picks, "Red", get_typed, nil, wish) == 1, "the chosen bee beats the right color")
	wishes = { Spicy = 0 }
	assert(core.ChooseBee(picks, "Red", get_typed, nil, wish) == 2, "0 is the last choice")
	wishes = { Tabby = 0, Basic = 0, Spicy = 0 }
	assert(core.ChooseBee(picks, "Red", get_typed, nil, wish) == 3, "one has to be taken anyway")
	types[2] = "Digital"
	assert(select(2, core.ChooseBee(picks, "Red", get_typed, nil, wish)) == true)

	-- Upgrades
	local function pollen(value, params, max)
		return { Type = "PollenBonus", Op = "Mul", MinValue = value, MaxValue = max, Params = params }
	end
	local function zones(...)
		local mods = {}
		for _, zone in { ... } do
			table.insert(mods, pollen(1.3, { Zone = zone }))
		end
		return { MaxStacks = 10, BuffMods = mods }
	end
	local upgrades = {
		Plain = { MaxStacks = 100, BuffMods = { pollen(1.05, nil, 6) } },
		RedColor = { MaxStacks = 10, BuffMods = { pollen(1.25, { Color = "Red" }, 4) } },
		RedTag = {
			MaxStacks = 1,
			BuffMods = { { Type = "PollenBonus", Op = "Mul", Value = 1.25, Params = { Tag = "Red" } } },
		},
		BlueTag = {
			MaxStacks = 1,
			BuffMods = { { Type = "PollenBonus", Op = "Mul", Value = 1.25, Params = { Tag = "Blue" } } },
		},
		Start = zones("Sunflower", "Dandelion", "Mushroom", "Blue Flower"),
		Late = zones("Pepper", "Coconut", "Stump", "Mountain"),
		NoCrits = {
			MaxStacks = 1,
			BuffMods = {
				{ Type = "PollenBonus", Op = "Mul", Value = 2 },
				{ Type = "CriticalChance", Op = "Mul", Value = 0 },
			},
		},
		Income = { MaxStacks = 3, BuffMods = { { Type = "CogsPerRound", Op = "Add", MinValue = 2, MaxValue = 6 } } },
	}
	local function zone_share(zone)
		return if zone == "Pepper" then 0.5 else 0.04
	end
	local function worth(name, level, preset, round)
		return core.UpgradeWorth(upgrades[name], level or 0, preset or "Red", round or 10, zone_share)
	end
	local function near(a, b)
		return math.abs(a - b) < 0.001
	end
	assert(near(worth("RedColor"), 0.25) and near(worth("RedTag"), 0.25), "a color can be a tag")
	assert(near(worth("BlueTag"), 0) and near(worth("BlueTag", 0, "Blue"), 0.25), "the wrong color is worth nothing")
	assert(worth("Start") < worth("Plain"), "four fields one is rarely in are not four bonuses")
	assert(worth("Late") > worth("Plain"), "the own field counts")
	assert(near(worth("Plain", 1), 1.1 / 1.05 - 1), "the next level is worth what it adds")
	assert(worth("NoCrits") < 0 and worth("NoCrits", 0, "Blue") > 0, "red hives need their critical hits")
	assert(worth("Income", 0, "Red", 2) > worth("Income", 0, "Red", 20), "Cogs are worth more early")

	local config = { rbc_upgrades = true, rbc_preset = "Red", rbc_homepage_min = 1 }
	local offered = { { "Plain", 7 }, { "RedColor", 7 }, { "BlueTag", 15 }, "None", { "NoCrits", 12 } }
	local function buy(cogs, active)
		return core.ChooseUpgrade(
			offered,
			{ Round = 10, ActiveUpgrades = active },
			cogs,
			config,
			upgrades,
			wish,
			zone_share
		)
	end
	wishes = {}
	assert(buy(50) == 2 and buy(6) == nil)
	assert(buy(50, { { "RedColor", 10 } }) == 1, "one with every level is not for sale")
	wishes = { NoCrits = 8 }
	assert(buy(50) == 5, "bought because the player wants it, although it looks bad")
	assert(buy(11) == 2, "too expensive")
	wishes = { RedColor = 0 }
	assert(buy(50) == 1, "0 is never bought")
	wishes = { RedColor = 1 }
	assert(buy(50) == 1, "less than 5 comes after the others")
	wishes = { NoCrits = 8 }
	config.rbc_upgrades = false
	assert(buy(50) == nil, "nothing without the switch")
	config.rbc_cog_upgrades = true
	table.insert(offered, { "Income", 6 })
	assert(buy(50) == 6)
end

-- The lists of upgrades and bees: every option once
do
	for _, path in { "src/plus/constants/rbc_upgrades.luau", "src/plus/constants/bees.luau" } do
		local list = load(path)
		local seen, count = {}, 0
		for _, group in list.Groups do
			for _, name in group.Names do
				local id = list.Id(name)
				assert(not seen[id] and id:match("^rbc_%l+_[%w_]+$"), `{name}: {id}`)
				seen[id] = true
				count += 1
			end
		end
		assert(count == (if path:find("bees", 1, true) then 45 else 73), `{path} has {count}`)
	end
end

-- Field boosts
do
	local core = load("src/plus/boosts_core.luau")
	local function boost(field, stacks, left)
		return { Mods = { { Src = `{field} Boost`, Combo = stacks, Start = 0, Dur = left } } }
	end
	local bonus = { ["Zone:Rose,"] = boost("Rose", 2, 500), ["Zone:Cactus,"] = boost("Cactus", 4, 20) }
	assert(core.Strongest(bonus, 0, { "Rose", "Cactus" }) == "Rose", "an ending boost does not count")
	assert(core.Strongest(bonus, 0, { "Clover" }) == nil)
	-- a full bag is noticed sooner in a star, where every second counts
	for _, case in { { false, 6 }, { true, 2.5 } } do
		local blocked, noticed = core.BagWatch(), nil
		for step = 0, 40 do
			local now = step * 0.5
			if blocked(math.min(90 + now * 10, 130), 100, now, case[1]) then
				noticed = noticed or now
			end
		end
		assert(noticed and math.abs(noticed - 4 - case[2]) < 0.6, `a full bag was noticed after {noticed} s`)
	end
end

print("Plus feature tests passed")

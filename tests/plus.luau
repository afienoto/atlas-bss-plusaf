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

-- Quests: one field for as many quests as possible
do
	local core = load("src/features/quests_core.luau")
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
	local core = load("src/features/quest_items_core.luau")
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

-- Mobs
do
	local core = load("src/features/mobs_core.luau")
	local function left_of(name)
		return ({ ["Spider Cave"] = 0, ["Rhino Bush"] = 12, ["Rhino Cave 1"] = 50 })[name]
	end
	for _, timer in core.Timers(left_of) do
		if timer.Id == "spider" then
			assert(timer.Ready == 1 and timer.Total == 1 and timer.Next == nil)
		elseif timer.Id == "beetle" then
			assert(timer.Ready == 0 and timer.Total == 2 and timer.Next == 12 and timer.Field)
		else
			assert(timer.Total == 0)
		end
	end
end

-- Combos: what may be built
do
	local core = load("src/features/beesmas/combos_core.luau")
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
	local core = load("src/features/rbc.luau")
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
end

-- Field boosts
do
	local core = load("src/features/boosts_core.luau")
	local function boost(field, stacks, left)
		return { Mods = { { Src = `{field} Boost`, Combo = stacks, Start = 0, Dur = left } } }
	end
	local bonus = { ["Zone:Rose,"] = boost("Rose", 2, 500), ["Zone:Cactus,"] = boost("Cactus", 4, 20) }
	assert(core.Strongest(bonus, 0, { "Rose", "Cactus" }) == "Rose", "an ending boost does not count")
	assert(core.Strongest(bonus, 0, { "Clover" }) == nil)
end

print("Plus feature tests passed")

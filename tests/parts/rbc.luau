-- The server side of a made up Robo Bear Challenge, for tests/world.luau. It sends the events of the game in the
-- order of its menus: a quest, two bees, upgrades, the round, and Robo Bear has to be asked for the next one.
-- Amounts are seconds of farming at the start, and grow with the rounds like in the game. Upgrades make it faster.
local ROUND_SECONDS = 300
local LAST_ROUND = 25
local GROWTH = tonumber(require("@lune/process").env.WORLD_GROWTH) or 1.3

-- a few of the game, with its numbers
local UPGRADES = {
	Iterate = { Rarity = "Common", MaxStacks = 100, BuffMods = { { Type = "PollenBonus", MinValue = 1.05, MaxValue = 6, Op = "Mul" } } },
	Botnet = {
		Rarity = "Common",
		MaxStacks = 1,
		BuffMods = {
			{ Type = "PollenBonus", Value = 0.25, Op = "Add", Params = { Tag = "Bee Gather" } },
			{ Type = "CogsPerRound", Value = 1, Op = "Add" },
		},
	},
	["Overfit: Red"] = {
		Rarity = "Common",
		MaxStacks = 10,
		BuffMods = {
			{ Type = "PollenBonus", MinValue = 1.25, MaxValue = 4, Op = "Mul", Params = { Color = "Red" } },
			{ Type = "ContainerSpaceMultiplier", MinValue = 0.9, MaxValue = 0.5, Op = "Mul" },
		},
	},
	["Overfit: Blue"] = {
		Rarity = "Common",
		MaxStacks = 10,
		BuffMods = { { Type = "PollenBonus", MinValue = 1.25, MaxValue = 4, Op = "Mul", Params = { Color = "Blue" } } },
	},
	["Overfit: White"] = {
		Rarity = "Common",
		MaxStacks = 10,
		BuffMods = { { Type = "PollenBonus", MinValue = 1.25, MaxValue = 4, Op = "Mul", Params = { Color = "White" } } },
	},
	Monetize = { Rarity = "Rare", MaxStacks = 3, BuffMods = { { Type = "CogsPerRound", Value = 2, Op = "Add" } } },
	["Big Red"] = {
		Rarity = "Legendary",
		MaxStacks = 5,
		BuffMods = { { Type = "PollenBonus", MinValue = 1.8, MaxValue = 9, Op = "Mul", Params = { Color = "Red" } } },
	},
	["Big All"] = { Rarity = "Epic", MaxStacks = 5, BuffMods = { { Type = "PollenBonus", MinValue = 1.4, MaxValue = 4, Op = "Mul" } } },
}
local COST = { Common = { 6, 8 }, Rare = { 9, 11 }, Epic = { 12, 14 }, Legendary = { 15, 18 } }
local CHANCE = { Common = 70, Rare = 40, Epic = 17, Legendary = 5 }
local NAMES = {}
for name in UPGRADES do
	table.insert(NAMES, name)
end
table.sort(NAMES)
local BEES = { "Precise", "Fire", "Rage", "Spicy", "Bubble", "Basic", "Honey", "Vector", "Brave", "Cool" }
local BEE_COLORS = { Precise = "Red", Fire = "Red", Rage = "Red", Spicy = "Red", Bubble = "Blue", Cool = "Blue" }

return function(game)
	local cache, now, roll, fire, prompt = game.cache, game.now, game.roll, game.fire, game.prompt
	local colors = game.colors
	local fields = {}
	for name in colors do
		table.insert(fields, name)
	end
	table.sort(fields)

	local log = { ActiveChallenge = nil }
	cache.RoboChallenges = log
	local done = {
		Challenges = 0,
		Rounds = 0,
		Best = 0,
		Menu = 0,
		Walk = 0,
		RoundSum = 0,
		Locks = 0,
		Kept = 0,
		Gold = 0,
		Quests = {},
	}
	local later: { { At: number, Run: () -> () } } = {}
	local started, menu, waiting_since, bees_left, golds
	local monsters: { [string]: { Field: string, Left: number } } = {}

	local function after(seconds, run)
		table.insert(later, { At = now() + seconds, Run = run })
	end
	local function level_of(challenge, name)
		for _, entry in challenge.ActiveUpgrades do
			if entry[1] == name then
				return entry[2], entry
			end
		end
		return 0, nil
	end
	--- The fields of the first gates have small flowers. Made up, and worse than the script believes
	local POOR = {
		["Mushroom Field"] = 0.35, ["Strawberry Field"] = 0.55, ["Rose Field"] = 0.8,
		["Blue Flower Field"] = 0.35, ["Bamboo Field"] = 0.55, ["Stump Field"] = 0.8,
		["Sunflower Field"] = 0.35, ["Dandelion Field"] = 0.35, ["Spider Field"] = 0.5, ["Pineapple Patch"] = 0.7,
		["Pumpkin Patch"] = 0.8,
	}
	--- How much faster pollen of a color comes with the upgrades and bees
	local function bonus(challenge, color)
		local result = 1
		for _, entry in challenge.ActiveUpgrades do
			local upgrade = UPGRADES[entry[1]]
			for _, mod in upgrade.BuffMods do
				if mod.Type == "PollenBonus" and (not mod.Params or mod.Params.Color == color) then
					result *= mod.MinValue + (mod.MaxValue - mod.MinValue) / math.max(upgrade.MaxStacks - 1, 1) * (entry[2] - 1)
				end
			end
		end
		return result * (1 + 0.05 * (challenge.RedBees or 0))
	end

	local function new_task(round)
		local amount = (35 + roll(0, 20)) * GROWTH ^ (round - 1)
		local kind = roll(0, 1)
		if kind < 0.45 then
			local names = { "Red", "Blue", "White" }
			return { Type = "Collect Pollen", Color = names[math.floor(roll(1, 3.99))], Amount = amount }
		elseif kind < 0.7 then
			return { Type = "Collect Pollen", Zone = fields[math.floor(roll(1, #fields + 0.99))], Amount = amount * 0.7 }
		elseif kind < 0.82 then
			return { Type = "Collect Tokens", Amount = math.floor(25 + 2 * round) }
		elseif kind < 0.9 then
			return { Type = "Convert Pollen", Amount = 3e5 }
		elseif kind < 0.95 then
			return { Type = "Defeat Monsters", MonsterType = "Cogmower", Amount = 1 + round // 10 }
		end
		return { Type = "Defeat Monsters", MonsterType = "Mechsquito", Amount = 2 + round // 5 }
	end
	local function quest_menu()
		local challenge = log.ActiveChallenge
		local options = {}
		for i = 1, 2 do
			local tasks = {}
			for j = 1, math.floor(roll(1, 3.5)) do
				tasks[j] = new_task(challenge.Round)
				tasks[j].Done = 0
			end
			options[i] = { Tasks = tasks, Reward = math.floor(8 + #tasks * 2 + challenge.Round / 3) }
		end
		menu, challenge.Options = "quest", options
		prompt(true)
		fire("RoboBearQuestSelect", options, 3)
	end
	local function bee_menu()
		local options = {}
		for i = 1, 4 do
			options[i] = { math.floor(roll(1, 10.99)), math.floor(roll(1, 5.99)) }
		end
		menu, log.ActiveChallenge.Options = "bee", options
		fire("RoboBearBeeSelect", options, 0, 0)
	end
	local function upgrade_menu(keep)
		local challenge = log.ActiveChallenge
		local options = {}
		for i = 1, 4 do
			local old = challenge.Shop and challenge.Shop[i]
			if type(old) == "table" and (old[3] or keep) then
				done.Kept += if old[3] and not keep then 1 else 0
				options[i] = old
				continue
			elseif keep then
				options[i] = old or "None"
				continue
			end
			local sum = 0
			for _, name in NAMES do
				sum += CHANCE[UPGRADES[name].Rarity]
			end
			local at = roll(0, sum)
			for _, name in NAMES do
				at -= CHANCE[UPGRADES[name].Rarity]
				if at <= 0 then
					local cost = COST[UPGRADES[name].Rarity]
					options[i] = { name, math.floor(roll(cost[1], cost[2] + 0.99)), false }
					break
				end
			end
			options[i] = options[i] or { "Iterate", 6, false }
		end
		menu, challenge.Shop, challenge.Options = "upgrade", options, options
		fire("RoboBearUpgradeSelect", options)
	end
	local function start_round()
		local challenge = log.ActiveChallenge
		menu = nil
		started = now()
		challenge.RoundState = "Active"
		table.clear(monsters)
		for _, task in challenge.ActiveQuest.Tasks do
			if task.MonsterType == "Cogmower" then
				monsters.Cogmower = { Field = fields[math.floor(roll(1, #fields + 0.99))], Left = 12 }
			end
			local what = task.Type .. (if task.Zone then " in a field" elseif task.Color then ` {task.Color}` else "")
			done.Quests[what] = (done.Quests[what] or 0) + 1
		end
		if golds[challenge.Round] then
			monsters["Gold Cogmower"] = { Field = fields[math.floor(roll(1, #fields + 0.99))], Left = 15 }
		end
		prompt(false)
		fire("RoboBearRoundStart", log, now())
	end
	local function finished(challenge)
		for _, task in challenge.ActiveQuest.Tasks do
			if task.Done < task.Amount then
				return false
			end
		end
		return true
	end
	local function lose()
		local challenge = log.ActiveChallenge
		challenge.RoundState = "Lost"
		done.Best = math.max(done.Best, challenge.Round - 1)
		started, menu = nil, "end"
		prompt(true)
		fire("RoboBearChallengeEnd", log, {})
	end

	local calls = {}
	function calls.RoboBearQuestSelect(index)
		local challenge = log.ActiveChallenge
		assert(menu == "quest" and challenge.Options[index], "a quest was chosen outside of its menu")
		challenge.ActiveQuest = challenge.Options[index]
		menu, bees_left = "wait", 2
		after(0.4, bee_menu)
	end
	function calls.RoboBearBeeSelect(index)
		local challenge = log.ActiveChallenge
		assert(menu == "bee" and challenge.Options[index], "a bee was chosen outside of its menu")
		local option = challenge.Options[index]
		challenge.ActiveBees[option[1]] = challenge.ActiveBees[option[1]] or {}
		challenge.ActiveBees[option[1]][option[2]] = true
		if BEE_COLORS[BEES[(option[1] * 7 + option[2]) % #BEES + 1]] == "Red" then
			challenge.RedBees += 1
		end
		bees_left -= 1
		menu = "wait"
		after(0.4, if bees_left > 0 then bee_menu else upgrade_menu)
	end
	function calls.RoboBearUpgradeSelect(index)
		local challenge = log.ActiveChallenge
		assert(menu == "upgrade", "an upgrade was bought outside of its menu")
		local option = challenge.Shop[index]
		assert(type(option) == "table" and option[2] <= (cache.Eggs.Cog or 0), "an upgrade that can't be bought")
		cache.Eggs.Cog -= option[2]
		local level, entry = level_of(challenge, option[1])
		if entry then
			entry[2] = level + 1
		else
			table.insert(challenge.ActiveUpgrades, { option[1], 1 })
		end
		challenge.Shop[index] = "None"
		menu = "wait"
		after(0.3, function()
			upgrade_menu(true)
		end)
	end
	function calls.RoboBearUpgradeLock(index, on)
		local option = log.ActiveChallenge.Shop[index]
		assert(menu == "upgrade" and type(option) == "table", "nothing to lock there")
		option[3] = on
		done.Locks += if on then 1 else 0
	end
	function calls.RoboBearReroll()
		local challenge = log.ActiveChallenge
		assert(menu == "quest" or menu == "bee" or menu == "upgrade", "a reroll without a menu")
		if menu == "quest" then
			challenge.QuestRerolls += 1
			after(0.3, quest_menu)
		else
			local key = if menu == "bee" then "RoundBeeRerolls" else "RoundUpgradeRerolls"
			local base = 4 + 8 * (challenge.Round - 1) / 24
			cache.Eggs.Cog -= math.floor(base + base * 0.5 * challenge[key] + 0.5)
			assert(cache.Eggs.Cog >= 0, "a reroll that can't be paid")
			challenge[key] += 1
			if menu == "upgrade" then
				for i, option in challenge.Shop do
					challenge.Shop[i] = if type(option) == "table" and option[3] then option else nil
				end
			end
			after(0.3, if menu == "bee" then bee_menu else upgrade_menu)
		end
		menu = "wait"
	end
	function calls.RoboBearRoundStart()
		assert(menu == "upgrade", "a round was started outside of its menu")
		menu = "wait"
		after(0.5, start_round)
	end
	function calls.RoboBearRoundEnd(quit)
		local challenge = log.ActiveChallenge
		if not started or challenge.RoundState ~= "Active" then
			return
		elseif quit or not finished(challenge) then
			lose()
			return
		end
		local took = now() - started
		done.Rounds += 1
		done.RoundSum += took
		done.Best = math.max(done.Best, challenge.Round)
		local extra = 0
		for _, entry in challenge.ActiveUpgrades do
			for _, mod in UPGRADES[entry[1]].BuffMods do
				extra += if mod.Type == "CogsPerRound" then mod.Value * entry[2] else 0
			end
		end
		cache.Eggs.Cog += challenge.ActiveQuest.Reward + extra + math.floor((ROUND_SECONDS - took) / 60)
		challenge.RoundState, started, waiting_since = "Complete", nil, now()
		fire("RoboBearRoundEnd", log, {})
		if challenge.Round >= LAST_ROUND then
			lose()
		end
	end
	function calls.RoboBearClaimRewards()
		assert(menu == "end", "rewards without an end")
		menu, log.ActiveChallenge = nil, nil
		cache.Eggs.Cog = 0
		prompt(false)
	end

	local self = { Calls = calls, Done = done, Upgrades = UPGRADES }
	--- What Robo Bear offers, the wrong ones behind it
	function self.Options()
		local challenge = log.ActiveChallenge
		if not challenge and (cache.Eggs.RoboPass or 0) <= 0 then
			return { "Cancel" }
		end
		return {
			if challenge
				then `Start Round {challenge.Round + 1} of Robo Bear's Challenge.`
				else "Spend 1 Robo Pass to start Robo Bear's Challenge.",
			"Explain the rules.",
			"Cancel",
		}
	end
	--- The player talks to Robo Bear
	function self.Talk()
		local challenge = log.ActiveChallenge
		if menu or started then
			return
		end
		if not challenge then
			if (cache.Eggs.RoboPass or 0) <= 0 then
				return
			end
			cache.Eggs.RoboPass -= 1
			cache.Eggs.Cog = 10
			done.Challenges += 1
			golds = {}
			while #fields > 0 and (golds.Count or 0) < 3 do
				local round = math.floor(roll(1, 15.99))
				golds.Count = (golds.Count or 0) + if golds[round] then 0 else 1
				golds[round] = true
			end
			log.ActiveChallenge = {
				Round = 1,
				RoundState = "Complete",
				QuestRerolls = 0,
				RoundBeeRerolls = 0,
				RoundUpgradeRerolls = 0,
				ActiveUpgrades = {},
				ActiveBees = { [1] = { [1] = true, [2] = true, [3] = true } },
				RedBees = 2,
			}
		else
			done.Walk += now() - (waiting_since or now())
			challenge.Round += 1
			challenge.RoundBeeRerolls, challenge.RoundUpgradeRerolls = 0, 0
		end
		menu = "wait"
		--they say something first
		after(1.5, quest_menu)
	end
	function self.Monster(name)
		local monster = monsters[name]
		return if monster then monster.Field else nil
	end
	function self.Bee(_, x, y)
		return { Type = BEES[(x * 7 + y) % #BEES + 1], Lvl = 21 }
	end
	function self.Color(name)
		return BEE_COLORS[name]
	end
	function self.Progress(tasks)
		local result = {}
		for i, task in tasks do
			result[i] = { math.min((task.Done or 0) / task.Amount, 1), task.Done or 0, task.Amount }
		end
		return result
	end
	--- `field` is where the player farms, `tokens` and `converted` what came in since the last call
	function self.Step(passed, field, tokens, converted)
		for i = #later, 1, -1 do
			if later[i].At <= now() then
				table.remove(later, i).Run()
			end
		end
		done.Menu += if menu then passed else 0
		local challenge = log.ActiveChallenge
		if not challenge or not started then
			return
		end
		for _, task in challenge.ActiveQuest.Tasks do
			if task.Type == "Collect Pollen" and field then
				if task.Zone == field or not task.Zone and colors[field] == task.Color then
					--a quest for one field asks for what that field has
					local rich = if task.Zone then 1 else POOR[field] or 1
					task.Done += passed * bonus(challenge, colors[field]) * rich
				end
			elseif task.Type == "Collect Tokens" then
				task.Done += tokens
			elseif task.Type == "Convert Pollen" then
				task.Done += converted
			elseif task.MonsterType == "Mechsquito" then
				--they come to the player
				task.Done += passed / 20
			end
		end
		for name, monster in monsters do
			if monster.Field ~= field then
				continue
			end
			monster.Left -= passed
			if monster.Left > 0 then
				continue
			end
			if name == "Gold Cogmower" then
				monsters[name] = nil
				cache.Eggs.Cog += 10
				done.Gold += 1
				continue
			end
			monster.Field, monster.Left = fields[math.floor(roll(1, #fields + 0.99))], 12
			for _, task in challenge.ActiveQuest.Tasks do
				task.Done += if task.MonsterType == name then 1 else 0
			end
		end
		if now() - started > ROUND_SECONDS then
			lose()
		end
	end
	return self
end

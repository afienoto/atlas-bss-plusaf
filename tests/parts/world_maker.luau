-- The hive of a player and the server that changes it, for the Hive Maker in tests/world.luau with WORLD_MAKER:
-- "auto" the switch, "press" the button. Rules and odds are from the game files: how Auto-Jelly reads its settings,
-- where it stops, 45 studs from the hive, and that a jelly takes what is gifted or mutated. How fast the server rolls
-- is made up.
local process = require("@lune/process")

local NAMES = {
	Common = "Basic",
	Rare = "Bomber Rascal Bumble Cool Brave Hasty Rad Looker Stubborn",
	Epic = "Shocked Demo Bubble Rage Frosty Exhausted Bucko Riley Honey Fire Commander",
	Legendary = "Baby Diamond Lion Shy Demon Ninja Music Carpenter",
	Event = "Bear Photon Tabby Gummy Cobalt Crimson Puppy Vicious Festive Windy Digital",
	Mythic = "Tadpole Vector Spicy Fuzzy Buoyant Precise",
}
local RANKS = { Common = 1, Rare = 2, Epic = 3, Legendary = 4, Mythic = 5 }
local RATES = { Common = 0, Rare = 0.69996, Epic = 0.27, Legendary = 0.03, Mythic = 0.00004, Event = 0 }
local REDS = "Precise Spicy Carpenter Rad Fire Demon Demo Rage Riley Shy Bear Crimson"
local ROLLS_A_SECOND, HEARS_AFTER = 20, 0.3
local PROTECTED = "a bee that has to stay was changed: %s to %s"

return function(w)
	local game, cache, body, wait = w.game, w.cache, w.body, w.game.env.task.wait
	local how = process.env.WORLD_MAKER
	local maker = { On = how ~= nil, Used = 0, Changed = 0, Calls = 0, Problems = {}, Cancels = 0 }
	if not how then
		return maker
	end
	local RARITY, POOLS, TYPES = {}, {}, {}
	for rarity, names in NAMES do
		POOLS[rarity] = names:split(" ")
		for _, name in POOLS[rarity] do
			RARITY[name] = rarity
			TYPES[name] = { Rarity = rarity, ColorType = if REDS:find(name, 1, true) then "Red" else "White" }
		end
	end
	TYPES.Photon.TicketCost = 500
	local function problem(text, ...)
		maker.Problems[text:format(...)] = true
	end

	-- ten bees that may go, and every kind that may not
	local START = "Precise Precise Spicy Spicy Vector Vector Carpenter Rad Bear Crimson "
		.. "Shy! Lion! Bomber! Cool* Hasty* Brave+ Demo+ Precise Spicy Vector "
		.. "Bomber Bumble Cool Frosty Ninja Honey Looker Bubble Exhausted Rascal "
	local list = START:split(" ")
	local hive, before = {}, {}
	for x = 1, 5 do
		hive[`x{x}`] = {}
	end
	for i = 0, 29 do
		local text = list[i + 1]
		local name = text:match("%a+")
		local bee = {
			Type = name,
			Lvl = 12 + i % 8,
			Traits = if text:find("!", 1, true) then { "Gifted" } else {},
			Mutas = if text:find("*", 1, true) then { Attack = 1 } else {},
			Equips = if text:find("+", 1, true) then { { T = "Thimble" } } else nil,
		}
		local stays = text ~= name or RARITY[name] == "Mythic" or RARITY[name] == "Event"
		hive[`x{i % 5 + 1}`][`y{i // 5 + 1}`] = bee
		before[i] = { Name = name, Lvl = bee.Lvl, Stays = stays }
	end
	cache.Honeycomb, cache.UnlockedCells = hive, 30
	cache.Eggs.RoyalJelly, cache.Eggs.PhotonBeeJelly, cache.Eggs.StarTreat = 4000, 1, 3
	cache.Eggs.Bitterberry, cache.Eggs.Neonberry = 1200, 2
	-- nine beequips, four places. Three are worn: a good one, a bad one and one that guides put on another bee
	local KINDS = {
		Good = { DisplayName = "Good", EquipLimit = 2 },
		Bad = { DisplayName = "Bad" },
		Single = { DisplayName = "Single", EquipLimit = 1 },
	}
	local function beequip(id, kind, value)
		return { IDs = { 1, id, 3, 4 }, T = kind, S = id, Value = value }
	end
	local own = { Case = {}, CaseSize = 4, Storage = {}, StorageSize = 10, Inbox = {}, Permanents = {} }
	for id, entry in { { "Good", 0.02, 1 }, { "Bad", -0.01, 2 }, { "Single", 0.01, 3 } } do
		local bee = hive[`x{entry[3]}`].y1
		bee.Equips = { beequip(id, entry[1], entry[2]) }
		own.Case[id] = { IDs = { 1, id, 3, 4 }, BX = entry[3], BY = 1 }
	end
	for id, entry in { { "Good", 0.03 }, { "Good", 0.04 }, { "Single", 0.05 }, { "Bad", -0.02 }, { "Good", 0.005 }, { "Bad", 0.002 } } do
		own.Storage[id] = beequip(id + 3, entry[1], entry[2])
	end
	cache.Beequips = own
	--settings of the player that would never stop
	local MINE = { RollToGifted = true, RollToMythic = true, RollToBeeType = false }
	for name, value in MINE do
		cache.Settings[name] = value
	end
	local settings = table.clone(MINE)

	-- what the script sees of the game's modules
	local function understood(from)
		local types, set, highest = {}, {}, 0
		for name in tostring(from.RollToBeeType or ""):gmatch("%a+") do
			if RARITY[name] then
				table.insert(types, name)
				set[name] = true
				highest = math.max(highest, RANKS[RARITY[name]])
			end
		end
		local rarities = if from.RollToRarity then { from.RollToRarity } else {}
		if from.RollToMythic or from.RollToLegendary then
			table.insert(rarities, "Mythic")
		end
		return {
			BeeTypes = types,
			BeeTypeSet = set,
			Rarities = rarities,
			Gifted = from.RollToGifted == true,
			Mutation = from.RollToMutation == true,
			Highest = highest,
			StopForHigher = from.RollToBeeTypeIgnoreHigher ~= true,
			StopRank = RANKS[from.RollToBeeTypeStopRarity or ""] or highest + 1,
		}
	end
	local function stops(now, name, rarity)
		local rank = RANKS[rarity] or 0
		if now.Highest > 0 and now.StopForHigher and rank > now.Highest and rank >= now.StopRank then
			return "Always"
		elseif now.BeeTypeSet[name] or table.find(now.Rarities, rarity) then
			return if now.Gifted or now.Mutation then "WithTraits" else "Always"
		end
		return nil
	end
	local tools = game.world.Parent or game.env.game
	tools = game.env.game.ReplicatedStorage.AutoJellyTools
	rawset(tools, "JoinBeeTypes", function(types)
		return table.concat(types, ",")
	end)
	rawset(tools, "IsValidBeeTypesValue", function(value)
		for name in value:gmatch("[^,]+") do
			if not RARITY[name] or RARITY[name] == "Event" or RARITY[name] == "Common" then
				return false
			end
		end
		return value ~= ""
	end)
	rawset(tools, "GetSettings", function(data)
		return understood(data.Settings)
	end)
	rawset(tools, "GetTargetableRarity", function(name)
		return RARITY[name]
	end)
	rawset(tools, "StopsFor", stops)
	local folder = game.env.game.ReplicatedStorage
	rawset(folder.Beequips.BeequipFile, "FromData", function(file)
		return file
	end)
	rawset(folder.Beequips.BeequipFile, "GenerateModifiers", function(file)
		return {}, { { Type = "PollenBonus", Op = "Mul", Value = 1 + file.Value } }, {}
	end)
	rawset(folder.Beequips.BeequipTypes, "Get", function(name)
		return KINDS[name]
	end)
	rawset(folder.Beequips.BeequipTypes, "CheckReqs", function(_, bee)
		return bee.Lvl >= 12
	end)
	rawset(folder.BeeStats.BeeStatMods, "GetTypes", function()
		return {}
	end)
	rawset(folder.StatModifiers, "Description", function(bonus)
		return `+{math.floor((bonus.Value - 1) * 100 + 0.5)}% Pollen`
	end)
	local GROUPS = { Attack = 1.25, Movespeed = 0.1, Energy = 1, ["Convert Rate"] = 1.5, ["Gather Amount"] = 1.5, ["Ability Rate"] = 0.1 }
	local function def(name)
		return { Group = name, BaseChance = GROUPS[name] }
	end
	rawset(folder.BeeStats.BeeMutations, "GetMutationDef", def)
	rawset(folder.BeeStats.BeeMutations, "GetMutationTypes", function()
		local all = {}
		for name in GROUPS do
			all[name] = def(name)
		end
		return all
	end)
	rawset(w.Api, "BeeTypes", {
		Get = function(_, name)
			return TYPES[name]
		end,
		GetAllTypes = function()
			return TYPES
		end,
	})

	-- the server
	local function answer(ok)
		--the client gets a copy
		local copy = {}
		for column, rows in hive do
			copy[column] = table.clone(rows)
		end
		return cache.Eggs.RoyalJelly, ok, copy, {}, {}
	end
	local cancelled = false
	local function jelly()
		local luck = w.roll(0, 1)
		for _, rarity in { "Mythic", "Legendary", "Epic", "Rare" } do
			luck -= RATES[rarity]
			if luck < 0 then
				return POOLS[rarity][math.min(math.floor(w.roll(1, #POOLS[rarity] + 1)), #POOLS[rarity])]
			end
		end
		return "Rad"
	end
	local stock = cache.Eggs.RoyalJelly
	local feed
	local function construct(x, y, item, _amount, until_what)
		maker.Calls += 1
		wait(0.15)
		local spawn = w.Spawn()
		if item == "Neonberry" or item == "Bitterberry" then
			return feed(x, y, item, _amount, until_what)
		end
		if math.sqrt((body.X - spawn.X) ^ 2 + (body.Z - spawn.Z) ^ 2) > 45 then
			problem("an item was used away from the hive")
			return stock, false
		elseif w.Boosting() then
			problem("a bee was changed while Boost Mode runs")
		end
		local bee = hive[`x{x}`][`y{y}`]
		local was = before[(y - 1) * 5 + x - 1]
		if item == "StarTreat" then
			cache.Eggs.StarTreat -= 1
			maker.Treats = (maker.Treats or 0) + 1
			bee.Traits = { "Gifted" }
			return cache.Eggs.StarTreat, true, select(3, answer(true))
		end
		if was.Stays or was.Done then
			problem(PROTECTED, bee.Type, item)
		end
		local function become(name)
			hive[`x{x}`][`y{y}`] = { Type = name, Lvl = bee.Lvl, Traits = {}, Mutas = {} }
		end
		if item == "PhotonBeeJelly" then
			maker.Own = true
			was.Done = true
			become("Photon")
			return 1, true, select(3, answer(true))
		elseif item ~= "RoyalJelly" then
			problem("nobody has a %s", item)
			return 0, false
		end
		local now = understood(settings)
		local automatic = #now.BeeTypes > 0 or #now.Rarities > 0 or now.Gifted or now.Mutation
		cancelled = false
		local rolls = 0
		repeat
			rolls += 1
			stock -= 1
			maker.Used += 1
			local name = jelly()
			become(name)
			if stops(now, name, RARITY[name]) == "Always" then
				maker.Changed += 1
				was.Done = true
				break
			end
			if rolls % 2 == 0 then
				game.fire("AutoJellyProgress", rolls, "RoyalJelly")
				wait(2 / ROLLS_A_SECOND)
			end
		until not automatic or cancelled or stock <= 0
		maker.Most = math.max(maker.Most or 0, rolls)
		game.fire("AutoJellyProgress", nil)
		cache.Eggs.RoyalJelly = stock
		return stock, true, select(3, answer(true))
	end
	-- beequips: what may be moved where, like BeequipCaseEntry and the menus of the game
	local function entry_of(ids)
		for index, entry in own.Case do
			if entry.IDs[2] == ids[2] then
				return entry, index
			end
		end
		return nil
	end
	local function take_off(entry)
		local bee = hive[`x{entry.BX}`][`y{entry.BY}`]
		entry.File = bee.Equips[1]
		bee.Equips, entry.BX, entry.BY = nil, nil, nil
	end
	local function beequip_event(action, data)
		wait(0.1)
		maker.Moves = (maker.Moves or 0) + 1
		local entry, index = entry_of(data.BeequipIDs)
		if action == "MoveToCase" then
			for at, file in own.Storage do
				if file.IDs[2] == data.BeequipIDs[2] and #own.Case < own.CaseSize then
					table.remove(own.Storage, at)
					table.insert(own.Case, { IDs = file.IDs, File = file })
					return true
				end
			end
			problem("a beequip did not get into the case")
			return false
		elseif not entry then
			problem("%s for a beequip that is not in the case", action)
			return false
		elseif action == "Unequip" and entry.BX then
			take_off(entry)
		elseif action == "Store" and entry.File and #own.Storage < own.StorageSize then
			table.remove(own.Case, index)
			table.insert(own.Storage, entry.File)
		elseif action == "Equip" and entry.File then
			local bee = hive[`x{data.X}`][`y{data.Y}`]
			local same = 0
			for _, other in own.Case do
				local worn = other.BX and hive[`x{other.BX}`][`y{other.BY}`].Equips[1]
				same += if worn and worn.T == entry.File.T then 1 else 0
			end
			if bee.Equips or same >= (KINDS[entry.File.T].EquipLimit or math.huge) then
				problem("a beequip that may not be worn there")
				return false, "no"
			end
			bee.Equips, entry.BX, entry.BY, entry.File = { entry.File }, data.X, data.Y, nil
		else
			problem("%s is not possible", action)
			return false
		end
		return true
	end
	local function copy_of(value)
		if type(value) ~= "table" then
			return value
		end
		local copy = {}
		for key, part in value do
			copy[key] = copy_of(part)
		end
		return copy
	end
	local function worn_now()
		local list = {}
		for _, entry in own.Case do
			if entry.BX then
				table.insert(list, `{entry.IDs[2]}@{entry.BX}{entry.BY}`)
			end
		end
		table.sort(list)
		return table.concat(list, " ")
	end
	local worn_first = worn_now()

	-- mutations: one in a hundred on a radioactive bee, the kind by its share
	local berries, neons = cache.Eggs.Bitterberry, cache.Eggs.Neonberry
	function feed(x, y, item, amount, until_what)
		local bee = hive[`x{x}`][`y{y}`]
		if item == "Neonberry" then
			neons -= 1
			bee.Radiation = 1
			cache.Eggs.Neonberry = neons
			return neons, true, select(3, answer(true))
		elseif until_what ~= "Mutation" or amount > berries then
			problem("%d Bitterberries were fed without a limit", amount)
			return berries, false
		end
		for _ = 1, amount do
			berries -= 1
			maker.Berries = (maker.Berries or 0) + 1
			if w.roll(0, 1) < (if bee.Radiation then 0.01 else 0.001) then
				local luck = w.roll(0, 5.45)
				for name, chance in GROUPS do
					luck -= chance
					if luck <= 0 then
						bee.Mutas, maker.Mutated = { [name] = 1 }, `{bee.Type} {name}`
						break
					end
				end
				break
			end
		end
		cache.Eggs.Bitterberry = berries
		return berries, true, select(3, answer(true))
	end
	local old = w.Remotes.Event
	w.Remotes.Event = setmetatable({}, {
		__index = function(_, name)
			if name == "ConstructHiveCellFromEgg" then
				return construct
			elseif name == "PlayerSettingsEvent" then
				return function(id, value)
					wait(0.05)
					settings[id] = value
				end
			elseif name == "BeequipEvent" then
				return beequip_event
			elseif name == "RetrievePlayerStat" then
				return function(path)
					wait(0.05)
					return copy_of(if path == "Beequips" then own elseif path == "Honeycomb" then hive else nil)
				end
			elseif name == "GetBondToLevel" then
				return function(x, y)
					wait(0.05)
					local hot = hive[`x{x}`][`y{y}`].Radiation ~= nil
					return 1000, 1, { Rate = if hot then 0.01 else 0.001, Radioactive = hot }
				end
			elseif name == "AutoJellyCancel" then
				return function()
					maker.Cancels += 1
					wait(HEARS_AFTER)
					cancelled = true
				end
			end
			return old[name]
		end,
	})

	w.Config.State.maker_layout = false
	if how == "auto" then
		w.Config.Set("maker_auto", true)
	end
	-- the buttons, one after the other: bees, beequips, one mutation, and the beequips back
	local PRESSES = {
		{ At = 60, Id = "maker_start" },
		{ At = 200, Id = "bq_start" },
		{ At = 280, Id = "mutate_start" },
		{ At = 330, Id = "bq_undo" },
	}
	if how == "press" then
		w.Config.Set("bq_keep", false)
		w.Config.Set("mutate_most", 1000)
		w.Config.Set("hive_goal", "Red Meta")
	else
		w.Config.Set("bq_auto", true)
	end
	function maker.Step(time)
		local first = PRESSES[1]
		if how == "press" and first and time > first.At then
			table.remove(PRESSES, 1)
			if first.Id == "bq_undo" then
				maker.Worn = worn_now()
			end
			w.Config.RunAction(first.Id)
		end
	end

	function maker.Text()
		local now = {}
		for i = 0, 29 do
			local bee, was = hive[`x{i % 5 + 1}`][`y{i // 5 + 1}`], before[i]
			if bee.Type ~= was.Name then
				table.insert(now, `{was.Name} to {bee.Type}`)
			end
		end
		table.sort(now)
		return `hive maker: {#now} bees are others now for {maker.Used} Royal Jellies, {maker.Most or 0} for one at most, `
			.. `{maker.Cancels} times stopped. {table.concat(now, ", ")}. Beequips: {worn_first} to {maker.Worn or worn_now()} `
			.. `in {maker.Moves or 0} moves. {maker.Mutated or "no mutation"} after {maker.Berries or 0} Bitterberries`
	end
	function maker.Check(expect)
		local state = w.Config.State
		for text in maker.Problems do
			expect(false, text)
		end
		for i = 0, 29 do
			local bee = hive[`x{i % 5 + 1}`][`y{i // 5 + 1}`]
			expect(bee.Lvl == before[i].Lvl, "a level was lost")
		end
		expect(maker.Own, "the Photon Bee Jelly was not used")
		expect(
			maker.Changed >= (if how == "press" then state.maker_bees - 1 else 7),
			`only {maker.Changed} bees were changed`
		)
		if how == "press" then
			--two berries or more are for the mutation
			local changes = maker.Changed + if maker.Own then 1 else 0
			expect(changes <= state.maker_bees, `{changes} changes for one press, {state.maker_bees} are allowed`)
			--the two best Good ones and the best Single one, the Bad ones are worth nothing
			local kept = {}
			for id in (maker.Worn or ""):gmatch("(%d+)@") do
				table.insert(kept, id)
			end
			table.sort(kept)
			expect(table.concat(kept, " ") == "4 5 6 9", `wears {table.concat(kept, " ")} instead of 4 5 6 9`)
			expect(worn_now() == worn_first, `the beequips from before did not come back: {worn_now()}`)
			expect(maker.Mutated ~= nil and neons == 1, "no bee was mutated")
			expect(maker.Berries <= 1000 and berries >= state.mutate_keep, `{maker.Berries} Bitterberries`)
		else
			--only the free place is filled
			expect(worn_now():find(worn_first:sub(1, 4), 1, true) and maker.Moves == 2, `{maker.Moves or 0} moves, {worn_now()}`)
			expect(maker.Berries == nil, "Bitterberries were used without a button")
		end
		expect(stock >= state.maker_keep_jelly, `{stock} Royal Jellies are left, {state.maker_keep_jelly} are kept`)
		expect((maker.Most or 0) <= state.maker_most_jelly * 1.05 + 12, `{maker.Most} Royal Jellies for one bee`)
		local treats = maker.Treats or 0
		expect(treats <= 3 and (treats > 0) == state.maker_treats, `{treats} Star Treats`)
		for name, value in MINE do
			expect(settings[name] == value and cache.Settings[name] == value, `the setting {name} did not come back`)
		end
		expect(settings.RollToBeeTypeStopRarity == false, "a setting of Auto-Jelly stayed")
	end
	return maker
end

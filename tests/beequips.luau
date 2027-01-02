-- Run from the repo root with lune run tests/beequips.luau
-- Which beequips are worn on which bees, against every other way, and the steps in a case like the one of the game.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local Core = luau.load(fs.readFile("src/plus/beequips_core.luau"), { debugName = "beequips_core" })()

local function roll(from, to)
	return math.floor(math.random() * (to - from + 1)) + from
end

--- The case and the storage of a player with the rules of BeequipCaseEntry and Beequips in the game files
local function server(items, case_size, storage_size, fits)
	local place, on = {}, {}
	local function count(where)
		local sum = 0
		for _, item in items do
			sum += if place[item.Key] == where then 1 else 0
		end
		return sum
	end
	for _, item in items do
		place[item.Key], on[item.Key] = item.Place, item.On
	end
	return {
		Place = place,
		On = on,
		Do = function(step)
			local key = step.Item.Key
			if step.Do == "Unequip" then
				assert(on[key], "nobody wears it")
				on[key] = nil
			elseif step.Do == "Store" then
				assert(place[key] == "Case" and not on[key], "it is not in the case, or worn")
				assert(count("Storage") < storage_size, "the storage is full")
				place[key] = "Storage"
			elseif step.Do == "MoveToCase" then
				assert(place[key] == "Storage" and count("Case") < case_size, "no room in the case")
				place[key] = "Case"
			else
				assert(place[key] == "Case" and not on[key], "only what is in the case can be worn")
				assert(fits(step.Item, step.On), "this bee can't wear it")
				local same = 0
				for _, item in items do
					assert(on[item.Key] ~= step.On, "the bee wears one already")
					same += if item.Type == step.Item.Type and on[item.Key] then 1 else 0
				end
				assert(same < (step.Item.Limit or math.huge), "too many of this kind")
				on[key] = step.On
			end
		end,
	}
end

local function worth(plan)
	local sum = 0
	for _, entry in plan.Wear do
		sum += entry.Item.Score
	end
	return sum
end

-- small cases, compared with every way there is
local best_sum, our_sum, full = 0, 0, 0
for game = 1, 400 do
	local bees = { 101, 201, 301, 401 }
	local allowed, items = {}, {}
	local case_size, storage_size = roll(1, 4), roll(3, 6)
	local in_case, in_storage = 0, 0
	for i = 1, roll(2, 6) do
		local key = `{game}.{i}`
		allowed[key] = {}
		for _, bee in bees do
			allowed[key][bee] = if math.random() < 0.5 then math.random() else nil
		end
		local item = { Key = key, Type = `Kind {roll(1, 3)}`, Place = "Storage", Score = math.random() - 0.1, Limit = nil }
		item.Limit = if item.Type == "Kind 1" then 1 else nil
		if in_case < case_size and math.random() < 0.5 then
			item.Place = "Case"
			in_case += 1
		else
			in_storage += 1
		end
		items[i] = item
	end
	storage_size = math.max(storage_size, in_storage)
	local function fits(item, bee)
		return allowed[item.Key][bee]
	end
	-- some are worn already
	local used, kinds = {}, {}
	for _, item in items do
		for _, bee in bees do
			local free = (kinds[item.Type] or 0) < (item.Limit or math.huge)
			if item.Place == "Case" and not item.On and not used[bee] and fits(item, bee) and free and math.random() < 0.6 then
				item.On, used[bee] = bee, true
				kinds[item.Type] = (kinds[item.Type] or 0) + 1
			end
		end
	end
	local function search(i, left, taken, of_kind)
		if i > #items or left == 0 then
			return 0
		end
		local best = search(i + 1, left, taken, of_kind)
		local item = items[i]
		if item.Score > 0 and (of_kind[item.Type] or 0) < (item.Limit or math.huge) then
			of_kind[item.Type] = (of_kind[item.Type] or 0) + 1
			for _, bee in bees do
				if not taken[bee] and fits(item, bee) then
					taken[bee] = true
					best = math.max(best, item.Score + search(i + 1, left - 1, taken, of_kind))
					taken[bee] = nil
				end
			end
			of_kind[item.Type] -= 1
		end
		return best
	end
	local plan = Core.Choose(items, case_size, bees, fits, false)
	best_sum += search(1, case_size, {}, {})
	our_sum += worth(plan)

	for _, keep in { false, true } do
		plan = Core.Choose(items, case_size, bees, fits, keep)
		local steps, reason = Core.Steps(plan.Wear, items, case_size, storage_size - in_storage)
		if not steps then
			assert(reason:find("storage is full", 1, true), reason)
			full += 1
			continue
		end
		local game_server = server(items, case_size, storage_size, fits)
		for _, step in steps do
			game_server.Do(step)
		end
		local worn = 0
		for _, on in game_server.On do
			worn += 1
		end
		assert(worn == #plan.Wear, "something else is worn")
		for _, entry in plan.Wear do
			assert(game_server.On[entry.Item.Key] == entry.On, "it is on another bee")
		end
		if keep then
			for _, item in items do
				assert(item.On == nil or game_server.On[item.Key] == item.On, "a worn one was moved")
			end
		end
		-- nothing to do a second time
		local after = {}
		for i, item in items do
			local copy = table.clone(item)
			copy.Place, copy.On = game_server.Place[item.Key], game_server.On[item.Key]
			after[i] = copy
		end
		local again = Core.Choose(after, case_size, bees, fits, keep)
		local more = Core.Steps(again.Wear, after, case_size, 9)
		assert(#more == 0 or Core.Worth(again) == false, `{#more} more steps after it was done`)
	end
end
print(string.format("400 cases: %.1f%% of the best there is, %d without room", our_sum / best_sum * 100, full))
assert(our_sum / best_sum > 0.97)

-- what a beequip is worth
local OPS = { AbilityPollen = "Mul", GatherMul = "Mul" }
local function op_of(stat)
	return OPS[stat] or "Add"
end
local function score(color, mods, abilities)
	return Core.OwnScore(mods, abilities or {}, color, 50, op_of)
end
assert(score("Red", {}, { "Honey Mark" }) > score("Red", {}, { "Red Bomb" }) * 3)
assert(score("Red", {}, { "Blue Boost" }) < 0.002 and score("Blue", {}, { "Blue Boost" }) > 0.01)
assert(math.abs(score("Red", { { Stat = "AbilityPollen", Value = 1.1 } }) - 0.1 * 0.5 / 50) < 1e-9)
assert(score("Red", { { Stat = "ConvertAdd", Value = -100 } }) < 0)
print("Beequip tests passed")

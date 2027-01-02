-- Run from the repo root with lune run tests/errands.luau
-- When errands may lead away from the field, and which tasks wait for that.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local Core = luau.load(fs.readFile("src/plus/errands_core.luau"))()

local STAY, QUESTS = 900, 300
local state = Core.New()
local function look(now, urgent, hold)
	return Core.Look(state, now, STAY, QUESTS, urgent == true, hold == true)
end

-- it starts in the field, the first trip comes after three minutes, and a trip ends with quests
assert(look(820) == false and Core.Left(state, 820, STAY) == 180 and look(999) == false)
assert(state.Trips == 0 and select(2, look(1000)) == "Trip" and Core.Left(state, 1000, STAY) == nil)
assert(state.Trips == 1)
assert(look(1200) == true, "a trip goes on until everything is done")
assert(Core.Passed(state, 1200, STAY) and state.Phase == "Quests")
assert(not Core.Passed(state, 1201, STAY), "that happens once")
assert(look(1300) == false, "no toys between two quests")
assert(Core.Home(state, 1350, STAY) and state.Phase == "Home" and not Core.Home(state, 1351, STAY))
assert(look(1400) == false and Core.Left(state, 1400, STAY) == 850)
assert(look(1350 + 899) == false)
local allowed, began = look(1350 + 901, false, true)
assert(allowed == false and began == nil, "a star shines, it can wait a bit")
allowed, began = look(1350 + 901)
assert(allowed == true and began == "Trip")

-- quests that never end
Core.Passed(state, 3000, STAY)
allowed, began = look(3299)
assert(allowed == false and began == nil and state.Phase == "Quests")
allowed, began = look(3300)
assert(allowed == false and began == "Home" and Core.Left(state, 3300, STAY) == STAY)

-- a field booster does not wait for the end, but it does not follow the last trip either
assert(look(3300 + 60, true) == false)
allowed, began = look(3300 + 121, true)
assert(allowed == true and began == "Trip")
-- something fails again and again
assert(look(3421 + 599) == true)
allowed, began = look(3421 + 600)
assert(allowed == false and began == nil and state.Phase == "Quests", "quests still get their time")
assert(select(2, look(4021 + QUESTS)) == "Home")
-- a star that never seems to end holds it for two minutes at most
assert(look(4321 + STAY + 119, false, true) == false and look(4321 + STAY + 120, false, true) == true)

-- the player wants it now, or does not want to wait at all
Core.Home(state, 5400, STAY)
Core.Go(state, 5500)
assert(look(5500) == true and state.Phase == "Trip")
state = Core.New()
state.Phase = "Home"
assert(Core.Look(state, 10, 0, QUESTS, false, true) == true and not Core.Passed(state, 11, 0))
assert(not Core.Home(state, 11, 0) and Core.Left(state, 11, 0) == nil)

-- The main loop sees the end of the errands at one task, so every task that waits for a trip has to come before it
do
	local order = luau.load(fs.readFile("src/tasks/order.luau"))().main
	local place = {}
	for i, name in order do
		place[name] = i
	end
	local after = fs.readFile("src/tasks/init.luau"):match('AFTER_ERRANDS = "([%w_]+)"')
	local waiting = 0
	for _, folder in { "src/tasks/main", "src/plus/tasks/main" } do
		for _, file in fs.readDir(folder) do
			local name = file:gsub("%.luau$", "")
			if fs.readFile(`{folder}/{file}`):find('"Passive", "Stay"', 1, true) then
				waiting += 1
				assert(place[name] > place.errands, `{name} is asked before the errands task`)
				assert(place[name] < place[after], `{name} comes after {after}`)
			end
		end
	end
	assert(waiting >= 10, waiting)
end
print("Errands tests passed")

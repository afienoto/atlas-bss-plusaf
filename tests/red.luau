-- Run from the repo root with lune run tests/red.luau
-- The way through Precise targets against every possible order and against always taking the nearest,
-- and the place to stand in flames against a fine grid.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local Core = luau.load(fs.readFile("src/features/red_core.luau"))()

local seed = 7
local function roll(limit)
	seed = (seed * 1103515245 + 12345) % 2147483648
	return (seed // 65536 % 10000) / 10000 * limit
end

local SPEED, REACH, LATENCY = 34, 2, 0.15

-- activated targets, complete groups and time of an order; stops at the first one that comes too late
local function follow(order, by_id, group_size)
	local x, z, time, caught, complete = 0, 0, 0, 0, 0
	local left = table.clone(group_size)
	for _, id in order do
		local target = by_id[id]
		local walk = math.max(math.sqrt((target.X - x) ^ 2 + (target.Z - z) ^ 2) - REACH, 0) / SPEED
		if time + walk + LATENCY > target.Left then
			break
		end
		time += walk
		x, z = target.X, target.Z
		caught += 1
		left[target.Group] -= 1
		if left[target.Group] == 0 then
			complete += 1
		end
	end
	return caught + complete * 2, complete
end

local function permutations(list, visit, from)
	from = from or 1
	if from > #list then
		visit(list)
		return
	end
	for i = from, #list do
		list[from], list[i] = list[i], list[from]
		permutations(list, visit, from + 1)
		list[from], list[i] = list[i], list[from]
	end
end

local ours, nearest, rounds = 0, 0, 400
for round = 1, rounds do
	local targets, by_id, size, ids = {}, {}, {}, {}
	for group = 1, if round % 4 == 0 then 2 else 1 do
		size[group] = 3
		for _ = 1, 3 do
			local target =
				{ ID = #targets + 1, Group = group, X = roll(60) - 30, Z = roll(60) - 30, Left = 1.2 + roll(1.3) }
			table.insert(targets, target)
			table.insert(ids, target.ID)
			by_id[target.ID] = target
		end
	end

	local route = Core.Route(0, 0, SPEED, targets, size)
	local value, complete = follow(route, by_id, size)
	if #targets == 3 or round % 40 == 0 then
		local best = 0
		permutations(ids, function(order)
			best = math.max(best, (follow(order, by_id, size)))
		end)
		assert(value == best, `round {round}: {value} instead of {best}`)
	end
	ours += complete

	-- the way it was: always the nearest that can still be reached
	local x, z, time, done, order = 0, 0, 0, {}, {}
	while true do
		local pick, pick_distance
		for _, target in targets do
			local distance = math.sqrt((target.X - x) ^ 2 + (target.Z - z) ^ 2)
			if not done[target.ID] and target.Left - time - 0.5 >= distance / SPEED then
				if not pick or distance < pick_distance then
					pick, pick_distance = target, distance
				end
			end
		end
		if not pick then
			break
		end
		done[pick.ID] = true
		table.insert(order, pick.ID)
		time += math.max(pick_distance - REACH, 0) / SPEED
		x, z = pick.X, pick.Z
	end
	local _, old_complete = follow(order, by_id, size)
	nearest += old_complete
end
assert(ours >= nearest)
print(`complete groups: {ours}, always taking the nearest: {nearest}`)

-- something in the way, and nothing to do
local wall = function(_, _, x)
	return x > 0
end
local two = { { ID = "a", Group = 1, X = 5, Z = 0, Left = 9 }, { ID = "b", Group = 1, X = -9, Z = 0, Left = 9 } }
assert(Core.Route(0, 0, SPEED, two, { 2 }, wall)[1] == "b")
assert(#Core.Route(0, 0, SPEED, {}, {}) == 0 and #Core.Route(0, 0, 0, two, { 2 }) == 0)

-- a group that is almost done goes first
local groups =
	{ { ID = "new", Group = 1, X = 10, Z = 0, Left = 0.5 }, { ID = "last", Group = 2, X = -10, Z = 0, Left = 0.5 } }
assert(Core.Route(0, 0, SPEED, groups, { 3, 1 })[1] == "last")

-- Precision
assert(Core.NeedsPrecision(nil, nil, 100) and Core.NeedsPrecision(90, 9, 100))
assert(not Core.NeedsPrecision(90, 10, 100, 8) and Core.NeedsPrecision(90, 10, 131, 8))
assert(Core.NeedsPrecision(90, 10, 115, 18), "few Precise Bees: refresh earlier")
assert(Core.CanSpareForMark(90, 10, 100, 8) and not Core.CanSpareForMark(90, 10, 125, 8))
assert(not Core.CanSpareForMark(90, 5, 91, 8))
assert(Core.Gap(nil, 12) == 12 and Core.Gap(10, 100) == 10 and Core.Gap(10, 0.2) == 10)

-- Flames
local better, checked = 0, 60
for _ = 1, checked do
	local points = {}
	for i = 1, 3 + roll(18) // 1 do
		points[i] = { X = roll(90) - 45, Z = roll(70) - 35 }
	end
	local spot, count = Core.BestSpot(points, 15)
	local grid = 0
	for x = -45, 45, 3 do
		for z = -35, 35, 3 do
			local inside = 0
			for _, point in points do
				if (point.X - x) ^ 2 + (point.Z - z) ^ 2 <= 225 then
					inside += 1
				end
			end
			grid = math.max(grid, inside)
		end
	end
	assert(spot and count >= grid, `{count} flames instead of {grid}`)
	better += if count > grid then 1 else 0
end
assert(Core.BestSpot({}, 15) == nil)
assert(Core.BestSpot({ { X = 1, Z = 1 } }, 15, function()
	return false
end) == nil)
print(`flames: never worse than the old grid, better in {better} of {checked}`)
print("Red hive tests passed")

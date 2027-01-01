-- Run from the repo root with lune run tests/tour.luau
-- The order of a trip against always going to the nearest place, and against every order when there are few.
local Core = require("../src/plus/tour_core")

local seed = 11
local function roll(from, to)
	seed = (seed * 1103515245 + 12345) % 2147483648
	return from + (to - from) * (seed // 65536 % 10000) / 10000
end
local function places(count)
	local list = {}
	for i = 1, count do
		list[i] = { Name = `P{i}`, X = roll(-450, 450), Y = roll(0, 180), Z = roll(-250, 560) }
	end
	return list
end
local function nearest(list, start)
	local left, tour, at = table.clone(list), {}, start
	while #left > 0 do
		local best, best_way = 1, math.huge
		for i, place in left do
			local way = Core.Length({ place }, at)
			if way < best_way then
				best, best_way = i, way
			end
		end
		at = table.remove(left, best)
		table.insert(tour, at)
	end
	return tour
end

local start, home = { X = -113, Y = 5, Z = 330 }, { X = -488, Y = 124, Z = 536 }
assert(#Core.Order({}, start, home) == 0)
assert(Core.Order(places(1), start)[1].Name == "P1")

-- with few places the best order is known
do
	local worst = 1
	for _ = 1, 60 do
		local list = places(6)
		local best = math.huge
		local function try(tour, left)
			if #left == 0 then
				best = math.min(best, Core.Length(tour, start, home))
				return
			end
			for i = 1, #left do
				local rest = table.clone(left)
				table.insert(tour, table.remove(rest, i))
				try(tour, rest)
				table.remove(tour)
			end
		end
		try({}, list)
		worst = math.max(worst, Core.Length(Core.Order(list, start, home), start, home) / best)
	end
	print(string.format("at most %.1f%% longer than the best of all orders", (worst - 1) * 100))
	assert(worst < 1.12)
end

-- a whole trip
do
	local ours, theirs, slowest = 0, 0, 0
	for _ = 1, 200 do
		local list = places(17)
		local before = os.clock()
		local tour = Core.Order(list, start, home)
		slowest = math.max(slowest, os.clock() - before)
		assert(#tour == 17, "every place once")
		local seen = {}
		for _, place in tour do
			assert(not seen[place.Name], "twice")
			seen[place.Name] = true
		end
		ours += Core.Length(tour, start, home)
		theirs += Core.Length(nearest(list, start), start, home)
	end
	print(string.format("17 places: %.0f%% of the way of always the nearest, %.2f ms at most", ours / theirs * 100, slowest * 1000))
	assert(ours < theirs * 0.9)
end

-- the same places give the same tour, whatever order they come in
do
	local list = places(9)
	local other = {}
	for i = #list, 1, -1 do
		table.insert(other, list[i])
	end
	for i, place in Core.Order(list, start, home) do
		assert(Core.Order(other, start, home)[i] == place)
	end
end
print("Tour tests passed")

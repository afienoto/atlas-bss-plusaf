-- Run from the repo root with lune run tests/pathfinding.luau
-- The shortcut heuristic must never change what a route costs. Compares it with a search that has none.
local fs = require("@lune/fs")
local luau = require("@lune/luau")

local ROOT = "src/movement/pathfinding/"
local SEARCHES = 150

local modules = { ["@s/state"] = { Humanoid = { WalkSpeed = 24 } } }

-- Luau vectors are far faster than the Vector3 of Lune, but have no Magnitude.
local function load(name, extra)
	local source = fs.readFile(ROOT .. name .. ".luau"):gsub("(%b())%.Magnitude", "vector.magnitude%1")
	return luau.load(source, {
		debugName = name,
		environment = {
			Vector3 = { new = vector.create },
			require = function(key)
				return extra and extra[key] or modules[key]
			end,
		},
	})()
end

modules["@s/movement/pathfinding/shortcut_cost"] = load("shortcut_cost")
modules["@s/movement/pathfinding/heuristic"] = load("heuristic")

local search = load("search")
local exhaustive = load("search", {
	["@s/movement/pathfinding/heuristic"] = function()
		return function()
			return 0
		end
	end,
})

local waypoints = load("mesh_data/waypoints")
local connections = load("mesh_data/connections")
local cannons = load("mesh_data/cannonlinks")
for from, links in cannons do
	connections[from] = connections[from] or {}
	for to, label in links do
		connections[from][to] = label
	end
end

local ids = {}
for id in waypoints do
	table.insert(ids, id)
end
table.sort(ids)

local seed = 11
local function roll(limit)
	seed = (seed * 1103515245 + 12345) % 2147483648
	return seed // 65536 % limit + 1
end

local shortcut_cost = modules["@s/movement/pathfinding/shortcut_cost"]
local function cost_of(path, start, speed)
	local cost, position = 0, start
	for _, point in path do
		local distance = vector.magnitude(point.Position - position)
		if point.Label ~= "" and point.Label ~= "Jump" and point.Label ~= "Jump1" then
			distance = shortcut_cost(point.Label, distance, speed)
		end
		cost += distance
		position = point.Position
	end
	return cost
end

local slow, fast, flights = 0, 0, 0
for i = 1, SEARCHES do
	local speed = if i % 2 == 0 then 24 else 70
	modules["@s/state"].Humanoid.WalkSpeed = speed

	--like closed gates and cannons that are not unlocked
	local blocked = { Edges = {} }
	if i % 3 == 0 then
		for from in cannons do
			if roll(2) == 1 then
				blocked.Edges[from] = {}
				for to in cannons[from] do
					blocked.Edges[from][to] = true
				end
			end
		end
	end

	local from, to = ids[roll(#ids)], ids[roll(#ids)]
	local start, goal = waypoints[from], waypoints[to]

	local clock = os.clock()
	local expected = exhaustive(waypoints, connections, from, to, start, goal, cannons, blocked)
	slow += os.clock() - clock
	clock = os.clock()
	local actual = search(waypoints, connections, from, to, start, goal, cannons, blocked)
	fast += os.clock() - clock

	assert((expected == nil) == (actual == nil), `{from} to {to}: only one search found a way`)
	if expected then
		local a, b = cost_of(expected, start, speed), cost_of(actual, start, speed)
		assert(math.abs(a - b) < 0.05, `{from} to {to}: costs {b}, but {a} is possible`)
		for _, point in actual do
			if point.Label ~= "" and point.Label ~= "Jump" and point.Label ~= "Jump1" then
				flights += 1
				break
			end
		end
	end
end

assert(flights > 10, "the routes must include some with shortcuts")
print(`Pathfinding test passed ({SEARCHES} routes, {flights} with shortcuts)`)
print(
	string.format(
		"  %.2f ms a search without the heuristic, %.2f ms with it",
		slow / SEARCHES * 1000,
		fast / SEARCHES * 1000
	)
)

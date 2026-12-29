-- Run from the repo root with lune run tests/detours.luau
-- On the real map: when a step of a route is blocked there has to be another way that avoids it.
local fs = require("@lune/fs")
local luau = require("@lune/luau")

local ROOT = "src/movement/pathfinding/"
local modules = { ["@s/state"] = { Humanoid = { WalkSpeed = 40 } } }
local function load(name)
	local source = fs.readFile(ROOT .. name .. ".luau"):gsub("(%b())%.Magnitude", "vector.magnitude%1")
	return luau.load(source, {
		debugName = name,
		environment = {
			Vector3 = { new = vector.create },
			require = function(key)
				return modules[key]
			end,
		},
	})()
end
modules["@s/movement/pathfinding/shortcut_cost"] = load("shortcut_cost")
modules["@s/movement/pathfinding/heuristic"] = load("heuristic")
local search = load("search")
local waypoints, connections = load("mesh_data/waypoints"), load("mesh_data/connections")
local Module = load("detours")

local ids = {}
for id in waypoints do
	table.insert(ids, id)
end
table.sort(ids)
local seed = 3
local function roll(limit)
	seed = (seed * 1103515245 + 12345) % 2147483648
	return seed // 65536 % limit + 1
end

local tried, found = 0, 0
for _ = 1, 150 do
	local from, to = ids[roll(#ids)], ids[roll(#ids)]
	local detours = Module.New()
	local path = search(waypoints, connections, from, to, waypoints[from], waypoints[to])
	if not path or #path < 6 then
		continue
	end
	tried += 1

	local step = roll(#path - 3) + 1
	local a, b = path[step].Id, path[step + 1].Id
	detours.Block(a, b, 0)
	local edges = {}
	detours.AddTo(edges)
	assert(edges[a][b])

	--from where the character is stuck
	local other = search(waypoints, connections, a, to, waypoints[a], waypoints[to], nil, { Edges = edges })
	if other then
		found += 1
		local previous = a
		for _, point in other do
			assert(not (previous == a and point.Id == b), "the blocked step is used again")
			previous = point.Id
		end
	end
end
print(`another way around for {found} of {tried} blocked steps`)
assert(tried > 100 and found / tried > 0.9)

-- blocked steps come back after two minutes, and rows of others stay as they are
local detours = Module.New()
local version = detours.Version(0)
detours.Block(1, 2, 0)
detours.Block(1, 3, 60)
assert(detours.Version(1) ~= version)
local row = { [9] = true }
local edges = { row }
detours.AddTo(edges)
assert(edges[1][2] and edges[1][3] and edges[1][9] and row[2] == nil)
version = detours.Version(100)
assert(detours.Version(121) ~= version)
edges = {}
detours.AddTo(edges)
assert(not edges[1][2] and edges[1][3])
assert(detours.Clear() and not detours.Clear())

-- turning early
local Turn = Module.TurnRadius
assert(Turn(24, 10, 0, 10, 0, 0) == 4, "slow characters turn as before")
assert(Turn(56, 10, 0, 20, 0, 0) == 7 and Turn(200, 10, 0, 50, 0, 0) == 8)
assert(Turn(56, 10, 0, 0, 20, 0) == 4, "a sharp corner")
assert(Turn(56, 10, 0, 20, 0, 3) == 4, "a climb")
assert(Turn(56, 10, 0, 6, 0, 0) == 4, "a short step")
print("Detour tests passed")

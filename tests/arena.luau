-- Run from the repo root with lune run tests/arena.luau
-- King Beetle, Tunnel Bear and the Snowbear with the numbers of the game and its three ways to attack (see
-- tests/parts/fights.luau), on the real points of the cave, the tunnel and the ground around a field
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")

local function load(path)
	return luau.load(fs.readFile(path), { debugName = path })()
end
local function mesh(name)
	return luau.load(fs.readFile(`src/movement/pathfinding/mesh_data/{name}.luau`), {
		environment = {
			Vector3 = {
				new = function(x, y, z)
					return { X = x, Y = y, Z = z }
				end,
			},
			require = function()
				return {}
			end,
		},
	})()
end
local waypoints, connections = mesh("waypoints"), mesh("connections")
local Core, Dodge, Mobs = load("src/plus/arena_core.luau"), load("src/plus/dodge_core.luau"), load("src/plus/mob_dangers.luau")
local FIGHTS = load("tests/parts/fights.luau")

local cave = Core.Build(waypoints, connections, 2727, 75)
local tunnel = Core.Build(waypoints, connections, 2994, 140)
print(`cave: {#cave} points, tunnel: {#tunnel} points`)
assert(#cave > 100 and #tunnel > 10)

local STEP, LAG = 1 / 30, 0.12
--- Hits, and the part of the time that the bees are near enough
local function fight(arena, name, speed, ai, start, boss_start, seconds, blind, until_hit)
	local me = { X = start.X, Z = start.Z }
	local world = {
		Time = 0,
		AI = ai,
		Me = me,
		Center = { X = 0, Z = 0 },
		Half = { X = 1e9, Z = 1e9 },
		Roll = function(from)
			return from
		end,
		Start = boss_start,
		Hits = 0,
	}
	local step = FIGHTS.Boss(name)(world)
	local memory, queue = {}, {}
	local near, target, think_at, slow = 0, nil, 0, 0
	while world.Time < seconds and not (until_hit and world.Hits > 0) do
		world.Time += STEP
		local time = world.Time
		table.insert(queue, { Time = time, Mob = step(time, STEP).Mobs[1] })
		while queue[2] and queue[2].Time <= time - LAG do
			table.remove(queue, 1)
		end
		local mob = table.clone(queue[1].Mob)
		if time >= think_at and not blind then
			think_at = time + 0.15
			mob.Away = math.sqrt((mob.X - me.X) ^ 2 + (mob.Z - me.Z) ^ 2)
			local dangers = {}
			Mobs.Add(dangers, mob, memory, time, LAG)
			local began = os.clock()
			target = Core.Step(arena, me, mob, {
				Speed = speed,
				BossSpeed = mob.WalkSpeed,
				Far = 65,
				Judge = Dodge.Judge(me, dangers, { Speed = speed, X = 0, Z = 0, HalfX = 1e9, HalfZ = 1e9 }),
			})
			slow = math.max(slow, os.clock() - began)
		end
		local walk = speed * STEP
		while target and target[1] and walk > 0 do
			local dx, dz = target[1].X - me.X, target[1].Z - me.Z
			local distance = math.sqrt(dx * dx + dz * dz)
			if distance <= walk then
				me.X, me.Z = target[1].X, target[1].Z
				walk -= distance
				table.remove(target, 1)
			else
				me.X += dx / distance * walk
				me.Z += dz / distance * walk
				walk = 0
			end
		end
		mob = queue[#queue].Mob
		near += if (mob.X - me.X) ^ 2 + (mob.Z - me.Z) ^ 2 < 65 ^ 2 then STEP else 0
	end
	return world.Hits, near / seconds, slow, world.Time
end

local function games(arena, name, starts, seconds)
	local line, worst, bees = {}, 0, 0
	for _, ai in { "delay", "period", "lock" } do
		local hits, near, slow, blind = 0, 0, 0, 0
		local rounds = 0
		for _, speed in { 28, 32, 40 } do
			for _, start in starts do
				local me, boss = { X = start[1], Z = start[2] }, { X = start[3], Z = start[4] }
				local h, n, s = fight(arena, name, speed, ai, me, boss, seconds)
				hits += h
				near += n
				slow = math.max(slow, s)
				blind += (fight(arena, name, speed, ai, me, boss, seconds, true))
				rounds += 1
			end
		end
		local minutes = rounds * seconds / 60
		worst = math.max(worst, hits / minutes)
		bees += near / rounds / 3
		table.insert(line, string.format("%s %.1f (%.1f), %.1f ms", ai, hits / minutes, blind / minutes, slow * 1000))
	end
	print(string.format("%-11s hits a minute: %s. Near enough %d%% of the time", name, table.concat(line, " | "), bees * 100))
	return worst, bees
end

local CAVE = { { 219, 150, 180, 205 }, { 190, 200, 225, 160 } }
local deep = tunnel[Core.Nearest(tunnel, { X = 365, Z = -40 })]
local beetle, bees = games(cave, "King Beetle", CAVE, 60)
assert(beetle < 3 and bees > 0.6, "King Beetle")
-- The tunnel is 119 studs long and has one way in. Tunnel Bear walks towards the player and hits everybody within 15
-- studs, hard enough for one time. So what counts is how long the bees have until he is there
local function until_the_end(from, bear)
	local least = math.huge
	for _, speed in { 24, 30, 40 } do
		local _, _, _, seconds = fight(tunnel, "Tunnel Bear", speed, "delay", from, bear, 120, false, true)
		least = math.min(least, seconds)
	end
	return least
end
for _, away in { 45, 30, 20 } do
	local seconds = until_the_end({ X = 403 - away, Z = -39 }, { X = 403, Z = -37 })
	local most = (119 - 15) / 6
	print(string.format("Tunnel Bear from %d studs away: %.0f s until he is there, %.0f s are possible", away, seconds, most))
	assert(seconds > most * 0.9, "Tunnel Bear")
end

assert(Core.Step(cave, { X = 180, Z = 200 }, { X = 220, Z = 200 }, { Speed = 0, BossSpeed = 0, Far = 65, Judge = function()
	return 0
end }) == nil)
if process.args[1] ~= "old" then
	print("Arena tests passed")
end

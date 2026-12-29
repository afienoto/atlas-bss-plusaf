-- Run from the repo root with lune run tests/arena.luau
-- A boss with the walking and jumping times of the game, but a simple head, on the real points of the King Beetle cave
-- and the tunnel.
local fs = require("@lune/fs")
local luau = require("@lune/luau")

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
local Core = luau.load(fs.readFile("src/features/arena_core.luau"))()

local cave = Core.Build(waypoints, connections, 2727, 75)
local tunnel = Core.Build(waypoints, connections, 2994, 140)
print(`cave: {#cave} points, tunnel: {#tunnel} points`)
assert(#cave > 100 and #tunnel > 10)

local STEP = 1 / 30
-- returns how long nothing hit the player, and the part of the time spent near enough for the bees
local function fight(step, arena, speed, boss_speed, options, seconds, start, boss_start, lunge)
	local me = { X = start.X, Z = start.Z }
	local boss = { X = boss_start.X, Z = boss_start.Z }
	local near, target = 0, nil
	local state, state_ends, way_x, way_z = "walk", 0, 0, 0
	options.Speed, options.Far, options.Horizon, options.Open = speed, 65, 2, 10
	for i = 1, seconds / STEP do
		local now = i * STEP
		if i % 6 == 1 then
			options.BossSpeed = if state == "aim" or state == "rest" then 0 else boss_speed
			options.JumpX, options.JumpZ = nil, nil
			if state == "jump" then
				options.JumpX, options.JumpZ = way_x, way_z
			end
			options.Keep = if state == "aim" then 40 else 32
			target = step(arena, me, boss, options)
		end
		if target then
			local dx, dz = target.X - me.X, target.Z - me.Z
			local distance = math.sqrt(dx * dx + dz * dz)
			if distance > 0.1 then
				local walk = math.min(speed * STEP, distance)
				me.X += dx / distance * walk
				me.Z += dz / distance * walk
			end
		end

		--it stops to aim, then jumps to where the player was
		local dx, dz = me.X - boss.X, me.Z - boss.Z
		local distance = math.sqrt(dx * dx + dz * dz)
		if distance < 6 or state == "jump" and distance < lunge.Reach then
			return now, near / i
		end
		if now >= state_ends then
			if state == "aim" then
				state, state_ends = "jump", now + lunge.Time
				way_x, way_z = dx / distance * lunge.Speed, dz / distance * lunge.Speed
			elseif state == "jump" then
				state, state_ends = "rest", now + lunge.Rest
			elseif distance < lunge.Range then
				state, state_ends = "aim", now + lunge.Aim
			else
				state = "walk"
			end
		end
		if state == "walk" then
			boss.X += dx / distance * boss_speed * STEP
			boss.Z += dz / distance * boss_speed * STEP
		elseif state == "jump" then
			boss.X += way_x * STEP
			boss.Z += way_z * STEP
		end
		near += if distance < 65 then 1 else 0
	end
	return seconds, near / (seconds / STEP)
end

-- running straight away from it, to compare with
local function run_away(arena, me, boss)
	local best, best_distance
	for _, link in arena[Core.Nearest(arena, me)].Links do
		local point = arena[link]
		local distance = (point.X - boss.X) ^ 2 + (point.Z - boss.Z) ^ 2
		if not best or distance > best_distance then
			best, best_distance = point, distance
		end
	end
	return best
end

-- King Beetle walks 20, aims for 2.4 seconds from 28 studs, then jumps. The hit reaches 17.
local BEETLE = { Reach = 17, Range = 28, Aim = 2.4, Time = 1.2, Rest = 0.6, Speed = 40 }
local ours, simple, bees = 0, 0, 0
local rounds = 0
for _, speed in { 28, 34, 42, 55 } do
	for _, start in { { 219, 150, 180, 205 }, { 190, 200, 225, 160 } } do
		local me, boss = { X = start[1], Z = start[2] }, { X = start[3], Z = start[4] }
		local seconds, near = fight(Core.Step, cave, speed, 20, {}, 40, me, boss, BEETLE)
		rounds += 1
		ours += seconds
		bees += near
		simple += fight(run_away, cave, speed, 20, {}, 40, me, boss, BEETLE)
	end
end
print(
	string.format(
		"King Beetle: %.0f s until the first hit (running straight away: %.0f s), near enough %d%% of the time",
		ours / rounds,
		simple / rounds,
		bees / rounds * 100
	)
)
assert(ours / rounds > 18 and ours > simple * 2)

-- Tunnel Bear walks 6, and there is only one way to go
local deep = Core.Nearest(tunnel, { X = 365, Z = -40 })
local survived = fight(
	Core.Step,
	tunnel,
	32,
	6,
	{},
	60,
	tunnel[deep],
	{ X = 403, Z = -37 },
	{ Reach = 15, Range = 18, Aim = 1.5, Time = 0.8, Rest = 0.4, Speed = 20 }
)
print(string.format("Tunnel Bear: %d s until the first hit", survived))
assert(survived >= 12, "that is how long the tunnel is")

assert(Core.Step(cave, { X = 180, Z = 200 }, { X = 220, Z = 200 }, { Speed = 0 }) == nil)
print("Arena tests passed")

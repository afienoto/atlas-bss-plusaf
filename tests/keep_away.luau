-- Run from the repo root with lune run tests/keep_away.luau
-- Running from a monster that follows, in a field the size of Pepper Patch.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local Core = luau.load(fs.readFile("src/plus/keep_away_core.luau"))()

local CENTER, SIZE, TICK = { X = 0, Z = 0 }, { X = 80, Z = 66 }, 1 / 30
local seed = 5
local function roll(from, to)
	seed = (seed * 1103515245 + 12345) % 2147483648
	return from + (to - from) * (seed // 65536 % 10000) / 10000
end

--- Seconds until it is `radius` away, and how long the monster was close enough to hit
local function run(me, mob, radius, chase)
	local goal, look_at, hit = nil, 0, 0
	for i = 0, 3 / TICK do
		local time = i * TICK
		if Core.Closest(me, me, mob) >= radius then
			return time, hit
		end
		if not goal or time >= look_at or Core.Closest(me, me, goal) < 2 then
			look_at = time + 0.15
			goal = Core.Escape(me, mob, CENTER, SIZE, radius, chase, goal)
		end
		local dx, dz = goal.X - me.X, goal.Z - me.Z
		local far = math.sqrt(dx * dx + dz * dz)
		if far > 0.5 then
			me = { X = me.X + dx / far * chase.Speed * TICK, Z = me.Z + dz / far * chase.Speed * TICK }
		end
		dx, dz = me.X - mob.X, me.Z - mob.Z
		far = math.sqrt(dx * dx + dz * dz)
		if far > 1 then
			mob = { X = mob.X + dx / far * chase.Follow * TICK, Z = mob.Z + dz / far * chase.Follow * TICK }
		end
		hit += if far < 5 then TICK else 0
	end
	return 3, hit
end

-- right on top of the player: it has to move, not stand and choose
local time, hit = run({ X = 0, Z = 0 }, { X = 0.5, Z = 0.2 }, 17, { Speed = 30, Follow = 12 })
assert(time < 1.3 and hit < 0.5, `{time} s, {hit} s close`)

-- in a corner, with the monster coming from the middle
time, hit = run({ X = -34, Z = -27 }, { X = -24, Z = -19 }, 17, { Speed = 30, Follow = 17 })
assert(hit < 0.6, `{hit} s close in the corner`)

-- anywhere
local slow, close = 0, 0
for _ = 1, 200 do
	local me = { X = roll(-36, 36), Z = roll(-29, 29) }
	local mob = { X = math.clamp(me.X + roll(-12, 12), -38, 38), Z = math.clamp(me.Z + roll(-12, 12), -31, 31) }
	local seconds, hits = run(me, mob, 17, { Speed = 30, Follow = 17 })
	slow += if seconds >= 3 then 1 else 0
	close += hits
end
print(string.format("%d of 200 did not get away in 3 s, %.2f s close on average", slow, close / 200))
assert(slow <= 30 and close / 200 < 0.2)

-- the choice stays the same while it is as good as another one
local before = Core.Escape({ X = 0, Z = 0 }, { X = 0, Z = 1 }, CENTER, SIZE, 17, { Speed = 30, Follow = 12 })
local after = Core.Escape({ X = 0, Z = 0 }, { X = 0, Z = -1 }, CENTER, SIZE, 17, { Speed = 30, Follow = 12 }, before)
assert(before.X == after.X and before.Z == after.Z)

-- out of thorns by the shortest way, not into the next ones and not out of the field
do
	local thorns = { { X = 0, Z = 0, Radius = 8 }, { X = 12, Z = 0, Radius = 8 } }
	assert(Core.StepOut({ X = 20, Z = 20 }, thorns, CENTER, SIZE) == nil)
	local way = Core.StepOut({ X = 2, Z = 1 }, thorns, CENTER, SIZE)
	assert(way.X < 0.8 and math.abs(way.X ^ 2 + way.Z ^ 2 - 1) < 1e-6)
	way = Core.StepOut({ X = -38, Z = 0 }, { { X = -37, Z = 0, Radius = 8 } }, CENTER, SIZE)
	assert(way.X > -0.3, "it would walk out of the field")
end

local clock = os.clock()
for _ = 1, 100 do
	Core.Escape({ X = 0, Z = 0 }, { X = 3, Z = 1 }, CENTER, SIZE, 17, { Speed = 30, Follow = 12 }, before)
end
print(string.format("%.2f ms to choose", (os.clock() - clock) * 10))
print("Keep away tests passed")

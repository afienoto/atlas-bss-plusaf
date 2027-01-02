-- Run from the repo root with lune run tests/dodge.luau
-- A player collects things in a field while it is attacked the way the game does it (see tests/parts/fights.luau), once
-- without looking and once with the dodging of the script
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local function load(path)
	return luau.load(fs.readFile(path), { debugName = path })()
end
local Core = load("src/plus/dodge_core.luau")
local Beams = load("src/plus/beesmas/beams_core.luau")
local Mobs = load("src/plus/mob_dangers.luau")
local FIGHTS = load("tests/parts/fights.luau")

local TICK = 1 / 20

local function roller(seed)
	local state = seed * 7919 % 2147483647
	return function(from, to)
		state = state * 16807 % 2147483647
		return from + (to - from) * (state % 100000) / 100000
	end
end

--- What the script reads from what can be seen
local function read(seen, now, memory, ping, me)
	local dangers, wish = {}, nil
	if seen.Lights then
		local lights = Beams.Read(seen.Lights, seen.Good, now, memory.Lights)
		dangers, wish = lights.Dangers, lights.Wish
	end
	for _, mob in seen.Mobs or {} do
		local about = memory.Mobs[mob.Key] or {}
		memory.Mobs[mob.Key] = about
		mob = table.clone(mob)
		mob.Away = math.sqrt((mob.X - me.X) ^ 2 + (mob.Z - me.Z) ^ 2)
		if process.env.NODIR then
			mob.DirX, mob.DirZ = 0, 0
		end
		Mobs.Add(dangers, mob, about, now, ping)
	end
	for _, robot in seen.Robots or {} do
		local to = robot.To
		table.insert(
			dangers,
			Mobs.Robot({
				Name = robot.Kind,
				X = robot.X,
				Z = robot.Z,
				ToX = to and to.X,
				ToZ = to and to.Z,
				Seconds = to and math.sqrt((to.X - robot.X) ^ 2 + (to.Z - robot.Z) ^ 2) / robot.Speed,
			})
		)
	end
	for _, saw in seen.Saws or {} do
		table.insert(dangers, Mobs.Flight("saw", saw.From.X, saw.From.Z, saw.To.X, saw.To.Z, saw.Start - now, saw.End - now, 5))
	end
	for _, shot in seen.Shots or {} do
		local left = shot.At - now
		table.insert(dangers, {
			Name = "shot",
			Way = { { X = shot.X, Z = shot.Z, T = 0 } },
			Radius = 10.5,
			From = left - 0.1,
			To = left + 0.1,
		})
	end
	return dangers, wish
end

local function play(name, seed, seconds, options)
	local roll = roller(seed)
	local world = {
		Time = 0,
		Me = { X = 0, Z = 0 },
		Center = { X = 0, Z = 0 },
		Half = if name == "Ants" then { X = 42, Z = 30 } else { X = 40, Z = 32 },
		Speed = options.Speed or 32,
		Roll = roll,
		Level = options.Level or 5,
		Hits = 0,
		Burn = 0,
		AI = options.AI or process.env.AI,
	}
	local step = FIGHTS[name](world)
	local tokens, next_token, got, good, slow = {}, 0, 0, 0, 0
	local goal, think_at = nil, 0
	local queue = {}
	local memory = { Lights = {}, Mobs = {} }
	local LAG = options.Lag or 0.12
	local out_since, longest = 0, 0
	local dangers, wish = {}, nil
	local dodging = 0
	while world.Time < seconds do
		world.Time += TICK
		local time, me = world.Time, world.Me
		--what the player knows is a bit old
		table.insert(queue, { Time = time, What = step(time, TICK) })
		while queue[2] and queue[2].Time <= time - LAG do
			table.remove(queue, 1)
		end
		if time >= think_at then
			dangers, wish = read(queue[1].What, time, memory, LAG, me)
		end

		if time >= next_token then
			next_token = time + 0.5
			table.insert(tokens, {
				X = roll(-world.Half.X, world.Half.X),
				Z = roll(-world.Half.Z, world.Half.Z),
				End = time + 9,
			})
		end
		local target
		local nearest = math.huge
		for i = #tokens, 1, -1 do
			local token = tokens[i]
			local far = math.sqrt((token.X - me.X) ^ 2 + (token.Z - me.Z) ^ 2)
			if token.End < time then
				table.remove(tokens, i)
			elseif far < 4 then
				table.remove(tokens, i)
				got += 1
			elseif far < nearest then
				local out = wish and math.sqrt((token.X - wish.X) ^ 2 + (token.Z - wish.Z) ^ 2) > wish.Range
				if not out and (options.Blind or not Core.Blocked(me, token, dangers)) then
					target, nearest = token, far
				end
			end
		end
		local to = target
		if wish and math.sqrt((me.X - wish.X) ^ 2 + (me.Z - wish.Z) ^ 2) > wish.Range then
			to = wish
		end
		if not options.Blind and time >= think_at then
			think_at = time + 0.1
			local heading = me
			if to and not goal then
				local dx, dz = to.X - me.X, to.Z - me.Z
				local far = math.max(math.sqrt(dx * dx + dz * dz), 0.01)
				--the script only knows which way the player walks, not where that ends
				local part = world.Speed * (options.Ahead or 0.5) / far
				heading = { X = me.X + dx * part, Z = me.Z + dz * part }
			end
			local began = os.clock()
			goal = Core.Goal(me, heading, dangers, {
				Speed = world.Speed,
				X = 0,
				Z = 0,
				HalfX = world.Half.X,
				HalfZ = world.Half.Z,
				Wish = wish,
			}, goal)
			slow = math.max(slow, os.clock() - began)
		end
		dodging += if goal then TICK else 0
		to = goal or to
		if to then
			local dx, dz = to.X - me.X, to.Z - me.Z
			local far = math.sqrt(dx * dx + dz * dz)
			if far > 0.5 then
				local part = math.min(world.Speed * TICK / far, 1)
				me.X += dx * part
				me.Z += dz * part
			end
		end
		if world.Good then
			local there = (me.X - world.Good.X) ^ 2 + (me.Z - world.Good.Z) ^ 2 < world.Good.Radius ^ 2
			good += if there then TICK else 0
			out_since = if there then 0 else out_since + TICK
			longest = math.max(longest, out_since)
		end
	end
	return {
		Hits = world.Hits,
		Burn = world.Burn,
		Tokens = got,
		Good = good / seconds,
		Slow = slow * 1000,
		Longest = longest,
		Dodging = dodging / seconds,
	}
end

local function games(name, options, count)
	local sum = { Hits = 0, Burn = 0, Tokens = 0, Good = 0, Slow = 0, Longest = 0, Dodging = 0 }
	for seed = 1, count do
		for key, value in play(name, seed, 120, options) do
			sum[key] = if key == "Slow" then math.max(sum[key], value) else sum[key] + value / count
		end
	end
	return sum
end

local COUNT = tonumber(process.env.GAMES) or 6
local RESULTS = {}
-- FIGHT=Beams plays only this one
for _, name in { "Beams", "Robots", "Ants", "StickBug", "Followed", "Mondo", "Snail", "Crab" } do
	if process.env.FIGHT and not process.env.FIGHT:find(name) then
		continue
	end
	local blind, now = games(name, { Blind = true }, if process.env.FIGHT then 1 else COUNT), games(name, {}, COUNT)
	RESULTS[name] = { Blind = blind, Now = now }
	print(
		string.format(
			"%-9s hits in two minutes: %5.1f, without dodging %5.1f. Burning %4.1f s (%4.1f). Collected %3.0f (%3.0f). In the light %2.0f%% (%2.0f%%). Away %2.0f%% of the time. %.2f ms at most",
			name,
			now.Hits,
			blind.Hits,
			now.Burn,
			blind.Burn,
			now.Tokens,
			blind.Tokens,
			now.Good * 100,
			blind.Good * 100,
			now.Dodging * 100,
			now.Slow
		)
	)
end
if process.args[1] ~= "levels" and not process.env.FIGHT and not process.env.GAMES then
	local function expect(fine, what)
		assert(fine, what)
	end
	local beams = RESULTS.Beams
	expect(beams.Now.Burn < 8 and beams.Blind.Burn > 30, `{beams.Now.Burn} s in the red light`)
	expect(beams.Now.Hits < 1.5, `{beams.Now.Hits} shots of lights`)
	expect(beams.Now.Good > 0.35, "it is not in the good light")
	for name, most in { Robots = 4, Ants = 3, StickBug = 1.5, Mondo = 1.5, Snail = 1.5, Followed = 5, Crab = 12 } do
		local result = RESULTS[name]
		expect(result.Now.Hits <= most, `{name}: {result.Now.Hits} hits`)
		expect(result.Now.Tokens > result.Blind.Tokens * (if name == "Followed" then 0.25 else 0.45), `{name}: {result.Now.Tokens} tokens`)
	end

	-- a light that is about to run says where
	local path = Beams.ReadPath("100;0,0,0;10,0,1;10,20,3")
	assert(path and path.Start == 100 and #path.Points == 3 and path.Points[3].Z == 20, "the way of a light")
	assert(not Beams.ReadPath("") and not Beams.ReadPath("x;1,2") and not Beams.ReadPath(nil), "no way")
	local function light(more)
		local one = { Index = 2, X = 0, Z = 0, VelX = 0, VelZ = 0, At = 99, Radius = 12, On = true, Dark = false, Chases = false }
		for key, value in more do
			one[key] = value
		end
		return one
	end
	local now = Beams.Read({ light({ Path = "100;0,0,0;10,0,1" }) }, 1, 99, {}).Dangers[1]
	local last = now.Way[#now.Way]
	assert(last.X == 10 and last.T == 2 and now.Way[1].X == 0, "where it is in two seconds")
	-- the one that was good burns a moment later, and a dark one only when it shoots
	assert(Beams.Read({ light({}) }, 1, 100, { [2] = 99.5 }).Dangers[1].From == 1, "a moment of grace")
	assert(#Beams.Read({ light({ Dark = true }) }, 1, 100, {}).Dangers == 0, "a dark light")
	local shot = Beams.Read({ light({ Dark = true, PulseAt = 101 }) }, 1, 100, {}).Dangers[1]
	assert(shot and math.abs(shot.From - 0.9) < 1e-6 and shot.To > 1, "a shot of a dark light")
	local seen = Beams.Read({ light({ Index = 1, VelX = 10, At = 100 }) }, 1, 100.2, {})
	assert(#seen.Dangers == 0 and seen.Wish and math.abs(seen.Wish.X - 5) < 1e-6, "the good light moves on")

	-- a mob that walks, aims, jumps: Stick Bug with the numbers of the game
	local memory = {}
	local function mob(now, more, kind)
		local one = {
			Name = "Stick Bug", X = 0, Z = 0, VelX = 0, VelZ = 0, WalkSpeed = 30, Looks = false, DirX = 0, DirZ = 0,
			Away = 40, Target = 20, Radius = 15, Aim = 3, Delay = 4, Leap = 50, Back = 0.55, LeapTime = 1.1,
		}
		for key, value in kind or {} do
			one[key] = value
		end
		for key, value in more do
			one[key] = value
		end
		local list = {}
		Mobs.Add(list, one, memory, now, 0.1)
		return list
	end
	local walks = mob(10, { VelX = 30 })
	assert(#walks == 1 and walks[1].Follow == 30 and walks[1].Radius == 22, "a big one is not let within its reach")
	local bear = mob(10.5, { VelX = 6 }, { WalkSpeed = 6, Target = 0 })
	assert(bear[1].Follow == 6 and bear[1].Radius == 17, "one that never aims hits all the time")
	local aims = mob(11, { Looks = true, Away = 18 })
	assert(#aims == 2 and aims[1].Leap == 50 and aims[1].Radius == 17, "it looks at the player")
	assert(math.abs(aims[1].From - 2.8) < 1e-6 and math.abs(aims[2].From - 3.8) < 1e-6, "both times it can jump")
	assert(aims[1].Early > 0, "the player leaves early")
	local late = mob(14.5, { Away = 18 })
	assert(#late == 1 and math.abs(late[1].From - 0.3) < 1e-6 and late[1].Leap, "the first time is over")
	local decided = mob(14.6, { Away = 18, DirX = 0, DirZ = 2 })
	assert(#decided == 1 and not decided[1].Leap, "it has made up its mind")
	assert(math.abs(decided[1].Way[2].Z - 27.5) < 1e-6 and decided[1].Way[2].X == 0, "that is where it jumps")
	local jumps = mob(14.8, { VelX = 50 })
	assert(#jumps == 1 and jumps[1].From == 0 and math.abs(jumps[1].Way[1].X - 5) < 1e-6, "it is further than it looks")
	assert(math.abs(jumps[1].Way[2].X - 27.5) < 1e-6 and math.abs(jumps[1].Way[3].X - 5) < 1e-6, "there and back")
	assert(mob(17, { VelX = 20 })[1].Follow == 30, "it walks again")
	local ANT = { Radius = 4.5, WalkSpeed = 8 }
	memory = {}
	local ant = mob(1, { VelX = 8 }, ANT)
	assert(ant[1].Radius == 4 and not ant[1].Early, "a small one may come close")
	-- nobody says that it aims, but it stands there
	assert(#mob(2, { Away = 15 }, ANT) == 2 and #mob(3, { Away = 15 }, ANT) == 2, "it stands next to the player")
	assert(mob(3.1, { Away = 15, VelX = 8 }, ANT)[1].Leap, "a moment is nothing")
	assert(mob(3.6, { Away = 15, VelX = 8 }, ANT)[1].Follow == 8, "it goes on without an attack")
	memory = {}
	mob(1, { Looks = true }, ANT)
	assert(mob(9, { Looks = true, VelX = 8 }, ANT)[1].Follow == 8, "it looks all the time, that means nothing")

	-- how fast it is when nobody says so, and that it aims when it stands next to the player
	local about = {}
	assert(Mobs.Speed(about, 0, 0, 10, 0, 0) == 0, "the first look")
	local fast = Mobs.Speed(about, 5, 0, 10.1, 0, 0)
	assert(math.abs(fast - 50) < 1e-6, "its speed from two looks")
	assert(math.abs(Mobs.Speed(about, 5.5, 0, 10.11, 0, 0) - 50) < 1e-6, "a look that comes too soon")
	assert(Mobs.Speed(about, 6, 0, 10.2, 30, 0) == 30, "the game says it")
	assert(Mobs.Speed(about, 90, 0, 20, 0, 0) == 0, "it was not seen for a while")

	-- a saw that is half way, and one that is over
	local saw = Mobs.Flight("saw", 0, 0, 60, 0, -1, 1, 5)
	assert(saw and saw.Way[1].X == 30 and saw.To == 1, "a saw")
	assert(not Mobs.Flight("saw", 0, 0, 60, 0, -2, -1, 5), "a saw that is over")

	-- nothing around: nobody moves. In a place that hurts soon: out of it, and not out of the field
	local ROOM = { Speed = 30, X = 0, Z = 0, HalfX = 30, HalfZ = 30 }
	local ME = { X = 0, Z = 0 }
	assert(not Core.Goal(ME, ME, {}, ROOM), "no danger")
	local pit = { Name = "pit", Way = { { X = 1, Z = 0, T = 0 } }, Radius = 10, From = 0.5, To = 1 }
	local goal = Core.Goal(ME, ME, { pit }, ROOM)
	assert(goal and math.sqrt((goal.X - 1) ^ 2 + goal.Z ^ 2) > 10, "out of it")
	local corner = { X = 29, Z = 29 }
	local near = { Name = "pit", Way = { { X = 25, Z = 25, T = 0 } }, Radius = 10, From = 0.4, To = 1 }
	goal = Core.Goal(corner, corner, { near }, ROOM)
	assert(goal and math.abs(goal.X) <= 30 and math.abs(goal.Z) <= 30, "it stays in the field")
	assert(Core.Blocked({ X = -20, Z = 0 }, { X = 20, Z = 0 }, { pit }), "the way through it")
	assert(not Core.Blocked({ X = -20, Z = 0 }, { X = -15, Z = 20 }, { pit }), "the way around it")
end
if process.args[1] == "levels" then
	for _, level in { 1, 5, 10, 15, 20 } do
		local now = games("Beams", { Level = level }, COUNT)
		print(string.format("level %2d: %.1f hits, %.1f s burning, %.0f%% in the light", level, now.Hits, now.Burn, now.Good * 100))
	end
end
print("Dodge tests passed")

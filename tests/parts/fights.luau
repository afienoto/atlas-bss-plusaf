-- The attacks of the game, for the tests. Speeds, sizes and delays are from the game files where they tell them. How
-- the server picks its targets is made up. A fight gets a world { Time, Me, Center, Half, Roll, Hits, Burn, Level } and
-- returns a function that moves everything on and says what can be seen.
local TICK_LEAST = 1e-3

local function distance(a, b)
	return math.sqrt((a.X - b.X) ^ 2 + (a.Z - b.Z) ^ 2)
end
local function walk(thing, to, by)
	local far = distance(thing, to)
	if far > 0.01 then
		local part = math.min(by / far, 1)
		thing.X += (to.X - thing.X) * part
		thing.Z += (to.Z - thing.Z) * part
	end
	return far <= by
end
local function somewhere(world, part)
	return {
		X = world.Center.X + world.Roll(-world.Half.X, world.Half.X) * part,
		Z = world.Center.Z + world.Roll(-world.Half.Z, world.Half.Z) * part,
	}
end
local function inside(world, x, z)
	local center, half = world.Center, world.Half
	return math.clamp(x, center.X - half.X, center.X + half.X), math.clamp(z, center.Z - half.Z, center.Z + half.Z)
end

local FIGHTS = {}

-- Lights of the Sunflower Beams. One is good. The others wander, now and then one follows the player, runs along a way
-- that it says before, or shoots where it is two seconds after it said so
function FIGHTS.Beams(world)
	local roll, lights = world.Roll, {}
	for i = 1, 5 do
		local light = somewhere(world, 0.75)
		light.Index, light.Radius, light.GoX, light.GoZ, light.Turn = i, 12, 0, 0, 0
		light.Pulse, light.Rage, light.Chase = roll(4, 14), roll(5, 15), roll(8, 20)
		lights[i] = light
	end
	local good, swap = 1, world.Time + 18
	local start = world.Time
	for _, light in lights do
		light.Pulse += start
		light.Rage += start
		light.Chase += start
	end
	return function(time, tick)
		--they get faster with every level
		local speed = 5 + world.Level * 0.8
		if time >= swap then
			swap = time + 18
			lights[good].Grace = time + 1.5
			good = good % 5 + 1
		end
		local burn = false
		local seen = {}
		for i, light in lights do
			if time >= light.Turn then
				light.Turn = time + roll(2, 5)
				local turn = roll(0, 2 * math.pi)
				light.GoX, light.GoZ = math.cos(turn) * speed, math.sin(turn) * speed
			end
			if i == good then
				light.Chase, light.Rage = math.max(light.Chase, time + 5), math.max(light.Rage, time + 4)
				light.Pulse, light.Path = math.max(light.Pulse, time + 3), nil
			end
			if time >= light.Rage and not light.Path then
				local to_x, to_z = world.Me.X, world.Me.Z
				light.Path = { Start = time + 1, X = light.X, Z = light.Z, ToX = to_x, ToZ = to_z }
				light.Path.Dur = math.max(distance(light, world.Me) / 45, 0.3)
			end
			local path = light.Path
			local chases = false
			if path then
				local part = math.clamp((time - path.Start) / path.Dur, 0, 1)
				light.X, light.Z = path.X + (path.ToX - path.X) * part, path.Z + (path.ToZ - path.Z) * part
				if time > path.Start + path.Dur then
					light.Path, light.Rage = nil, time + roll(9, 18)
				end
			else
				if time >= light.Chase then
					chases = true
					local far = math.max(distance(light, world.Me), 0.1)
					light.GoX = (world.Me.X - light.X) / far * speed * 1.2
					light.GoZ = (world.Me.Z - light.Z) / far * speed * 1.2
					if time >= light.Chase + 6 then
						light.Chase, light.Turn = time + roll(15, 30), 0
					end
				end
				light.X, light.Z = inside(world, light.X + light.GoX * tick, light.Z + light.GoZ * tick)
			end
			table.insert(seen, {
				Index = i,
				X = light.X,
				Z = light.Z,
				VelX = if path then 0 else light.GoX,
				VelZ = if path then 0 else light.GoZ,
				At = time,
				Radius = light.Radius,
				On = true,
				Dark = false,
				Path = if light.Path
					then `{light.Path.Start};{light.Path.X},{light.Path.Z},0;{light.Path.ToX},{light.Path.ToZ},{light.Path.Dur}`
					else nil,
				PulseAt = if i ~= good and time >= light.Pulse - 2 then light.Pulse else nil,
				Chases = chases,
			})
			if i == good then
				continue
			end
			if time >= (light.Grace or 0) and distance(light, world.Me) < light.Radius then
				burn = true
			end
			if time >= light.Pulse then
				world.Hits += if distance(light, world.Me) < 12.5 then 1 else 0
				light.Pulse = time + roll(6, 12)
			end
		end
		world.Burn += if burn then tick else 0
		world.Good = lights[good]
		return { Lights = seen, Good = good }
	end
end

-- Robots: Cogmowers drive through the player, Cogturrets throw a saw at them, Mechsquitos shoot where they are
function FIGHTS.Robots(world)
	local roll = world.Roll
	local robots, shots, saws = {}, {}, {}
	for _ = 1, 3 do
		local mower = somewhere(world, 0.85)
		mower.Kind, mower.Speed, mower.Wait, mower.Ready = "Cogmower", 22, world.Time + roll(0, 2), 0
		table.insert(robots, mower)
	end
	for _ = 1, 2 do
		local turret = somewhere(world, 0.7)
		turret.Kind, turret.Speed, turret.Next, turret.Ready = "Cogturret", 0, world.Time + roll(1, 4), 0
		table.insert(robots, turret)
	end
	local next_shot = world.Time + 2
	return function(time, tick)
		local me = world.Me
		local fx = {}
		for _, robot in robots do
			if robot.Kind == "Cogmower" then
				if not robot.To and time >= robot.Wait then
					local dx, dz = me.X - robot.X, me.Z - robot.Z
					local far = math.max(math.sqrt(dx * dx + dz * dz), 1)
					local x, z = inside(world, robot.X + dx / far * (far + 12), robot.Z + dz / far * (far + 12))
					robot.To = { X = x, Z = z }
				end
				if robot.To and walk(robot, robot.To, robot.Speed * tick) then
					robot.To, robot.Wait = nil, time + roll(0.5, 1.5)
				end
			elseif time >= robot.Next then
				robot.Next = time + roll(2.5, 4)
				local dx, dz = me.X - robot.X, me.Z - robot.Z
				local far = math.max(math.sqrt(dx * dx + dz * dz), 1)
				local saw = {
					From = { X = robot.X, Z = robot.Z },
					To = { X = robot.X + dx / far * 60, Z = robot.Z + dz / far * 60 },
					Start = time,
					End = time + 1.8,
				}
				table.insert(saws, saw)
				table.insert(fx, { Saw = saw })
			end
			if distance(robot, me) < 4.25 and time >= robot.Ready then
				robot.Ready = time + 1.5
				world.Hits += 1
			end
		end
		for i = #saws, 1, -1 do
			local saw = saws[i]
			local part = (time - saw.Start) / (saw.End - saw.Start)
			if part >= 1 then
				table.remove(saws, i)
				continue
			end
			local at = { X = saw.From.X + (saw.To.X - saw.From.X) * part, Z = saw.From.Z + (saw.To.Z - saw.From.Z) * part }
			if not saw.Hit and distance(at, me) < 4 then
				saw.Hit = true
				world.Hits += 1
			end
		end
		if time >= next_shot then
			next_shot = time + roll(1.2, 2.5)
			local shot = { X = me.X, Z = me.Z, At = time + 1 }
			table.insert(shots, shot)
			table.insert(fx, { Shot = shot })
		end
		for i = #shots, 1, -1 do
			local shot = shots[i]
			if time >= shot.At then
				world.Hits += if distance(shot, me) < 10 then 1 else 0
				table.remove(shots, i)
			end
		end
		local seen = {}
		for i, robot in robots do
			seen[i] = { Kind = robot.Kind, X = robot.X, Z = robot.Z, Speed = robot.Speed, To = robot.To, Key = robot }
		end
		return { Robots = seen, Saws = table.clone(saws), Shots = table.clone(shots), FX = fx }
	end
end

-- From the game files: how fast a monster walks, how close it has to be to begin (Target), how long it looks at the
-- player (Aim) and how long until it jumps (Delay), how fast it jumps, for how long and when it turns back (Back), and
-- how close to it the player is hit (Radius)
local KINDS = {
	Ant = { Speed = 8, Target = 20, Radius = 4.5, Aim = 3, Delay = 4, Leap = 50, Back = 0.55, LeapTime = 1.1, Health = 4 },
	["Army Ant"] = { Speed = 9.5, Target = 12, Radius = 7, Aim = 1.3, Delay = 1.8, Leap = 30, Back = 0.25, LeapTime = 0.5, Health = 7 },
	["Fire Ant"] = { Speed = 10, Target = 20, Radius = 4.5, Aim = 3, Delay = 4, Leap = 50, Back = 0.55, LeapTime = 1.1, Health = 5 },
	["Flying Ant"] = { Speed = 16, Target = 20, Radius = 7, Aim = 2.8, Delay = 3.5, Leap = 45, Back = 0.8, LeapTime = 1.8, Health = 5 },
	["Giant Ant"] = { Speed = 8, Target = 20, Radius = 12, Aim = 3, Delay = 4, Leap = 50, Back = 0.55, LeapTime = 1.1, Health = 30 },
	["Stick Bug"] = { Speed = 30, Target = 20, Radius = 15, Aim = 3, Delay = 4, Leap = 50, Back = 0.55, LeapTime = 1.1, Health = 1e9 },
	["Stick Nymph"] = { Speed = 12, Target = 20, Radius = 4.5, Aim = 3, Delay = 4, Leap = 50, Back = 0.55, LeapTime = 1.1, Health = 12 },
	["King Beetle"] = { Speed = 20, Target = 28, Radius = 17, Aim = 2.4, Delay = 3.2, Leap = 60, Back = 0.6, LeapTime = 1.2, Health = 1e9 },
	--it does not aim at anybody: whoever is inside of its radius is hit
	["Tunnel Bear"] = { Speed = 6, Target = 0, Radius = 15, Aim = 1.5, Delay = 2.5, Leap = 5, Back = 0.4, LeapTime = 0.8, Health = 1e9 },
	Snowbear = { Speed = 25, Target = 30, Radius = 13, Aim = 1.75, Delay = 2.75, Leap = 55, Back = 0.4, LeapTime = 0.8, Health = 1e9 },
	["Goo Ghost"] = { Speed = 10, Target = 20, Radius = 4.5, Aim = 3, Delay = 4, Leap = 50, Back = 0.55, LeapTime = 1.1, Health = 12 },
	Ladybug = { Speed = 16, Target = 16, Radius = 10, Aim = 3, Delay = 4, Leap = 40, Back = 0.55, LeapTime = 1.1, Health = 1e9 },
	["Rhino Beetle"] = { Speed = 16, Target = 16, Radius = 10, Aim = 2.8, Delay = 3.5, Leap = 40, Back = 0.6, LeapTime = 1.2, Health = 1e9 },
	Werewolf = { Speed = 25, Target = 30, Radius = 13, Aim = 1.75, Delay = 2.75, Leap = 55, Back = 0.4, LeapTime = 0.8, Health = 1e9 },
	["Mondo Chick"] = { Speed = 12, Target = 20, Radius = 16, Aim = 3, Delay = 4, Leap = 50, Back = 0.55, LeapTime = 1.1, Health = 1e9 },
	["Coconut Crab"] = { Speed = 25, Target = 16, Radius = 25, Aim = 2.8, Delay = 3.5, Leap = 40, Back = 0.6, LeapTime = 1.2, Health = 1e9 },
	["Stump Snail"] = { Speed = 9, Target = 16, Radius = 15, Aim = 2.8, Delay = 3.5, Leap = 40, Back = 0.6, LeapTime = 1.2, Health = 1e9 },
}
local function mob_of(name, world)
	local mob = table.clone(KINDS[name])
	local side = world.Roll(0, 2 * math.pi)
	mob.Name = name
	mob.X, mob.Z = world.Center.X + math.cos(side) * world.Half.X, world.Center.Z + math.sin(side) * world.Half.Z
	return mob
end

--- Mobs that walk after the player. In reach they stand still, look at the player and jump. The code for that is on
--- the server, so there are three ways it can be, by `world.AI`: "delay", they look until they jump to where the player
--- is then. "period", they jump as soon as they have looked long enough. "lock", they look, wait, and jump to where the
--- player was before the waiting
local function mobs_step(world, mobs, time, tick)
	local me, seen = world.Me, {}
	local ai = world.AI or "delay"
	--they stay in their field
	local near_x, near_z = inside(world, me.X, me.Z)
	local out = world.Dead or math.abs(near_x - me.X) + math.abs(near_z - me.Z) > 12
	tick = math.max(tick, TICK_LEAST)
	for i, mob in mobs do
		local x, z = mob.X, mob.Z
		local looks = false
		local dir_x, dir_z = 0, 0
		if mob.Since then
			local since = time - mob.Since
			local jumps = if ai == "period" then mob.Aim else mob.Delay
			local ends = math.max(jumps + mob.LeapTime, mob.Delay)
			looks = since < (if ai == "delay" then mob.Delay else mob.Aim)
			if ai ~= "lock" or looks then
				mob.At = { X = me.X, Z = me.Z }
			end
			if not looks and ai == "lock" then
				local away = math.max(distance(mob, mob.At), 0.01)
				dir_x, dir_z = (mob.At.X - mob.X) / away, (mob.At.Z - mob.Z) / away
			end
			if since >= ends then
				mob.Since, mob.Way, mob.Hit = nil, nil, nil
			elseif since >= jumps and since < jumps + mob.LeapTime then
				if not mob.Way then
					local away = math.max(distance(mob, mob.At), 0.01)
					mob.Way = { X = (mob.At.X - mob.X) / away, Z = (mob.At.Z - mob.Z) / away }
				end
				--half of the time forward, then back again
				local speed = if since < jumps + mob.Back then mob.Leap else -mob.Leap
				mob.X += mob.Way.X * speed * tick
				mob.Z += mob.Way.Z * speed * tick
				if not mob.Hit and distance(mob, me) < mob.Radius and not world.Dead then
					mob.Hit = true
					world.Hits += 1
				end
			end
		elseif not out then
			if mob.Target == 0 and distance(mob, me) < mob.Radius and time >= (mob.Ready or 0) then
				mob.Ready = time + mob.Delay
				world.Hits += 1
			end
			if distance(mob, me) < mob.Target then
				mob.Since, looks = time, true
				mob.At = { X = me.X, Z = me.Z }
			else
				walk(mob, me, mob.Speed * tick)
				mob.X, mob.Z = inside(world, mob.X, mob.Z)
			end
		end
		seen[i] = {
			Name = mob.Name,
			X = mob.X,
			Z = mob.Z,
			VelX = (mob.X - x) / tick,
			VelZ = (mob.Z - z) / tick,
			WalkSpeed = mob.Speed,
			Looks = looks,
			DirX = dir_x,
			DirZ = dir_z,
			Aim = mob.Aim,
			Delay = mob.Delay,
			Leap = mob.Leap,
			LeapTime = mob.LeapTime,
			Back = mob.Back,
			Radius = mob.Radius,
			Target = mob.Target,
			Key = mob,
		}
	end
	return { Mobs = seen }
end
local function nearest_loses(world, mobs, from, by)
	local nearest, far = nil, math.huge
	for i = from, #mobs do
		local away = distance(mobs[i], world.Me)
		if away < far then
			nearest, far = i, away
		end
	end
	if nearest then
		mobs[nearest].Health -= by
		if mobs[nearest].Health <= 0 then
			table.remove(mobs, nearest)
			world.Killed = (world.Killed or 0) + 1
		end
	end
end

function FIGHTS.Ants(world)
	local mobs, next_ant = {}, 0
	local NAMES = { "Ant", "Ant", "Army Ant", "Fire Ant", "Flying Ant", "Giant Ant" }
	return function(time, tick)
		if time >= next_ant then
			next_ant = time + 1.2
			table.insert(mobs, mob_of(NAMES[math.floor(world.Roll(1, 6.99))], world))
		end
		--the bees kill the nearest one
		nearest_loses(world, mobs, 1, 8 * tick)
		return mobs_step(world, mobs, time, tick)
	end
end

--- Mobs that came along from another field
function FIGHTS.Followed(world)
	local mobs = {}
	for i, name in { "Ladybug", "Ladybug", "Rhino Beetle", "Werewolf" } do
		mobs[i] = mob_of(name, world)
	end
	return function(time, tick)
		return mobs_step(world, mobs, time, tick)
	end
end

function FIGHTS.StickBug(world)
	local mobs, next_nymph = { mob_of("Stick Bug", world) }, world.Time + 4
	return function(time, tick)
		if time >= next_nymph then
			next_nymph = time + 6
			table.insert(mobs, mob_of("Stick Nymph", world))
		end
		nearest_loses(world, mobs, 2, 3 * tick)
		return mobs_step(world, mobs, time, tick)
	end
end

--- What a Gummy Beacon calls: five ghosts in a field, and when these are gone five in another one
function FIGHTS.Gummy(world)
	local mobs = {}
	for i = 1, 5 do
		mobs[i] = mob_of("Goo Ghost", world)
	end
	return function(time, tick)
		--only bees that are near fight
		local near_x, near_z = inside(world, world.Me.X, world.Me.Z)
		if near_x == world.Me.X and near_z == world.Me.Z then
			nearest_loses(world, mobs, 1, 2 * tick)
		end
		world.Over = #mobs == 0
		return mobs_step(world, mobs, time, tick)
	end
end

--- One big monster in its field
local function boss(name)
	return function(world)
		local mobs = { mob_of(name, world) }
		if world.Start then
			mobs[1].X, mobs[1].Z = world.Start.X, world.Start.Z
		end
		return function(time, tick)
			return mobs_step(world, mobs, time, tick)
		end
	end
end
FIGHTS.Mondo, FIGHTS.Snail = boss("Mondo Chick"), boss("Stump Snail")
FIGHTS.Boss = boss

-- Coconut Crab, and the coconuts it throws: one where the player stands and some around
function FIGHTS.Crab(world)
	local crab, nuts = boss("Coconut Crab")(world), {}
	local next_nuts = world.Time + 5
	return function(time, tick)
		local seen = crab(time, tick)
		seen.FX = {}
		local near_x, near_z = inside(world, world.Me.X, world.Me.Z)
		if time >= next_nuts and math.abs(near_x - world.Me.X) + math.abs(near_z - world.Me.Z) < 12 then
			next_nuts = time + 7
			for i = 1, 4 do
				local nut = somewhere(world, 1)
				if i == 1 then
					nut.X, nut.Z = world.Me.X, world.Me.Z
				end
				nut.At = time + 2.5 + i * 0.3
				nut.Fall = nut.At - time
				table.insert(nuts, nut)
				table.insert(seen.FX, { Nut = nut })
			end
		end
		for i = #nuts, 1, -1 do
			if time >= nuts[i].At then
				world.Hits += if distance(nuts[i], world.Me) < 20 then 1 else 0
				table.remove(nuts, i)
			end
		end
		seen.Nuts = table.clone(nuts)
		return seen
	end
end

return FIGHTS

-- The fights of tests/world.luau: WORLD_FIGHT=beams, ants, stick, mobs or robots. The script sees them the way the game shows
-- them: attributes of lights, models of monsters, the list of robots and effects. tests/parts/fights.luau moves them.
-- WORLD_DODGE=0 plays without the dodging, WORLD_LEVEL=10 is the level of the lights
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local FIGHTS = luau.load(fs.readFile("tests/parts/fights.luau"), { debugName = "fights" })()

return function(w)
	local kind = process.env.WORLD_FIGHT
	local fight = { On = kind ~= nil, Kind = kind, Hits = 0, Burn = 0, Time = 0, Good = 0, Tokens = 0, Deaths = 0, Runs = 0, Level = 1 }
	if not kind then
		return fight
	end
	local game, body, vector3, PLACES = w.game, w.body, w.vector3, w.PLACES
	local Items = game.import("@s/listeners/state").Items
	rawset(game.player, "GetNetworkPing", game.constant(w.PING))
	w.Config.Set("dodge_attacks", process.env.WORLD_DODGE ~= "0")

	-- what hurts takes health, and it comes back slowly
	local health = 100
	local function hurt(by)
		if body.Dead > 0 then
			return
		end
		health -= by
		if health <= 0 then
			health = 100
			fight.Deaths += 1
			w.die()
		end
	end

	local world = { Time = 0, Me = body, Half = { X = 36, Z = 29 }, Roll = w.roll, Level = 1, Hits = 0, Burn = 0 }
	local step, field
	local function begin(time, name, where)
		field = where
		world.Time, world.Hits, world.Burn, world.Good = time, 0, 0, nil
		world.Center = { X = PLACES[where][1], Z = PLACES[where][3] }
		step = FIGHTS[name](world)
	end

	-- what the server says is known a bit later
	local queue = {}
	local function seen_now(time, seen)
		table.insert(queue, { Time = time, Seen = seen })
		while queue[2] and queue[2].Time <= time - w.PING do
			table.remove(queue, 1)
		end
		return queue[1].Seen
	end

	-- monsters
	local models, root_y = {}, 0
	local function value(name, what)
		local instance = game.valued(name, what)
		rawset(instance, "IsA", game.constant(true))
		return instance
	end
	local function model_of(mob)
		local parts = {
			HumanoidRootPart = game.make("mob root"),
			Target = value("Target", game.player),
			LookAt = value("LookAt", game.player),
			Config = game.make("Config"),
		}
		rawset(parts.HumanoidRootPart, "IsA", game.constant(true))
		local stats = {
			WalkSpeed = mob.WalkSpeed,
			AttackDelay = mob.Delay,
			AttackRadius = 8,
			LungePower = mob.Leap,
			LungeAttackDuration = mob.LeapTime,
		}
		for name, number in stats do
			stats[name] = value(name, number)
		end
		rawset(parts.Config, "FindFirstChild", function(_, name)
			return stats[name]
		end)
		local model = game.make(mob.Name)
		rawset(model, "Name", `{mob.Name} (Lvl 3)`)
		rawset(model, "Parent", game.world)
		rawset(model, "FindFirstChild", function(_, name)
			return if name == "LookAt" and not parts.Aims then nil else parts[name]
		end)
		rawset(model, "FindFirstChildOfClass", function() end)
		rawset(parts.HumanoidRootPart, "Parent", model)
		return { Model = model, Parts = parts, Bucket = if mob.Name == "Stick Bug" then Items.StickBug else Items.Mob }
	end
	local function show_mobs(list)
		local here = {}
		for _, mob in list do
			here[mob.Key] = true
			local shown = models[mob.Key]
			if not shown then
				shown = model_of(mob)
				models[mob.Key] = shown
				shown.Bucket[shown.Model] = true
			end
			rawset(shown.Parts.HumanoidRootPart, "Position", vector3(mob.X, root_y, mob.Z))
			rawset(shown.Parts.HumanoidRootPart, "AssemblyLinearVelocity", vector3(mob.VelX, 0, mob.VelZ))
			shown.Parts.Aims = mob.Aims
		end
		for key, shown in models do
			if not here[key] then
				shown.Bucket[shown.Model] = nil
				rawset(shown.Model, "Parent", false)
				models[key] = nil
			end
		end
	end

	-- robots
	local entities, next_id = {}, 9e6
	local flying = game.import("@s/remotes").FlyingEntitiesByID
	local function show_robots(robots, effects, time)
		for _, robot in robots do
			local shown = entities[robot.Key]
			if not shown then
				next_id += 1
				shown = { ID = next_id, TypeName = robot.Kind, Alive = true, Movespeed = robot.Speed }
				entities[robot.Key] = shown
				flying[next_id] = shown
			end
			shown.Pos = vector3(robot.X, root_y, robot.Z)
			shown.Moving = robot.To ~= nil
			if robot.To then
				shown.PosNext = vector3(robot.To.X, root_y, robot.To.Z)
				shown.MoveDur = 0
				shown.MoveDurGoal = math.sqrt((robot.To.X - robot.X) ^ 2 + (robot.To.Z - robot.Z) ^ 2) / robot.Speed
			end
		end
		rawset(game.world.ServerTime, "Value", time)
		for _, effect in effects do
			w.later(function()
				local saw, shot = effect.Saw, effect.Shot
				if saw then
					w.on_effect("CogSawProjectile", {
						Pos1 = vector3(saw.From.X, root_y, saw.From.Z),
						Pos2 = vector3(saw.To.X, root_y, saw.To.Z),
						EndTime = saw.End,
					})
				else
					w.on_effect("MechsquitoShot", { Pos = vector3(shot.X, root_y, shot.Z), HitTime = shot.At })
				end
			end)
		end
	end
	local function clear()
		step = nil
		table.clear(queue)
		show_mobs({})
		for key, shown in entities do
			shown.Alive = false
			flying[shown.ID] = nil
			entities[key] = nil
		end
	end

	-- lights
	local lights, folder = {}, game.make("SunflowerBeamsAnomaly")
	local folder_values = {}
	rawset(folder, "GetAttribute", function(_, name)
		return folder_values[name]
	end)
	rawset(folder, "GetChildren", function()
		return lights
	end)
	local function show_lights(seen, offset)
		folder_values.Good, folder_values.Level = seen.Good, fight.Level
		for i, light in seen.Lights do
			local shown = lights[i]
			if not shown then
				shown = game.make("Beam")
				rawset(shown, "Name", `Beam{i}`)
				rawset(shown, "GetAttribute", function(self, name)
					return self.Values[name]
				end)
				lights[i] = shown
			end
			rawset(shown, "Values", {
				Pos = vector3(light.X, root_y, light.Z),
				Vel = vector3(light.VelX, 0, light.VelZ),
				At = light.At + offset,
				Radius = light.Radius,
				On = true,
				Dark = false,
				--the time in front is that of the server
				RagePath = if light.Path
					then (light.Path:gsub("^[^;]+", function(start)
						return tostring(tonumber(start) + offset)
					end))
					else nil,
				PulseAt = if light.PulseAt then light.PulseAt + offset else 0,
				Chase = if light.Chases then game.player.UserId else 0,
			})
		end
	end
	if kind == "beams" then
		rawset(game.player, "UserId", 7)
		w.Config.Set("anomaly_farm", true)
		w.Config.Set("anomaly_fields_bl", {})
		local find = rawget(game.world.Happenings, "FindFirstChild")
		rawset(game.world.Happenings, "FindFirstChild", function(self, name)
			if name == "SunflowerBeamsAnomaly" then
				return if step then folder else nil
			end
			return find(self, name)
		end)
	elseif kind == "ants" then
		w.Config.Set("ant", true)
		w.cache.Eggs.AntPass = 9
		local toy = game.world.Toys["Ant Challenge"]
		rawset(toy, "Name", "Ant Challenge")
		rawset(toy.Platform, "Position", vector3(96, 32, 480))
		rawset(toy.Cooldown, "Value", 60)
	elseif kind == "stick" then
		w.Config.Set("stick_bug", true)
	end

	local HOPS = { "Rose Field", "Mushroom Field", "Strawberry Field", "Clover Field", "Sunflower Field" }
	local next_run, ends, hop_at, hops = 60, 0, 0, 0
	local before = 0
	local pressed

	--- `offset` is the time of the server minus the time of this world
	function fight.Step(time, collected, offset)
		root_y = body.Y
		local active = step ~= nil
		if kind == "beams" then
			if not active and time >= next_run then
				ends, next_run = time + 180, time + 330
				fight.Level, world.Level = tonumber(process.env.WORLD_LEVEL) or 1, tonumber(process.env.WORLD_LEVEL) or 1
				fight.Meter = 0
				begin(time, "Beams", "Sunflower Field")
				fight.Runs += 1
				game.fire("SunflowerBeamsAnomalyEvent", { Action = "Start", EndTime = time + offset + 180, Duration = 180 })
			elseif active and time >= ends then
				game.fire("SunflowerBeamsAnomalyEvent", { Action = "End" })
				clear()
				fight.Best = math.max(fight.Best or 0, fight.Level)
			end
		elseif kind == "ants" then
			local now = w.cache.ToyTimes["Ant Challenge"]
			if now and now ~= pressed then
				pressed = now
				if not active then
					w.cache.Eggs.AntPass -= 1
					w.tile("Ant Challenge", 300, 1)
					begin(time, "Ants", "Ant Field")
					ends = time + 300
					fight.Runs += 1
				end
			elseif active and time >= ends then
				clear()
			end
		elseif kind == "stick" then
			if not active and time >= next_run then
				ends, next_run = time + 600, time + 700
				hop_at = time
				fight.Runs += 1
				hops = 0
			end
			if time < ends and time >= hop_at then
				clear()
				hops += 1
				hop_at = time + 100
				local where = HOPS[(fight.Runs + hops) % #HOPS + 1]
				begin(time, "StickBug", where)
				game.fire("StickBugEvent", if hops == 1
					then { Action = "Start", TimeLeft = ends - time, Score = 0, Target = where }
					else { Action = "UpdateTarget", Target = where, Level = hops })
			elseif active and time >= ends then
				clear()
				game.fire("StickBugEvent", { Action = "Close" })
			end
		elseif kind == "mobs" then
			if not active and time >= next_run and w.here() == "Pepper Patch" then
				ends, next_run = time + 90, time + 120
				fight.Runs += 1
				begin(time, "Followed", "Pepper Patch")
			elseif active and time >= ends then
				clear()
			end
		elseif kind == "robots" then
			local now_in = w.here()
			local round = game.import("@s/state").Task1
			local fighting = now_in and round and round.Name == "rbc"
			if active and field ~= now_in and time > ends then
				clear()
			elseif not active and fighting then
				begin(time, "Robots", now_in)
				ends = time + 5
				fight.Runs += 1
			elseif fighting then
				ends = time + 5
			end
		end
		if not step then
			before = collected
			return
		end

		local hits, burn = world.Hits, world.Burn
		local there = w.here() == field and body.Dead <= 0
		world.Dead = body.Dead > 0
		local seen = step(time, w.TICK)
		local late = seen_now(time, seen)
		if late.Mobs then
			show_mobs(late.Mobs)
		elseif late.Lights then
			show_lights(late, offset)
		elseif late.Robots then
			show_robots(late.Robots, seen.FX, time)
		end
		if world.Dead then
			world.Hits, world.Burn = hits, burn
		end
		if world.Hits > hits then
			fight.Hits += world.Hits - hits
			hurt((world.Hits - hits) * 30)
			w.log(`HIT in {field}, health {health // 1}`)
		end
		if world.Burn > burn then
			fight.Burn += world.Burn - burn
			hurt((world.Burn - burn) * 20)
		end
		health = math.min(health + 2 * w.TICK, 100)
		if body.Dead <= 0 then
			rawset(w.humanoid, "Health", health)
		end
		fight.All = (fight.All or 0) + w.TICK
		if there then
			fight.Time += w.TICK
			fight.Tokens += collected - before
			local light = world.Good
			if light and (light.X - body.X) ^ 2 + (light.Z - body.Z) ^ 2 < light.Radius ^ 2 then
				fight.Good += w.TICK
				fight.Meter += w.TICK
				if fight.Meter > 12 then
					fight.Meter = 0
					fight.Level += 1
					world.Level = fight.Level
				end
			end
		end
		before = collected
	end

	function fight.Check(expect)
		--what it was in several games with the dodging, and without it: beams 3.5 to 4.6 s and 22 to 28 s in red light,
		--ants 0.4 to 2.1 and 0.4 to 4 hits, Stick Bug 0.4 to 1.1 and 1.7 to 2.9, mobs 0.2 to 0.8 and 1.3 to 3.8, robots
		--9 to 15 and 41 to 47
		local MOST = { beams = 1.5, ants = 3, stick = 2, mobs = 1.6, robots = 25 }
		local minutes = math.max(fight.Time / 60, 0.1)
		local hits = fight.Hits / minutes
		expect(fight.Runs > 0 and minutes > 2, `{kind}: it was not there`)
		expect(hits <= MOST[kind], string.format("%s: %.1f hits a minute", kind, hits))
		if kind == "beams" then
			expect(fight.Burn / minutes < 9, string.format("%.1f s a minute in red light", fight.Burn / minutes))
			expect(fight.Good / fight.Time > 0.25, "it did not stay in the good light")
			expect(fight.Deaths <= 1, `it died {fight.Deaths} times`)
		end
		if kind ~= "robots" then
			expect(fight.Time / fight.All > 0.6, `{kind}: it was there for {fight.Time // 1} of {fight.All // 1} s`)
		end
	end

	function fight.Text()
		local minutes = math.max(fight.Time / 60, 0.1)
		return string.format(
			"fight %s: %d times, there for %.0f%% of it, %.1f hits a minute, %.1f s burning a minute, %d deaths, %.0f tokens a minute%s%s",
			kind,
			fight.Runs,
			fight.Time / math.max(fight.All or 1, 1) * 100,
			fight.Hits / minutes,
			fight.Burn / minutes,
			fight.Deaths,
			fight.Tokens / minutes,
			if kind == "beams"
				then string.format(", in the good light %.0f%%, level %d", fight.Good / math.max(fight.Time, 1) * 100, math.max(fight.Best or 0, fight.Level))
				else "",
			if world.Killed then `, {world.Killed} killed` else ""
		)
	end
	return fight
end

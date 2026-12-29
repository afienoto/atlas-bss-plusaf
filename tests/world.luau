-- Run from the repo root with lune run tests/world.luau, or one of them with
-- lune run tests/boot.luau world [minutes] [seed] [red or all] [Micro-Converters], and WORLD_LOG=1 for every step
-- A small made up Bee Swarm Simulator for the whole script: the character really walks on the points of the real
-- map, the bag fills in fields and gets empty at the hive, Precise targets, tokens, flames, stars and boosts come
-- and go, and the player dies now and then. Numbers like pollen are made up, so this finds things that get stuck
-- or fall over each other, not how much honey there is.
local fs = require("@lune/fs")
local luau = require("@lune/luau")

local TICK = 1 / 20
-- about where the fields are, their height comes from the points of the map
local PLACES = {
	["Sunflower Field"] = { -209, 4, 170 },
	["Dandelion Field"] = { -30, 4, 220 },
	["Mushroom Field"] = { -90, 4, 110 },
	["Blue Flower Field"] = { 147, 4, 100 },
	["Clover Field"] = { 157, 33, 196 },
	["Strawberry Field"] = { -178, 20, -10 },
	["Spider Field"] = { -44, 20, -5 },
	["Bamboo Field"] = { 130, 20, -20 },
	["Pineapple Patch"] = { 256, 68, -207 },
	["Stump Field"] = { 425, 96, -175 },
	["Cactus Field"] = { -190, 68, -101 },
	["Pumpkin Patch"] = { -189, 68, -185 },
	["Pine Tree Forest"] = { -329, 68, -187 },
	["Rose Field"] = { -327, 20, 130 },
	["Mountain Top Field"] = { 77, 176, -165 },
	["Coconut Field"] = { -255, 72, 464 },
	["Pepper Patch"] = { -488, 124, 536 },
}
local HIVE = { -113, 5, 330 }

local process = require("@lune/process")
-- started by itself it plays a few of them, boot.luau has the rest of the game
if debug.info(1, "s") ~= '[string "world"]' then
	for _, how in { "25 1", "25 2 red 5", "10 3 all" } do
		local result = process.exec("lune", { "run", "tests/boot.luau", "world", table.unpack(how:split(" ")) })
		print(result.stdout:match("[^\n]*") or "")
		assert(result.ok, result.stdout .. result.stderr)
	end
	print("World tests passed")
	process.exit(0)
end

return function(game)
	local import, valued, report = game.import, game.valued, game.report
	local vector3 = game.roblox.Vector3.new
	local State, Config = import("@s/state"), import("@s/core/config")
	local Items, Manager = import("@s/listeners/state").Items, import("@s/core/manager")
	local Remotes, Field = import("@s/remotes"), import("@s/movement/field")
	local tiles, cache, stats = game.tiles, game.cache, game.stats

	local seed = game.seed * 7919
	local function roll(from, to)
		seed = (seed * 1103515245 + 12345) % 2147483648
		return from + (to - from) * (seed // 65536 % 10000) / 10000
	end

	-- the map
	local points, cells = {}, {}
	do
		local mesh = luau.load(fs.readFile("src/movement/pathfinding/mesh_data/waypoints.luau"), {
			environment = {
				Vector3 = {
					new = function(x, y, z)
						return { x, y, z }
					end,
				},
				require = function()
					return {}
				end,
			},
		})()
		for _, point in mesh do
			table.insert(points, point)
			local key = `{point[1] // 30},{point[3] // 30}`
			cells[key] = cells[key] or {}
			table.insert(cells[key], point)
		end
	end
	local function height_at(x, y, z)
		local best, best_y = math.huge, y
		for i = -1, 1 do
			for j = -1, 1 do
				for _, point in cells[`{x // 30 + i},{z // 30 + j}`] or {} do
					local dx, dy, dz = point[1] - x, (point[2] - y) * 1.5, point[3] - z
					local far = dx * dx + dy * dy + dz * dz
					if far < best then
						best, best_y = far, point[2]
					end
				end
			end
		end
		return best_y
	end
	local zones = game.world.FlowerZones
	for name, place in PLACES do
		rawset(zones[name], "Position", vector3(place[1], place[2], place[3]))
		rawset(zones[name], "Size", vector3(80, 2, 90))
	end
	Field.Load()

	-- the player
	local humanoid, root, character = State.Humanoid, State.Root, State.Character
	local types = game.env.Enum.HumanoidStateType
	local body = { X = HIVE[1], Y = HIVE[2], Z = HIVE[3], WalkX = 0, WalkZ = 0, Air = 0, Landed = 0, Dead = 0 }
	rawset(humanoid, "Health", 100)
	rawset(humanoid, "WalkSpeed", 34)
	rawset(humanoid, "JumpPower", 65)
	rawset(humanoid, "HipHeight", 2)
	rawset(humanoid, "Jump", false)
	rawset(humanoid, "Move", function(_, direction)
		body.WalkX, body.WalkZ = direction.X, direction.Z
	end)
	rawset(humanoid, "GetState", function()
		return if body.Air > 0 then types.Freefall elseif body.Landed > 0 then types.Landed else types.Running
	end)
	rawset(character, "FindFirstChild", function(_, name)
		--no glider is open, everything that is worn is there
		return if name == "Glider" then nil else game.make(name)
	end)
	local function put()
		rawset(root, "Position", vector3(body.X, body.Y, body.Z))
	end
	put()
	rawset(game.player, "SpawnPos", valued("SpawnPos", game.roblox.CFrame.new(HIVE[1], HIVE[2], HIVE[3])))
	local hive = game.make("hive")
	local phase = valued("Phase", "Idle")
	rawset(hive, "Phase", phase)
	rawset(hive, "Platform", valued("Platform", game.make("platform")))
	rawset(hive, "GetAttribute", game.constant(nil))
	rawset(hive, "FindFirstChild", function(self, name)
		return self[name]
	end)
	rawset(game.player, "Honeycomb", valued("Honeycomb", hive))
	rawset(stats.Capacity, "Value", 1e6)
	rawset(stats.Pollen, "Value", 0)

	local function hive_distance()
		return math.sqrt((body.X - HIVE[1]) ^ 2 + (body.Z - HIVE[3]) ^ 2)
	end
	-- no window is open
	local screen_gui = game.player.PlayerGui.ScreenGui
	for _, name in { "NPC", "MinigameLayer", "RewardsPopUp", "RoboPartyInfo" } do
		rawset(screen_gui[name], "Visible", false)
	end
	rawset(screen_gui.ChallengeInfo.SBChallengeInfo, "Visible", false)

	local presses, pressed_with = {}, 0
	Remotes.Button = function(kind, text, _, object)
		if text then
			if kind == "Toys" then
				local name = rawget(object, "Name") or tostring(object)
				return "Use", if (cache.ToyTimes[name] or -1e9) + 2700 > game.now() then "Red" else nil
			end
			return "Use", nil
		end
		presses[kind] = (presses[kind] or 0) + 1
		if kind == "Hives" and hive_distance() < 12 then
			rawset(phase, "Value", "Converting")
			pressed_with = stats.Pollen.Value
		elseif kind == "Toys" then
			cache.ToyTimes[rawget(object, "Name") or tostring(object)] = game.now()
		end
		return nil
	end

	-- items work at once
	local BUFFS = import("@s/features/boost_core").Seconds
	local names = import("@s/features/boost_mode").Items
	local used, star_micros = {}, 0
	Remotes.Event = setmetatable({}, {
		__index = function(_, name)
			return function(data)
				if name ~= "PlayerActivesCommand" then
					return nil
				end
				local item = data.Name
				local egg = names[item] or item
				if (cache.Eggs[egg] or 0) > 0 then
					cache.Eggs[egg] -= 1
					used[item] = (used[item] or 0) + 1
					cache.PlayerActiveTimes[item] = game.now()
					if BUFFS[item] then
						tiles[item] = {
							TimerStart = game.now(),
							TimerDur = BUFFS[item],
							Combo = 1,
							Obj = game.make("tile"),
						}
					elseif item == "Micro-Converter" then
						star_micros += if tiles["Scorching Star Aura"] then 1 else 0
						rawset(stats.Honey, "Value", stats.Honey.Value + stats.Pollen.Value)
						rawset(stats.Pollen, "Value", 0)
					end
				end
				return nil
			end
		end,
	})

	-- what the server sends goes through the functions of the script that listen to it
	local function hook_of(name)
		for _, hook in game.hooks do
			if debug.info(hook, "s"):find(name, 1, true) then
				return hook
			end
		end
		error(`nothing listens for {name}`)
	end
	local on_effect, on_token = hook_of("functions/particles"), hook_of("functions/tokens")
	local function tile(name, seconds, stacks)
		tiles[name] = { TimerStart = game.now(), TimerDur = seconds, Combo = stacks, Obj = game.make("tile") }
	end
	local function stacks_of(name)
		local buff = tiles[name]
		return if buff and buff.TimerStart + buff.TimerDur > game.now() then buff.Combo or 1 else 0
	end

	-- the options of the ready-made config, like a player has them
	for id, value in import("@s/features/preset_config").Options() do
		Config.Set(id, value)
	end
	cache.Collectors, cache.EquippedSprinkler = { "Dark Scythe" }, "The Supreme Saturator"
	for _, item in { "RedExtract", "Glue", "Enzymes", "Oil", "Glitter", "SmoothDice" } do
		cache.Eggs[item] = 30
	end
	-- everything on finds tasks that fight each other or never end
	if game.everything then
		local session = import("@s/utils/constants/session_options")
		for id, default in Config.Defaults do
			if type(default) == "boolean" and not session[id] and id ~= "battery_saver" then
				Config.State[id] = true
				Config.RunAction(id, true, false)
			end
		end
		for _, id in
			{ "convert_reset", "follow_sprinkler_only", "convert_field", "enable_websocket", "webhook", "rbc_enabled" }
		do
			Config.State[id] = false
			Config.RunAction(id, false, true)
		end
	end
	if game.micros > 0 then
		cache.Eggs["Micro-Converter"] = game.micros
		Config.Set("convert_micro_keep", 2)
		Config.Set("convert_instant", true)
		Config.Set("convert_allowed_instants", { ["Micro Converter"] = true })
	end
	Config.Set("field", "Pepper Patch")
	Config.Set("autofarm", true)
	table.clear(State.Context)

	game.start()

	-- playing
	local ids, targets, tokens, past = 0, {}, {}, {}
	local next_targets, next_token, next_flame, star_at = 5, 1, 2, 70
	local seen, hit, collected, bags, deaths, stars, resets, empty_trips = 0, 0, 0, 0, 0, 0, 0, 0
	local wakes, still_since, last_x, last_z = {}, 0, body.X, body.Z
	local longest_still, still_task = 0, ""
	local share = { field = 0, hive = 0, way = 0 }
	local tasks = {}
	local total = game.minutes * 60
	local started = game.now()
	local boost_started, honey_from = false, stats.Honey.Value
	local death_every, deaths_at = 800, 800
	local detour, prepared_at, boost_over = 0, nil, false
	local flames, in_star, near_flames, flame_count = {}, 0, 0, 0
	local precision_sum = 0
	local turns, turn_x, turn_z, before_x, before_z, star_hits = 0, 0, 0, body.X, body.Z, 0
	local last_name = ""

	-- everything that happens, for looking into it: WORLD_LOG=1
	local function log(text)
		if process.env.WORLD_LOG then
			local time = game.now() - started
			print(string.format("%3d:%04.1f (%d %d %d) %s", time // 60, time % 60, body.X, body.Y, body.Z, text))
		end
	end
	local notify = State.Notify
	local event = State.Console.Event
	State.Console.Event = function(kind, text)
		log(`{kind}: {text}`)
		return event(kind, text)
	end
	State.Notify = function(title, text, options)
		log(`NOTIFY {title}: {text}`)
		return notify(title, text, options)
	end

	local function here()
		return Field.Find(vector3(body.X, body.Y, body.Z))
	end

	for tick = 1, total / TICK do
		game.pass(TICK)
		local now = game.now()
		local time = now - started

		-- walking
		if body.Dead > 0 then
			body.Dead -= TICK
			if body.Dead <= 0 then
				body.X, body.Y, body.Z = HIVE[1], HIVE[2], HIVE[3]
				rawset(humanoid, "Health", 100)
			end
		else
			local speed = humanoid.WalkSpeed
			body.X += body.WalkX * speed * TICK
			body.Z += body.WalkZ * speed * TICK
			--the controls of the game stop the character in every frame nobody moves it
			body.WalkX, body.WalkZ = 0, 0
			if tick % 4 == 0 then
				body.Y = height_at(body.X, body.Y, body.Z)
			end
			body.Air = math.max(body.Air - TICK, 0)
			body.Landed = math.max(body.Landed - TICK, 0)
			if rawget(humanoid, "Jump") == true then
				rawset(humanoid, "Jump", false)
				body.Air, body.Landed = 0.5, 0.6
			end
			if humanoid.Health == 0 then
				log("the script resets the character")
				resets += 1
				body.Dead = 5
			end
		end
		put()
		past[tick % 40] = { body.X, body.Z }

		-- pollen and honey
		local field = here()
		if body.Dead <= 0 and field and field == State.FieldName then
			rawset(
				stats.Pollen,
				"Value",
				math.min(stats.Pollen.Value + 1e6 / 150 * (if tiles["Scorching Star Aura"] then 3 else 1) * TICK, 1e6)
			)
			share.field += TICK
			precision_sum += stacks_of("Precision") * TICK
		elseif hive_distance() < 15 then
			share.hive += TICK
		else
			share.way += TICK
		end
		if phase.Value ~= "Idle" then
			local part = math.min(stats.Pollen.Value, 1e6 / 25 * TICK)
			rawset(stats.Pollen, "Value", stats.Pollen.Value - part)
			rawset(stats.Honey, "Value", stats.Honey.Value + part)
			if stats.Pollen.Value <= 0 or hive_distance() > 30 then
				bags += if stats.Pollen.Value <= 0 then 1 else 0
				empty_trips += if pressed_with < 1e5 then 1 else 0
				log(`BAG {math.floor(pressed_with)} done, {math.floor(stats.Pollen.Value)} left`)
				rawset(phase, "Value", "Idle")
			end
		end

		-- three targets of a bee, seen by the server a bit later and only a few times a second
		if time >= next_targets and field then
			next_targets = time + roll(4, 9)
			ids += 1
			log(`TARGETS {ids}`)
			local group = ids
			for i = 1, 3 do
				local pos = vector3(
					math.clamp(body.X + roll(-26, 26), PLACES[field][1] - 32, PLACES[field][1] + 32),
					body.Y,
					math.clamp(body.Z + roll(-26, 26), PLACES[field][3] - 36, PLACES[field][3] + 36)
				)
				ids += 1
				seen += 1
				targets[ids] = { Pos = pos, End = now + 4, Group = group }
				on_effect("LocalTargetPracticeBeam", {
					Action = "Make",
					Player = game.player,
					Pos = pos,
					ID = ids,
					FEID = group,
					Mark = i == 3,
				})
			end
		end
		if tick % 4 == 0 then
			local old = past[(tick - 3) % 40] or past[tick % 40]
			for id, target in targets do
				if target.End < now then
					if not target.Touched then
						log(
							`MISSED {id} of {target.Group}, {math.floor(
								math.sqrt((target.Pos.X - body.X) ^ 2 + (target.Pos.Z - body.Z) ^ 2)
							)} studs away`
						)
					end
					targets[id] = nil
				elseif not target.Touched and (target.Pos.X - old[1]) ^ 2 + (target.Pos.Z - old[2]) ^ 2 < 18 then
					target.Touched = true
					hit += 1
					star_hits += if tiles["Scorching Star Aura"] then 1 else 0
					log(`HIT {id} of {target.Group}, {string.format("%.1f", 4 - (target.End - now))} s`)
					on_effect("LocalTargetPracticeBeam", { Action = "Touch", Player = game.player, ID = id })
					local open = 0
					for _, other in targets do
						open += if other.Group == target.Group and not other.Touched then 1 else 0
					end
					if open == 0 then
						tile("Precision", 60, math.min(stacks_of("Precision") + 1, 10))
					end
				end
			end
		end

		-- tokens
		if time >= next_token and field then
			next_token = time + roll(0.4, 1.4)
			ids += 1
			local names = { "1442859163", "1629649299", "65867881", "1472135114", "8173559749" }
			local pos = vector3(body.X + roll(-25, 25), body.Y, body.Z + roll(-25, 25))
			tokens[ids] = { Pos = pos, End = now + 8 }
			on_token("Spawn", {
				ID = ids,
				Pos = pos,
				Dur = 8,
				Icon = `rbxassetid://{names[math.floor(roll(1, 5.99))]}`,
			})
		end
		for id, token in tokens do
			if token.End < now then
				tokens[id] = nil
			elseif (token.Pos.X - body.X) ^ 2 + (token.Pos.Z - body.Z) ^ 2 < 20 then
				tokens[id] = nil
				collected += 1
				on_token("Collect", { ID = id })
			end
		end

		-- flames and the star
		if time >= next_flame and field then
			next_flame = time + roll(0.5, 2)
			local flame = vector3(body.X + roll(-20, 20), body.Y, body.Z + roll(-20, 20))
			flames[flame] = now + 4
			on_effect("LocalFlames", { PID = 7, P = flame, T = 4 })
			tile("Flame Heat", 20, 1)
		end
		--a star grows near flames
		local near = 0
		for flame, ends in flames do
			if ends < now then
				flames[flame] = nil
			elseif (flame.X - body.X) ^ 2 + (flame.Z - body.Z) ^ 2 <= 225 then
				near += 1
			end
		end
		if tiles["Scorching Star Aura"] and field then
			in_star += TICK
			near_flames += if near > 0 then TICK else 0
			flame_count += near * TICK
		end
		--quick turns: the direction changed by more than 90 degrees although nothing was reached
		local way_x, way_z = body.X - before_x, body.Z - before_z
		if way_x * turn_x + way_z * turn_z < -0.5 then
			turns += 1
		end
		if way_x * way_x + way_z * way_z > 0.2 then
			turn_x, turn_z = way_x, way_z
		end
		before_x, before_z = body.X, body.Z

		if time >= star_at then
			star_at = time + 110
			stars += 1
			tile("Scorching Star Aura", 45, math.floor(roll(80, 250)))
		end
		for name, buff in tiles do
			if buff.TimerStart + buff.TimerDur < now then
				tiles[name] = nil
				if name == "Scorching Star Aura" then
					rawset(stats.Honey, "Value", stats.Honey.Value + stats.Pollen.Value)
					rawset(stats.Pollen, "Value", 0)
				end
			end
		end

		-- a death now and then
		if time >= death_every and body.Dead <= 0 then
			death_every += deaths_at
			deaths += 1
			rawset(humanoid, "Health", 0)
			State.Context.Cancelled = true
			State.SprinklersField = nil
			body.Dead = 5
		end

		-- the player starts a boost after six minutes
		if not boost_started and time > 360 then
			boost_started = true
			Config.State.boost_length = 5
			local ok, text = import("@s/features/boost_mode").Start("Easy")
			if not ok then
				report("world", `the boost did not start: {text}`)
			end
		end

		-- the script
		for i = 1, #game.background do
			local thread = game.background[i]
			if coroutine.status(thread) ~= "suspended" then
				continue
			end
			local wake = wakes[thread]
			if wake == "respawn" and body.Dead > 0 or type(wake) == "number" and wake > now then
				continue
			end
			local ok, wanted = coroutine.resume(thread, TICK)
			if not ok then
				report("world", wanted)
			end
			wakes[thread] = if wanted == "respawn" then wanted elseif type(wanted) == "number" then now + wanted else nil
		end

		-- standing around
		local task1, task2 = State.Task1, State.Task2
		local name = `{if task1 then task1.Name else "none"}/{if task2 then task2.Name else "none"}`
		tasks[name] = (tasks[name] or 0) + TICK
		if name ~= last_name then
			last_name = name
			log(name)
		end
		if (body.X - last_x) ^ 2 + (body.Z - last_z) ^ 2 > 9 or phase.Value ~= "Idle" or body.Dead > 0 then
			last_x, last_z, still_since = body.X, body.Z, time
		elseif time - still_since > longest_still then
			longest_still, still_task = time - still_since, `{name} at {time // 60}:{time % 60 // 1} {State.StatusText}`
		end
		if process.env.WORLD_LOG and time - still_since > 20 and tick % 400 == 0 then
			for _, thread in game.background do
				local trace = debug.traceback(thread)
				if trace:find("tasks:", 1, true) or trace:find("tasks/init", 1, true) then
					log(`STUCK {trace:gsub("\n", " < "):sub(1, 600)}`)
				end
			end
		end
		local boost = import("@s/features/boost_mode").Current()
		if boost and boost.Phase == "Booster" and field == "Pepper Patch" and phase.Value == "Idle" then
			--it was at the hive before this, and the booster is on the way
			detour += TICK
		elseif boost and boost.Phase == "Boost" then
			prepared_at = prepared_at or time
		elseif boost_started and not boost then
			boost_over = true
		end
	end

	local spent = {}
	for name, seconds in tasks do
		table.insert(spent, { name, seconds })
	end
	table.sort(spent, function(a, b)
		return a[2] > b[2]
	end)
	print(
		string.format(
			"%d minutes: %d%% field, %d%% hive, %d%% way, %d bags, %d of %d targets, %d tokens, %d stars, %d deaths, %d resets, %d trips for nothing, %.1fM honey",
			game.minutes,
			share.field / total * 100,
			share.hive / total * 100,
			share.way / total * 100,
			bags,
			hit,
			seen,
			collected,
			stars,
			deaths,
			resets,
			empty_trips,
			(stats.Honey.Value - honey_from) / 1e6
		)
	)
	print(
		string.format(
			"in stars: %d%% near flames, %.2f flames, %d targets; %.1f quick turns a minute",
			near_flames / math.max(in_star, 1) * 100,
			flame_count / math.max(in_star, 1),
			star_hits,
			turns / game.minutes
		)
	)
	print(`longest stand still {math.floor(longest_still)} s in {still_task}`)
	local parts = {}
	for i = 1, math.min(#spent, 9) do
		parts[i] = `{spent[i][1]} {math.floor(spent[i][2] / total * 100 + 0.5)}%`
	end
	print(table.concat(parts, ", "))
	print(import("@s/features/farm_check").Text())

	local Errors = import("@s/core/errors")
	if Errors.Count() > 0 then
		report("world", Errors.Text())
	end
	local function expect(fine, what)
		if not fine then
			report("world", what)
		end
	end
	expect(share.field > 0 and collected > 0, "nothing was farmed")
	if not game.everything then
		expect(share.field / total > 0.8, `only {math.floor(share.field / total * 100)}% of the time in the field`)
		expect(empty_trips <= 1, `{empty_trips} trips to the hive with an empty bag`)
		expect(resets == 0, `the script reset the character {resets} times`)
		expect(longest_still < 30, `it stood still for {math.floor(longest_still)} s in {still_task}`)
		expect(precision_sum / share.field > 7, string.format("Precision was only x%.1f", precision_sum / share.field))
		expect(boost_over, "the boost never ended")
		expect(detour < 3, `{math.floor(detour)} s in the field before the way to the booster`)
		expect(prepared_at and prepared_at < 540, `the boost was ready after {(prepared_at or 0) - 360} s`)
		if game.micros > 0 then
			local left = cache.Eggs["Micro-Converter"]
			expect(left == 2, `{left} Micro-Converters are left, 2 are kept`)
			expect(star_micros > 0, "no Micro-Converter was used in a star")
		end
	end
	return true
end

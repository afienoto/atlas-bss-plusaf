-- Run from the repo root with lune run tests/world.luau, or one of them with
-- lune run tests/boot.luau world [minutes] [seed] [red or all] [Micro-Converters], and WORLD_LOG=1 for every step
-- A small made up Bee Swarm Simulator for the whole script: the character really walks on the points of the real
-- map, the bag fills in fields and gets empty at the hive, Precise targets, tokens, flames, stars and boosts come
-- and go, and the player dies now and then. Numbers like pollen are made up, so this finds things that get stuck
-- or fall over each other, not how much honey there is.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local task = require("@lune/task")

-- other phones and hives: WORLD_FPS=10, WORLD_SPEED=60, WORLD_STAR=0 for a hive without stars, WORLD_LOBS=0 for
-- no lobs, or how many are thrown in a minute, WORLD_TARGETS=2.5 for how long Precise targets stay and WORLD_SPREAD=40 for how far away, WORLD_STAND=1
-- for only what is in a mark. WORLD_SERVER=0.2 is how often the server looks where the player is, WORLD_GROW how much a
-- flame makes a star grow in a second, WORLD_TOKENS how many tokens come in one, WORLD_PRACTICE how many of 100 of them
-- bring targets
local function setting(name, default)
	return tonumber(process.env[name]) or default
end
local TARGET_SECONDS, SPREAD = setting("WORLD_TARGETS", 4), setting("WORLD_SPREAD", 26)
local REACH_SQ = setting("WORLD_REACH", 4.25) ^ 2
local TICK = 1 / setting("WORLD_FPS", 20)
-- in frames: how often the server looks at the player, and how far behind it is
-- WORLD_PHONE=1 is what a phone really gets: what the server says comes later, it sees the player later, the
-- targets are all over the field and the bee shoots before they are gone. This is close to what reports say.
local PHONE = setting("WORLD_PHONE", 0) == 1
local PING = setting("WORLD_PING", if PHONE then 0.12 else 0)
local SHOT = if PHONE then 0.3 else 0
-- how often the server looks where the player is
local SERVER_EVERY = math.max(math.round(setting("WORLD_SERVER", if PHONE then 0.1 else 0.2) / TICK), 1)
local SERVER_LAG = math.max(math.round(((if PHONE then 0.1 else 0.15) + PING) / TICK), 1)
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
	["Ant Field"] = { 84, 30, 518 },
}
local HIVE = { -113, 5, 330 }

-- started by itself it plays a few of them, boot.luau has the rest of the game
if debug.info(1, "s") ~= '[string "world"]' then
	local slow_phone = { WORLD_FPS = "10", WORLD_STAR = "0" }
	local worlds = {
		"25 1",
		"25 2 red 5",
		"25 5 max",
		"10 3 all",
		"27 6 chaos",
		"27 7 chaos",
		"25 8 slow",
		"40 9 busy",
		"16 3 anomaly",
		"25 4 phone",
		"15 3 windy",
		"15 2 puff",
		"15 2 vicious",
		"12 2 mobs",
		"45 4 planters",
		"14 3 loot",
		"40 4 balloon",
		"40 4 rbc",
		"12 3 beams",
		"12 3 ants",
		"12 3 stick",
		"12 3 followed",
		"14 3 rbc robots",
		"14 3 mondo",
		"14 3 crab",
		"12 4 stick still",
		"14 3 mondo period",
		"12 3 followed lock",
		"7 3 gummy",
		"8 4 beetle",
		"7 4 bear",
		"20 5 red medium items",
		"15 1 red maker",
		"12 2 red pressed",
		"11 1 red own",
		"11 2 red few",
		"7 3 red unseen",
		"15 4 red ready",
		"7 1 red free",
		"4 2 red sent",
		"14 5 red real",
	}
	local phone = {
		WORLD_PHONE = "1",
		WORLD_SPEED = "30",
		WORLD_TARGETS = "2.5",
		WORLD_GUIDE = "1",
		WORLD_REAL = "1",
		WORLD_COMBO = "120",
	}
	--a boost with Gumdrops, Coconuts and Cloud Vials turned on
	local items = table.clone(phone)
	items.WORLD_BAG = "1500"
	items.WORLD_SET = "boost_gumdrops=true;boost_gumdrops_most=60;boost_coconuts=true;boost_coconuts_at=20;boost_coconuts_most=10;boost_clouds=true;boost_clouds_most=4"
	--bees are changed at the hive, by the switch and by the button
	local maker, pressed = table.clone(phone), table.clone(phone)
	maker.WORLD_MAKER, maker.WORLD_SET = "auto", "errands_stay=3;maker_treats=true;maker_bees=12"
	pressed.WORLD_MAKER = "press"
	--a boost the player makes, and the free challenge of Stick Bug
	local function own(kind, set)
		return {
			WORLD_PHONE = "1",
			WORLD_REAL = "1",
			WORLD_SPEED = "46",
			WORLD_TARGETS = "2.5",
			WORLD_PRESET = "Red Boost",
			WORLD_WATCH = kind,
			WORLD_SET = set,
		}
	end
	--close to the first report of the real game (v2.13.0): walk speed 46, 41% of the targets, stars of 173
	local like = own(nil, "errands_stay=45;precise_mark_stand=true;honey_tokens=true;face_fires=true")
	like.WORLD_BOOST, like.WORLD_BAG, like.WORLD_GROW, like.WORLD_SERVER = "0", "2500", "1.6", "0.17"
	like.WORLD_COMBO = "120"
	like.WORLD_TOKENS, like.WORLD_PRACTICE, like.WORLD_FPS, like.WORLD_LEAST = "3", "7", "30", "45"
	local function free(kind, stay)
		return {
			WORLD_PHONE = "1",
			WORLD_REAL = "1",
			WORLD_BOOST = "0",
			WORLD_PRESET = "Red Farm",
			WORLD_STICK = kind,
			WORLD_SET = `errands_stay={stay};stick_start=true;stick_bug=true;toys_enabled=false;planters_enabled=false;boosters_enabled=false`,
		}
	end
	local windy = { WORLD_PHONE = "1", WORLD_SPEED = "30", WORLD_REAL = "1", WORLD_BOSS = "1" }
	local puff = { WORLD_PHONE = "1", WORLD_SPEED = "30", WORLD_REAL = "1", WORLD_PUFF = "1" }
	local vicious = { WORLD_PHONE = "1", WORLD_SPEED = "30", WORLD_REAL = "1", WORLD_VICIOUS = "1" }
	local followed = { WORLD_PHONE = "1", WORLD_SPEED = "30", WORLD_REAL = "1", WORLD_MOBS = "1" }
	local planted = { WORLD_PHONE = "1", WORLD_REAL = "1", WORLD_PLANTERS = "1", WORLD_PRESET = "Red Farm", WORLD_SET = "errands_stay=8" }
	local looting = { WORLD_PHONE = "1", WORLD_REAL = "1", WORLD_LOOT = "1" }
	local blessed = { WORLD_PHONE = "1", WORLD_REAL = "1", WORLD_BALLOON = "1", WORLD_PRESET = "Red Farm" }
	local function fight(kind, odd, ai)
		return {
			WORLD_PHONE = "1",
			WORLD_SPEED = "30",
			WORLD_REAL = "1",
			WORLD_FIGHT = kind,
			WORLD_ODD = odd,
			WORLD_AI = ai,
		}
	end
	local results, playing = {}, 0
	for index, how in worlds do
		while playing >= 4 do
			task.wait(0.05)
		end
		playing += 1
		task.spawn(function()
			local args = { "run", "tests/boot.luau", "world", table.unpack(how:split(" ")) }
			results[index] = process.exec("lune", args, {
				env = if how:find("slow")
					then slow_phone
					elseif how:find("phone") then phone
					elseif how:find("items") then items
					elseif how:find("maker") then maker
					elseif how:find("pressed") then pressed
					elseif how:find("own") then own("watch")
					elseif how:find("few") then own("few")
					elseif how:find("unseen") then own("off", "boost_watch=false;materials=true;materials_jellybeans=true;materials_jellybeans_after_interval=true;materials_boosted=true")
					elseif how:find("ready") then own("ready")
					elseif how:find("real") then like
					elseif how:find("free") then free("1", 3)
					elseif how:find("sent") then free("press", 45)
					elseif how:find("windy") then windy
					elseif how:find("puff") then puff
					elseif how:find("vicious") then vicious
					elseif how:find("mobs") then followed
					elseif how:find("planters") then planted
					elseif how:find("loot") then looting
					elseif how:find("balloon") then blessed
					elseif how:find("beams") then fight("beams")
					elseif how:find("ants") then fight("ants")
					elseif how:find("still") then fight("stick", "still")
					elseif how:find("stick") then fight("stick")
					elseif how:find("mondo period") then fight("mondo", nil, "period")
					elseif how:find("mondo") then fight("mondo")
					elseif how:find("crab") then fight("crab")
					elseif how:find("gummy") then fight("gummy")
					elseif how:find("beetle") then fight("beetle")
					elseif how:find("bear") then fight("bear")
					elseif how:find("followed lock") then fight("mobs", nil, "lock")
					elseif how:find("followed") then fight("mobs")
					elseif how:find("robots") then fight("robots")
					else {},
			})
			playing -= 1
		end)
	end
	while playing > 0 do
		task.wait(0.05)
	end
	for index, how in worlds do
		local result = results[index]
		print(`{how}: {result.stdout:match("[^\n]*") or ""}`)
		if not result.ok then
			for problem in result.stdout:gmatch("  world: [^\n]*") do
				print(problem)
			end
		end
		assert(result.ok, result.stdout .. result.stderr)
	end
	print("World tests passed")
	process.exit(0)
end

return function(game)
	local import, valued, report = game.import, game.valued, game.report
	local vector3 = game.roblox.Vector3.new
	local State, Config = import("@s/state"), import("@s/core/config")
	local spawners = {}
	for field, list in import("@s/utils/constants/mobs").Spawners do
		for name, setting in list do
			spawners[name] = { Field = field, Setting = setting }
		end
	end
	local Items, Manager = import("@s/listeners/state").Items, import("@s/core/manager")
	local Remotes, Field = import("@s/remotes"), import("@s/movement/field")
	local tiles, cache, stats = game.tiles, game.cache, game.stats

	local seed = game.seed * 7919
	local function roll(from, to)
		seed = (seed * 1103515245 + 12345) % 2147483648
		return from + (to - from) * (seed // 65536 % 10000) / 10000
	end

	-- the map
	local points, cells, grounds = {}, {}, {}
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
		-- the ground is where two points are connected: a strip on both sides of the line between them
		local links = luau.load(fs.readFile("src/movement/pathfinding/mesh_data/connections.luau"), {
			environment = {
				require = function()
					return {}
				end,
			},
		})()
		local FLAT = { [""] = true, Jump = true, Jump1 = true, MultiJump = true, Night = true }
		for from, targets in links do
			for to, label in targets do
				local a, b = mesh[from], mesh[to]
				local back = links[to] and links[to][from]
				if not a or not b or not FLAT[label] or back and to < from then
					continue
				elseif not back and math.abs(a[2] - b[2]) > 6 then
					--a way down without one up is a fall, not a slope
					continue
				end
				local line = { a[1], a[2], a[3], b[1] - a[1], b[2] - a[2], b[3] - a[3] }
				line[7] = line[4] ^ 2 + line[6] ^ 2
				local seen = {}
				local steps = math.ceil(math.sqrt(line[7]) / 10)
				for i = 0, steps do
					local part = if steps > 0 then i / steps else 0
					for ox = -7, 7, 7 do
						for oz = -7, 7, 7 do
							local key = `{(line[1] + line[4] * part + ox) // 30},{(line[3] + line[6] * part + oz) // 30}`
							if not seen[key] then
								seen[key] = true
								grounds[key] = grounds[key] or {}
								table.insert(grounds[key], line)
							end
						end
					end
				end
			end
		end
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
	-- What the feet stand on: the highest ground that is not more than a step above them, and when there is none the
	-- player falls. `step` is higher in a jump.
	local WIDE_SQ = 7 * 7
	local function ground(x, y, z, step)
		local best
		for _, line in grounds[`{x // 30},{z // 30}`] or {} do
			local part = if line[7] > 0
				then math.clamp(((x - line[1]) * line[4] + (z - line[3]) * line[6]) / line[7], 0, 1)
				else 0
			local dx, dz = line[1] + line[4] * part - x, line[3] + line[6] * part - z
			if dx * dx + dz * dz <= WIDE_SQ then
				local height = line[2] + line[5] * part
				if height <= y + step and (not best or height > best) then
					best = height
				end
			end
		end
		return best or height_at(x, y, z)
	end
	local zones = game.world.FlowerZones
	for name, place in PLACES do
		rawset(zones[name], "Position", vector3(place[1], place[2], place[3]))
		rawset(zones[name], "Size", vector3(80, 2, 66))
	end
	for color, list in
		{
			Red = { "Mushroom Field", "Strawberry Field", "Rose Field", "Pepper Patch" },
			Blue = { "Blue Flower Field", "Bamboo Field", "Stump Field", "Pine Tree Forest" },
		}
	do
		for _, name in list do
			rawset(zones[name], "ColorGroup", valued("ColorGroup", color))
		end
	end
	for _, name in
		{ "Sunflower Field", "Dandelion Field", "Spider Field", "Pineapple Patch", "Pumpkin Patch", "Coconut Field" }
	do
		rawset(zones[name], "ColorGroup", valued("ColorGroup", "White"))
	end
	Field.Load()
	--it was chosen when all fields were still at the same place
	State.FieldName, State.FarmingFieldName = nil, nil

	-- the player
	local humanoid, root, character = State.Humanoid, State.Root, State.Character
	local types = game.env.Enum.HumanoidStateType
	local body = { X = HIVE[1], Y = HIVE[2], Z = HIVE[3], WalkX = 0, WalkZ = 0, Air = 0, Landed = 0, Dead = 0 }
	rawset(humanoid, "Health", 100)
	rawset(humanoid, "WalkSpeed", setting("WORLD_SPEED", 34))
	rawset(humanoid, "JumpPower", 65)
	rawset(humanoid, "HipHeight", 2)
	rawset(humanoid, "Jump", false)
	rawset(humanoid, "Move", function(_, direction)
		body.WalkX, body.WalkZ = direction.X, direction.Z
		rawset(humanoid, "MoveDirection", direction)
	end)
	rawset(humanoid, "MoveDirection", vector3(0, 0, 0))
	rawset(humanoid, "MaxHealth", 100)
	rawset(humanoid, "GetState", function()
		return if body.Air > 0 then types.Freefall elseif body.Landed > 0 then types.Landed else types.Running
	end)
	local function new_character()
		character = game.make("Character")
		rawset(character, "FindFirstChild", function(_, name)
			--no glider is open, everything that is worn is there
			return if name == "Glider" then nil else game.make(name)
		end)
		State.Character = character
	end
	new_character()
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
	for _, name in { "NPC", "MinigameLayer", "RewardsPopUp", "RoboPartyInfo", "RoboBearPrompt" } do
		rawset(screen_gui[name], "Visible", false)
	end
	rawset(screen_gui.ChallengeInfo.SBChallengeInfo, "Visible", false)

	local presses, pressed_with, busy_toys = {}, 0, 0
	-- somebody says something, then there are buttons. `chosen` runs when the first of them is pressed.
	local function talk(who, texts, chosen)
		rawset(game.player.PlayerGui.Camera.Controllers.NPC.ActiveNPC, "Value", who)
		local npc_gui = screen_gui.NPC
		local clicks = {}
		local function button(instance, run)
			rawset(instance, "MouseButton1Click", { Clicked = run })
		end
		local options = {}
		for i = 1, 3 do
			local option = npc_gui.OptionFrame[`Option{i}`]
			rawset(option, "Text", texts[i] or "")
			rawset(option, "Visible", texts[i] ~= nil)
			button(option, function()
				rawset(npc_gui, "Visible", false)
				clicks[i] = true
				if i == 1 then
					chosen()
				end
			end)
			options[i] = option
		end
		rawset(npc_gui.OptionFrame, "GetChildren", function()
			return options
		end)
		rawset(npc_gui.OptionFrame, "Visible", false)
		rawset(npc_gui.TextBox, "Text", "*BEEP* *BOOP*")
		button(npc_gui.ButtonOverlay, function()
			rawset(npc_gui.OptionFrame, "Visible", true)
		end)
		rawset(npc_gui, "Visible", true)
	end
	local challenges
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
		elseif kind == "NPCs" and challenges and rawget(object, "Robo") then
			talk(object, challenges.Options(), challenges.Talk)
		elseif kind == "Toys" then
			busy_toys += 1
			cache.ToyTimes[rawget(object, "Name") or tostring(object)] = game.now()
		end
		return nil
	end

	local function tile(name, seconds, stacks)
		tiles[name] = { TimerStart = game.now(), TimerDur = seconds, Combo = stacks, Obj = game.make("tile") }
	end
	local function stacks_of(name)
		local buff = tiles[name]
		return if buff and buff.TimerStart + buff.TimerDur > game.now() then buff.Combo or 1 else 0
	end
	local DICE = import("@s/plus/boost_core").Dice
	local FIELDS = {}
	for name in PLACES do
		table.insert(FIELDS, name)
	end
	table.sort(FIELDS)
	--a stronger drink ends the weaker ones
	local WEAKER = {
		["Purple Potion"] = { "Red Extract", "Glue" },
		["Super Smoothie"] = { "Red Extract", "Glue", "Enzymes", "Oil", "Purple Potion", "Tropical Drink" },
	}

	-- WORLD_PLANTERS=1: planters grow twelve times as fast as in the game, and nectars run out as fast. The numbers of
	-- the red planters are from the game. What a harvest gives is from players: an hour of growth is an hour of nectar,
	-- times the bonus of the planter, and it slows the next planter of the same field down by as much, one hour at least
	local planting = { On = setting("WORLD_PLANTERS", 0) == 1, Speed = 12, Worn = {}, Hours = {}, Sum = {}, Time = 0 }
	planting.Count, planting.Lost, planting.Planted, planting.Away = 0, 0, 0, 0
	if planting.On then
		local NECTAR_OF = {}
		for nectar, list in import("@s/utils/constants/planters/nectar_fields") do
			planting.Hours[nectar], planting.Sum[nectar] = 6, 0
			for _, field in list do
				NECTAR_OF[field] = nectar
			end
		end
		local function kind(name, hours, zones, colors, nectars)
			return {
				DisplayName = name,
				MaxGrowth = hours * 3600,
				Reusable = true,
				GrowthMultipliers = { Zones = zones, Colors = colors },
				NectarMultipliers = nectars,
			}
		end
		table.clear(game.planter_types)
		local kinds = game.planter_types
		kinds.Candy = kind("Candy Planter", 4, { ["Strawberry Field"] = 1.25, ["Pineapple Patch"] = 1.25 }, {}, { Motivating = 1.2 })
		kinds.RedClay = kind("Red Clay Planter", 6, {}, { Red = 1.25 }, { Invigorating = 1.2, Satisfying = 1.2 })
		kinds.BlueClay = kind("Blue Clay Planter", 6, {}, { Blue = 1.25 }, { Refreshing = 1.2, Comforting = 1.2 })
		kinds.Tacky = kind("Tacky Planter", 8, { ["Sunflower Field"] = 1.25, ["Dandelion Field"] = 1.25 }, {}, { Satisfying = 1.25, Comforting = 1.25 })
		kinds.Pesticide = kind("Pesticide Planter", 10, { ["Spider Field"] = 1.3, ["Strawberry Field"] = 1.3 }, {}, { Satisfying = 1.3, Motivating = 1.3 })
		for name in kinds do
			cache.Eggs[`{name}Planter`] = 1
		end
		--tokens of every field, like in the game
		for field in PLACES do
			if not Items.Field[field] then
				local bucket = {}
				for key in Items.Field["Pepper Patch"] do
					bucket[key] = {}
				end
				Items.Field[field] = bucket
			end
		end
		function planting.Plant(item)
			local field = Field.Find(vector3(body.X, body.Y, body.Z))
			local name
			for key, data in kinds do
				name = if data.DisplayName == item then key else name
			end
			if not name or not field or #game.planters >= 3 or (cache.Eggs[`{name}Planter`] or 0) < 1 then
				planting.Lost += 1
				return
			end
			for _, other in game.planters do
				if Field.Find(other.Pos) == field then
					planting.Lost += 1
					return
				end
			end
			cache.Eggs[`{name}Planter`] -= 1
			planting.ID = (planting.ID or 0) + 1
			planting.Planted += 1
			table.insert(game.planters, {
				ActorID = planting.ID,
				Type = name,
				Pos = vector3(body.X, body.Y, body.Z),
				GrowthPercent = 0,
				Active = true,
				Field = field,
				Worn = planting.Worn[field] or 0,
				BulbPart = { PuffshroomSpores = { Enabled = false } },
			})
		end
		function planting.Harvest(id)
			for i, planter in game.planters do
				if planter.ActorID == id and (planter.Pos.X - body.X) ^ 2 + (planter.Pos.Z - body.Z) ^ 2 < 20 ^ 2 then
					local data = kinds[planter.Type]
					local grown = planter.GrowthPercent * data.MaxGrowth / 3600
					local nectar = NECTAR_OF[planter.Field]
					if nectar then
						local more = grown * (data.NectarMultipliers[nectar] or 1)
						planting.Hours[nectar] = math.min(planting.Hours[nectar] + more, 24)
					end
					planting.Worn[planter.Field] = math.min((planting.Worn[planter.Field] or 0) + math.max(grown, 1), 48)
					planting.Count += 1
					planter.Active = false
					table.remove(game.planters, i)
					cache.Eggs[`{planter.Type}Planter`] += 1
					return
				end
			end
			planting.Lost += 1
		end
		function planting.Step()
			local hours = TICK * planting.Speed / 3600
			planting.Time += TICK
			for _, planter in game.planters do
				local data = kinds[planter.Type]
				local faster = data.GrowthMultipliers.Zones[planter.Field]
					or data.GrowthMultipliers.Colors[Field.FieldColors[planter.Field]]
					or 1
				--what the field is worn has to be grown on top
				local needed = data.MaxGrowth / 3600 / faster + planter.Worn
				planter.GrowthPercent = math.min(planter.GrowthPercent + hours / needed, 1)
			end
			for field, worn in planting.Worn do
				planting.Worn[field] = math.max(worn - hours, 0)
			end
			for nectar, left in planting.Hours do
				planting.Hours[nectar] = math.max(left - hours, 0)
				planting.Sum[nectar] += planting.Hours[nectar] * TICK
				tiles[`{nectar} Nectar`] = {
					TimerStart = game.now(),
					TimerDur = planting.Hours[nectar] * 3600,
					Combo = 1,
					Obj = game.make("tile"),
				}
			end
			local task1 = State.Task1
			if task1 and task1.Name == "planters" and Field.Find(vector3(body.X, body.Y, body.Z)) ~= Config.State.field then
				planting.Away += TICK
			end
		end
	end

	-- items work at once
	local BUFFS = import("@s/plus/boost_core").Seconds
	local names = import("@s/plus/boost_mode").Items
	local used, star_micros, used_outside = {}, 0, {}
	-- a quest that asks for Gumdrops: how many were used in the field that is farmed, and elsewhere
	local drops_in, drops_out = 0, 0
	local event_before = import("@s/plus/remotes").Event
	Remotes.Event = setmetatable({}, {
		__index = function(_, name)
			return function(data)
				if name == "PlanterModelCollect" and planting.On then
					planting.Harvest(data)
					return nil
				elseif name ~= "PlayerActivesCommand" then
					return nil
				end
				local item = data.Name
				if planting.On and item:find("Planter", 1, true) then
					planting.Plant(item)
					return nil
				end
				local egg = names[item] or item
				if (cache.Eggs[egg] or 0) > 0 then
					cache.Eggs[egg] -= 1
					if item == "Gumdrops" then
						if Field.Find(vector3(body.X, body.Y, body.Z)) == State.FieldName then
							drops_in += 1
						else
							drops_out += 1
						end
					end
					if not State.Boosting then
						used_outside[item] = (used_outside[item] or 0) + 1
					end
					used[item] = (used[item] or 0) + 1
					if game.watch and game.watch.Use then
						game.watch.Use(item)
					end
					if game.items and game.items.Use then
						game.items.Use(item)
					end
					cache.PlayerActiveTimes[item] = game.now()
					if BUFFS[item] then
						tiles[item] = {
							TimerStart = game.now(),
							TimerDur = BUFFS[item],
							Combo = 1,
							Obj = game.make("tile"),
						}
						for _, weaker in WEAKER[item] or {} do
							tiles[weaker] = nil
						end
					elseif item == "Glitter" or DICE[item] then
						local hits = {}
						if item == "Glitter" then
							hits[Field.Find(vector3(body.X, body.Y, body.Z)) or ""] = 1
						else
							for _ = 1, DICE[item].Fields do
								hits[FIELDS[math.floor(roll(1, #FIELDS + 0.99))]] = DICE[item].Stacks
							end
						end
						for name, more in hits do
							if name ~= "" then
								tile(`{name} Boost`, 900, math.min(stacks_of(`{name} Boost`) + more, 4))
							end
						end
					elseif item == "Snowflake" then
						local breeze = tiles["Cool Breeze"]
						local left = if breeze then math.max(breeze.TimerStart + breeze.TimerDur - game.now(), 0) else 0
						tile("Cool Breeze", math.min(left + 10, 900), 1)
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
	local on_effect, on_token = hook_of("hooks/particles"), hook_of("hooks/tokens")

	-- toys, about where they are: { x, y, z, hours between two uses }
	for name, place in
		{
			["Blueberry Dispenser"] = { 304, 4, 137, 4 },
			["Strawberry Dispenser"] = { -320, 46, 272, 4 },
			["Treat Dispenser"] = { 193, 68, -123, 1 },
			["Honey Dispenser"] = { 45, 4, 322, 1 },
			["Coconut Dispenser"] = { -170, 71, 530, 4 },
			["Wealth Clock"] = { 330, 47, 184, 1 },
			["Red Field Booster"] = { -311, 18, 257, 0.75 },
			["Free Royal Jelly Dispenser"] = { -295, 53, 68, 22 },
			["Free Ant Pass Dispenser"] = { 125, 33, 490, 2 },
			["Free Robo Pass Dispenser"] = { -440, 42, 98, 22 },
			["Memory Match"] = { 135, 69, -95, 2 },
			["Mega Memory Match"] = { -433, 69, -52, 4 },
			["Extreme Memory Match"] = { -404, 110, 546, 8 },
			["Beesmas Feast"] = { -30, 4, 280, 1.5 },
			Samovar = { 160, 69, -145, 6 },
			Stockings = { 215, 35, 225, 1 },
			["Onett's Lid Art"] = { 20, 233, -140, 8 },
		}
	do
		local toy = game.world.Toys[name]
		rawset(toy, "Name", name)
		rawset(toy, "CostAmount", valued("CostAmount", 0))
		rawset(toy.Cooldown, "Value", place[4] * 3600)
		rawset(toy.Platform, "Position", vector3(place[1], height_at(place[1], place[2], place[3]), place[3]))
	end
	-- these need things this world does not have
	for _, name in { "Glue Dispenser", "Night Memory Match", "Winter Memory Match" } do
		rawset(game.world.Toys[name], "Name", name)
		cache.ToyTimes[name] = game.now()
		rawset(game.world.Toys[name].Cooldown, "Value", 1e6)
	end

	-- the options of the ready-made config, like a player has them
	for id, value in import("@s/plus/preset_config").Options(process.env.WORLD_PRESET or if game.rbc then "Red RBC" else nil) do
		if Config.Set(id, value, true) then
			Config.RunLoadedAction(id, value)
		end
	end
	-- WORLD_SET=id=value;id=value tries other ones
	for id, value in (process.env.WORLD_SET or ""):gmatch("([%w_]+)=([^;]+)") do
		Config.Set(id, if value == "true" then true elseif value == "false" then false else tonumber(value) or value)
	end
	cache.Collectors, cache.EquippedSprinkler = { "Dark Scythe" }, "The Supreme Saturator"
	for _, item in
		{
			"RedExtract",
			"PurplePotion",
			"SuperSmoothie",
			"TropicalDrink",
			"Glue",
			"Enzymes",
			"Oil",
			"Glitter",
			"SmoothDice",
			"LoadedDice",
			"FieldDice",
			"Gumdrops",
			"Stinger",
			"Snowflake",
			"Coconut",
			"CloudVial",
			"JellyBeans",
			"Micro-Converter",
		}
	do
		cache.Eggs[item] = if item == "Snowflake" then 200 elseif process.env.WORLD_BAG and (item == "Gumdrops" or item == "Coconut") then 1000 else 30
	end
	-- everything on finds tasks that fight each other or never end
	if game.everything then
		local session = import("@s/plus/constants/session_options")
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
		Config.Set("convert_micro_boost", false)
		Config.Set("convert_instant", true)
		Config.Set("convert_allowed_instants", { ["Micro Converter"] = true })
	end
	-- one Robo Bear Challenge after another
	local heard_tokens, heard_bag = 0, 0
	if game.rbc then
		cache.Eggs.RoboPass = 50
		cache.Quests.Completed = { "Robo1" }
		local npc = game.make("Robo Bear")
		rawset(npc, "Robo", true)
		rawset(npc, "Name", "Robo Bear")
		rawset(npc.Platform, "Position", vector3(-428, height_at(-428, 42, 112), 112))
		rawset(game.world.NPCs, "Robo Bear", npc)
		challenges = luau.load(fs.readFile("tests/parts/rbc.luau"), { debugName = "rbc" })()({
			cache = cache,
			now = game.now,
			roll = roll,
			fire = game.fire,
			colors = (function()
				local colors = {}
				for name in PLACES do
					colors[name] = Field.FieldColors[name]
				end
				return colors
			end)(),
			prompt = function(open)
				rawset(screen_gui.RoboBearPrompt, "Visible", open)
			end,
		})
		local PlusRemotes = import("@s/plus/remotes")
		--the task took it when it was loaded
		for name, call in challenges.Calls do
			rawset(event_before, name, call)
		end
		for _, api in { Remotes, PlusRemotes } do
			rawset(api, "QuestProgress", challenges.Progress)
			rawset(api, "RBCUpgrades", {
				GetUpgrades = function()
					return challenges.Upgrades
				end,
			})
			rawset(api, "CloseRBCPrompt", function() end)
			rawset(api, "StatTools", setmetatable({
				GetBeeFile = challenges.Bee,
				HasEventBee = game.constant(false),
				CheckIfRoboBearChallengeIsActive = function()
					return cache.RoboChallenges.ActiveChallenge ~= nil
				end,
			}, { __index = Remotes.StatTools }))
			rawset(api, "BeeTypes", {
				Get = function(_, name)
					return { ColorType = challenges.Color(name) }
				end,
			})
		end
		local find = game.world.FindFirstChild
		rawset(game.world, "FindFirstChild", function(self, name)
			if name ~= "Cogmower" and name ~= "Gold Cogmower" and name ~= "Mechsquito" then
				return find(self, name)
			end
			local where = challenges.Monster(name)
			if not where then
				return nil
			end
			local model, place = game.make(name), PLACES[where]
			rawset(model.PrimaryPart, "Position", vector3(place[1], place[2], place[3]))
			return model
		end)
		Config.Set("rbc_enabled", true)
	end
	-- a player with quests, mobs, dispensers and a booster turned on
	local busy_done = { quests = 0, mobs = 0, toys = 0 }
	local quest_left, quest_info, mob_times, mob_time = {}, {}, {}, {}
	local new_quest
	if game.busy then
		local QUESTS = {
			{ Field = "Bamboo Field", Amount = 6 },
			{ Field = "Clover Field", Amount = 6 },
			{ Color = "Blue", Amount = 110 },
			{ Field = "Spider Field", Amount = 90, Type = "Collect Goo" },
			{ Field = "Pumpkin Patch", Amount = 40 },
			{ Color = "Red", Amount = 200 },
			{ Field = "Sunflower Field", Amount = 10 },
			{ Color = "White", Amount = 120 },
			{ Field = "Rose Field", Amount = 60 },
			{ Field = "Pine Tree Forest", Amount = 80 },
		}
		local made = 0
		function new_quest()
			local kind = QUESTS[made % #QUESTS + 1]
			made += 1
			local name = `Quest {made}`
			quest_left[name] = kind.Amount
			quest_info[name] = {
				Name = name,
				NPC = "Brown Bear",
				Repeatable = true,
				Tasks = {
					{
						Type = kind.Type or "Collect Pollen",
						Zone = kind.Field,
						Color = kind.Color,
						Amount = kind.Amount,
						Description = `{kind.Field or kind.Color} {made}`,
					},
				},
			}
			table.insert(cache.Quests.Active, { Name = name })
		end
		for _ = 1, 5 do
			new_quest()
		end
		quest_left.Drops = 900
		quest_info.Drops = {
			Name = "Drops",
			NPC = "Brown Bear",
			Repeatable = true,
			Tasks = { { Type = "Use Items", Item = "Gumdrops", Amount = 900, Description = "Use 900 Gumdrops" } },
		}
		table.insert(cache.Quests.Active, { Name = "Drops" })
		cache.Eggs.Gumdrops = 1000
		Remotes.EggTypes.Gumdrops = { DisplayName = "Gumdrops", Usable = true, UseCooldown = 2 }
		Remotes.QuestData = quest_info
		Remotes.QuestProgress = function(_, _, _, name)
			if name == "Drops" then
				return { { (drops_in + drops_out) / 900, 0, 1 } }
			end
			return { { 1 - quest_left[name] / quest_info[name].Tasks[1].Amount, 0, 1 } }
		end
		for name, data in spawners do
			mob_times[name] = if data.Setting == "werewolf" then 3600 elseif data.Setting == "mantis" then 1200 else 300
		end
		Remotes.IsMobReady = function(name)
			return mob_times[name] ~= nil and (mob_time[name] or -1e9) + mob_times[name] < game.now()
		end
		--a ready-made config knows itself what to do
		for _, id in
			if process.env.WORLD_PRESET then {} else {
				"quest_enabled",
				"quest_all_npcs",
				"quest_items",
				"ladybug",
				"beetle",
				"spider",
				"mantis",
				"scorpion",
				"werewolf",
				"toys_enabled",
				"dispenser_blueberry",
				"dispenser_strawberry",
				"dispenser_treat",
				"dispenser_honey",
				"dispenser_coconut",
				"dispenser_royaljelly",
				"wealth_clock",
				"boosters_enabled",
			}
		do
			Config.Set(id, true)
		end
		Config.Set("boosters_allowed", { ["Red Field Booster"] = true })
		if game.stay then
			Config.Set("errands_stay", game.stay)
		end
	end
	if game.level == "Max" then
		Config.Set("boost_micros_most", 2)
	end
	Config.Set("boost_follow", game.follow)
	Config.Set("precise_mark_stand", setting("WORLD_STAND", 0) == 1)
	Config.Set("field", "Pepper Patch")
	Config.Set("autofarm", true)
	table.clear(State.Context)

	game.start()

	-- playing
	local ids, targets, tokens, past = 0, {}, {}, {}
	local group_hits, mark_ends, marks, groups_done, groups_seen = {}, {}, 0, 0, 0
	local next_targets, next_token, next_flame, star_at = 5, 1, 2, 70
	local seen, hit, collected, bags, deaths, stars, resets, empty_trips = 0, 0, 0, 0, 0, 0, 0, 0
	local wakes, still_since, last_x, last_z = {}, 0, body.X, body.Z
	local longest_still, still_task = 0, ""
	local halts, field_ticks, halts_in = 0, 0, {}
	local share = { field = 0, hive = 0, way = 0 }
	local tasks = {}
	local total = game.minutes * 60
	local started = game.now()
	local boost_started, honey_from = false, stats.Honey.Value
	local death_every, deaths_at = 800, 800
	local detour, prepared_at, boost_over = 0, nil, false
	local flames, in_star, near_flames, flame_count = {}, 0, 0, 0
	local precision_sum = 0
	local home, leaves, last_field, new_quests, mob_near = 0, 0, nil, {}, {}
	-- options a player changes, but not those that need a server or games this world does not have
	local changes: { any }, change_ids, next_change = {}, {}, 20
	local calm_from, calm, calm_seconds, calm_field = total - 900, false, 0, 0
	--neither on a trip nor in the field of a quest
	local function at_home()
		local Errands = import("@s/plus/errands")
		return Errands.Trip() == nil and not Errands.QuestFields()
	end
	if game.chaos then
		local session = import("@s/plus/constants/session_options")
		local without = { battery_saver = true, enable_websocket = true, webhook = true, rbc_enabled = true }
		for id, default in Config.Defaults do
			if not session[id] and not without[id] and (type(default) == "boolean" or Config.Sliders[id]) then
				table.insert(change_ids, id)
			end
		end
		table.sort(change_ids)
	end
	-- anomalies in the Rose Field: Brambles come up and are gone after some pollen from right next to them
	local anomaly: any = { Next = 60, With = 0, Near = 0, Done = 0, Runs = 0 }
	Config.Set("anomaly_spot", setting("WORLD_SPOT", 1) == 1)
	do
		local happenings = game.make("Happenings")
		anomaly.Folder = game.make("BrambleAnomaly")
		anomaly.Models = {}
		rawset(happenings, "FindFirstChild", function(_, name)
			return if name == "BrambleAnomaly" and anomaly.Ends then anomaly.Folder else nil
		end)
		rawset(anomaly.Folder, "GetAttribute", function(_, name)
			return if name == "RosebudLevel" then 1 + anomaly.Done // 5 else nil
		end)
		rawset(anomaly.Folder, "GetChildren", function()
			return anomaly.Models
		end)
		rawset(game.world, "Happenings", happenings)
	end
	local function new_bramble()
		ids += 1
		local model, top = game.make("Bramble"), game.make("Top")
		local place = PLACES["Rose Field"]
		local values = { State = "Up", Need = 100, Meter = 0, BrambleID = ids }
		rawset(top, "Position", vector3(place[1] + roll(-26, 26), place[2], place[3] + roll(-20, 20)))
		rawset(top, "IsA", game.constant(true))
		rawset(model, "Name", `Bramble{ids}`)
		rawset(model, "Top", top)
		rawset(model, "Values", values)
		rawset(model, "IsA", game.constant(true))
		rawset(model, "GetExtentsSize", game.constant(vector3(26, 8, 26)))
		rawset(model, "GetAttribute", function(_, name)
			return values[name]
		end)
		return model
	end

	-- lobs fly to the edge of a circle around the player
	local LobPath, lobs, next_lob = game.lob_path, {}, 3
	local lob_rate, lobs_thrown, lobs_caught, lob_bounces = setting("WORLD_LOBS", 12), 0, 0, 0
	-- milliseconds of this computer, a phone is five to ten times slower
	local busy, slowest, slowest_at, hitches = 0, 0, "", 0
	local soon, falling = {}, {}
	local shower_at, shower_left, shower_ready, boost_tokens = nil, 0, 0, 0
	local first_star
	-- WORLD_REAL=1: the tokens of 50 bees with the times of the game, most of them for 4 seconds. Targets come from the
	-- Target Practice token, a star from 30 Boost tokens, and the score is the pollen of all these effects together,
	-- in seconds of farming without any. One in a hundred or less lasts longer here than it is worth to model
	local REAL = setting("WORLD_REAL", 0) == 1
	local real = {
		Life = setting("WORLD_TOKEN_LIFE", 1.5),
		Rate = setting("WORLD_TOKENS", 1.4),
		Score = 0,
		--seconds of farming that the shot at a target is worth
		Shot = setting("WORLD_SHOT", 2),
		StarReady = 0,
		StarSize = 0,
		Got = {},
		--all ability tokens of the field come to the player: by a Token Link, by three targets, and by a shot at the
		--target the player stand.Tasks on
		Link = false,
		Links = 0,
		Targets = 0,
		--how much a flame next to the player makes a star grow in a second
		Grow = setting("WORLD_GROW", 4.5),
	}
	real.Kinds = {
		{ Name = "Red Boost", Icon = "1442859163", Share = 22, Dur = 4, Boost = true, Stay = 15, Most = 10 },
		{ Name = "Focus", Icon = "1629649299", Share = 15, Dur = 4, Battle = true, Stay = 20, Most = 10 },
		{ Name = "Haste", Icon = "65867881", Share = 13, Dur = 4, Battle = true, Stay = 20, Most = 10 },
		{ Name = "Target Practice", Icon = "8173559749", Share = setting("WORLD_PRACTICE", 12), Dur = 8, Battle = true },
		{ Name = "Token Link", Icon = "1629547638", Share = 7, Dur = 4, Battle = true },
		{ Name = "Blue Boost", Icon = "1442863423", Share = 5, Dur = 4, Boost = true },
		{ Name = "Rage", Icon = "1442700745", Share = 6, Dur = 24, Battle = true, Stay = 45, Most = 4 },
		{ Name = "Melody", Icon = "253828517", Share = 4, Dur = 8, Battle = true, Stay = 30, Most = 1 },
		{ Name = "Flame Fuel", Icon = "4528208186", Share = 3, Dur = 8, Battle = true },
		{ Name = "Inferno", Icon = "4519549299", Share = 2, Dur = 4, Battle = true },
		{ Name = "Baby Love", Icon = "1472256444", Share = 2, Dur = 8, Battle = true, Stay = 30, Most = 1 },
		{ Name = "Inspire", Icon = "2000457501", Share = 1, Dur = 8, Stay = 5, Most = 50 },
		{ Name = "Honey", Icon = "1472135114", Share = 8, Dur = 10 },
	}
	if REAL then
		star_at = math.huge
	end
	-- every 25th battle token makes an X of flames around the player
	local battle_tokens, x_flames, x_ready = 0, 0, 0
	local stars_thrown, stars_caught, SHOWER_TOKENS = 0, 0, 40
	-- a Coconut Canister: every 5th stack of Inspire drops 5 coconuts. WORLD_COCONUTS is the seconds between two of
	-- them, 0 for none. A falling star gives Inspire too
	local nuts = {
		Every = setting("WORLD_COCONUTS", if game.micros > 0 then 0 else 40),
		Next = 30,
		Left = 0,
		At = 0,
		Thrown = 0,
		Caught = 0,
		List = {},
	}
	-- a Coconut Belt: a Combo Coconut that is caught falls again, a bit faster every time. WORLD_COMBO is the seconds
	-- between two of these, 0 for none
	local combo = { Every = setting("WORLD_COMBO", 0), Next = 20, Catches = 0, Best = 0, Count = 0 }
	local drop_nut
	-- how long the player stood in one place in the field, and what for
	local stand = { X = 0, Z = 0, From = 0, Tasks = {}, Longest = 0, Task = "" }
	local function later(run)
		if PING <= 0 then
			run()
		else
			table.insert(soon, 1, { At = game.now() + PING, Run = run })
		end
	end
	local function drop_token(name, pos)
		for _, kind in real.Kinds do
			if kind.Name == name then
				ids += 1
				local id, dur = ids, kind.Dur * real.Life
				tokens[id] = { Pos = pos, End = game.now() + dur, Kind = kind, Boost = kind.Boost }
				later(function()
					on_token("Spawn", { ID = id, Pos = pos, Dur = dur, Icon = `rbxassetid://{kind.Icon}` })
				end)
			end
		end
	end
	local turns, turn_x, turn_z, before_x, before_z, star_hits = 0, 0, 0, body.X, body.Z, 0
	local last_name = ""

	local last_status
	-- everything that happens, for looking into it: WORLD_LOG=1
	local function log(text)
		if process.env.WORLD_LOG then
			local time = game.now() - started
			print(string.format("%3d:%04.1f (%d %d %d) %s", time // 60, time % 60, body.X, body.Y, body.Z, text))
		end
	end
	local notify = State.Notify
	for _, name in { "Log", "Warn", "Error" } do
		local write = State.Console[name]
		State.Console[name] = function(...)
			local words = {}
			for i = 1, select("#", ...) do
				words[i] = tostring((select(i, ...)))
			end
			log(`{name:upper()} {table.concat(words, " ")}`)
			return write(...)
		end
	end
	local status = State.Console.Status
	State.Console.Status = function(farm, ...)
		local words = {}
		for i = 1, select("#", ...) do
			words[i] = tostring((select(i, ...)))
		end
		local text = table.concat(words, " ")
		if text ~= last_status and not text:find("^Farming") then
			last_status = text
			log(`NOW {text}`)
		end
		return status(farm, ...)
	end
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

	-- WORLD_BOSS=1: a Windy Bee comes to the field for two minutes now and then. It flies after the player, rests a
	-- bit, and hits when it is close. Three hits are a death
	local boss = { On = setting("WORLD_BOSS", 0) == 1, Next = 40, Hits = 0, Hurt = 0, Close = 0, Time = 0, Fights = 0, Ready = 0 }
	if boss.On then
		Config.Set("windy", true)
		Config.Set("windy_min", 1)
		Config.Set("windy_max", 25)
		function boss.Step(time)
			if not boss.Ends and time >= boss.Next and here() == "Pepper Patch" then
				boss.Ends, boss.Next = time + 120, time + 200
				boss.Fights += 1
				local model, root = game.make("Windy Bee"), game.make("windy root")
				rawset(model, "Name", "Windy Bee (Lvl 5)")
				rawset(model, "Parent", game.world)
				rawset(root, "IsA", game.constant(true))
				rawset(root, "Parent", model)
				rawset(model, "HumanoidRootPart", root)
				rawset(model, "FindFirstChild", function(_, name)
					return if name == "HumanoidRootPart" then root else nil
				end)
				boss.Model, boss.Root = model, root
				boss.X, boss.Z = PLACES["Pepper Patch"][1] + roll(-30, 30), PLACES["Pepper Patch"][3] + roll(-25, 25)
				Items.WindyMob[model] = true
				log("WINDY comes")
			elseif boss.Ends and time >= boss.Ends then
				Items.WindyMob[boss.Model] = nil
				rawset(boss.Model, "Parent", false)
				boss.Ends = nil
				log("WINDY leaves")
			end
			if not boss.Ends then
				return
			end
			boss.Time += TICK
			local dx, dz = body.X - boss.X, body.Z - boss.Z
			local far = math.max(math.sqrt(dx * dx + dz * dz), 0.1)
			--two seconds of flying, one of rest
			local speed = if time % 3 < 2 then 17 else 0
			local vx, vz = dx / far * speed, dz / far * speed
			if far > 2 then
				--it stays in its field
				local place = PLACES["Pepper Patch"]
				boss.X = math.clamp(boss.X + vx * TICK, place[1] - 36, place[1] + 36)
				boss.Z = math.clamp(boss.Z + vz * TICK, place[3] - 29, place[3] + 29)
			end
			rawset(boss.Root, "Position", vector3(boss.X, body.Y, boss.Z))
			rawset(boss.Root, "AssemblyLinearVelocity", vector3(vx, 0, vz))
			if body.Dead > 0 then
				return
			end
			boss.Close += if far < 9 then TICK else 0
			if far < 5 and time >= boss.Ready then
				boss.Ready = time + 1.5
				boss.Hits += 1
				boss.Hurt += 1
				log("WINDY hits")
				if boss.Hurt >= 3 then
					boss.Hurt = 0
					death_every = time
				end
			end
		end
	end


	-- WORLD_FIGHT=beams, ants, stick or robots
	local fight = luau.load(fs.readFile("tests/parts/world_fights.luau"), { debugName = "world_fights" })()({
		game = game,
		body = body,
		humanoid = humanoid,
		vector3 = vector3,
		PLACES = PLACES,
		height = height_at,
		TICK = TICK,
		PING = PING,
		Config = Config,
		cache = cache,
		roll = roll,
		here = here,
		tile = tile,
		stacks = stacks_of,
		later = later,
		log = log,
		on_effect = on_effect,
		die = function()
			death_every = game.now() - started
		end,
	})

	-- WORLD_BAG=40: the bag matters, and Gumdrops, Coconuts and clouds do something
	game.items = luau.load(fs.readFile("tests/parts/world_boost.luau"), { debugName = "world_boost" })()({
		game = game,
		body = body,
		vector3 = vector3,
		PLACES = PLACES,
		State = State,
		stats = stats,
		roll = roll,
		tile = tile,
		drop = function()
			nuts.Thrown += 1
			drop_nut()
		end,
	})

	-- WORLD_MAKER=auto or press: bees are changed at the hive
	game.maker = luau.load(fs.readFile("tests/parts/world_maker.luau"), { debugName = "world_maker" })()({
		game = game,
		cache = cache,
		body = body,
		roll = roll,
		Config = Config,
		Remotes = Remotes,
		Api = import("@s/plus/remotes"),
		Spawn = function()
			return import("@s/services").LocalPlayer.SpawnPos.Value.Position
		end,
		Boosting = function()
			return State.Boosting ~= nil
		end,
	})

	-- WORLD_STICK: only the free challenge of Stick Bug is ready
	game.stick = luau.load(fs.readFile("tests/parts/world_stick.luau"), { debugName = "world_stick" })()({
		game = game,
		body = body,
		vector3 = vector3,
		PLACES = PLACES,
		Config = Config,
		Remotes = Remotes,
		Time = function()
			return game.seconds or 0
		end,
	})

	-- WORLD_WATCH: the player makes a boost, nobody presses Start Boost
	game.watch = luau.load(fs.readFile("tests/parts/world_watch.luau"), { debugName = "world_watch" })()({
		game = game,
		cache = cache,
		vector3 = vector3,
		height = height_at,
		tile = tile,
		State = State,
		Config = Config,
	})

	-- WORLD_MOBS=1: three mobs follow the player for a minute now and then. They are walked around, not run from
	local mobs = { On = setting("WORLD_MOBS", 0) == 1, Next = 40, List = {}, Time = 0, Hits = 0, Tokens = 0, Before = 0 }
	if mobs.On then
		function mobs.Step(time)
			if not mobs.Ends and time >= mobs.Next and here() == "Pepper Patch" then
				mobs.Ends, mobs.Next = time + 60, time + 120
				for i = 1, 3 do
					local model, root, target = game.make("Ladybug"), game.make("mob root"), game.make("Target")
					rawset(model, "Name", `Ladybug {i}`)
					rawset(root, "IsA", game.constant(true))
					rawset(target, "IsA", game.constant(true))
					rawset(target, "Value", game.player)
					rawset(model, "FindFirstChild", function(_, name)
						return if name == "HumanoidRootPart" then root elseif name == "Target" then target else nil
					end)
					rawset(model, "FindFirstChildOfClass", function() end)
					local place = PLACES["Pepper Patch"]
					table.insert(mobs.List, {
						Model = model,
						Root = root,
						X = place[1] + roll(-30, 30),
						Z = place[3] + roll(-25, 25),
						Ready = 0,
					})
					Items.Mob[model] = true
				end
			elseif mobs.Ends and time >= mobs.Ends then
				mobs.Ends = nil
				for _, mob in mobs.List do
					Items.Mob[mob.Model] = nil
				end
				table.clear(mobs.List)
			end
			--a trip to the toys in between is not farming with mobs around
			if mobs.Ends and here() == "Pepper Patch" then
				mobs.Time += TICK
				mobs.Tokens += collected - mobs.Before
			end
			mobs.Before = collected
			for _, mob in mobs.List do
				local dx, dz = body.X - mob.X, body.Z - mob.Z
				local far = math.max(math.sqrt(dx * dx + dz * dz), 0.1)
				if far > 3 and far < 200 then
					mob.X += dx / far * 11 * TICK
					mob.Z += dz / far * 11 * TICK
				elseif far <= 3 and time >= mob.Ready then
					mob.Ready = time + 3
					mobs.Hits += 1
				end
				rawset(mob.Root, "Position", vector3(mob.X, body.Y, mob.Z))
			end
		end
	end

	-- WORLD_VICIOUS=1: a Vicious Bee stands in the field, and thorns come out of the ground where the player just was
	local vicious = { On = setting("WORLD_VICIOUS", 0) == 1, Next = 40, Thorns = {}, Count = 0, Hits = 0, Near = 0, Time = 0, Hurt = 0 }
	if vicious.On then
		Config.Set("vicious", true)
		Config.Set("vicious_min", 1)
		Config.Set("vicious_max", 12)
		--it is awake, so there is no thorn to wake it with
		rawset(game.world.Particles, "FindFirstChild", function(_, name)
			return game.world.Particles[name]
		end)
		rawset(game.world.Particles.WTs, "FindFirstChild", function() end)
		function vicious.Step(time)
			if not vicious.Ends and time >= vicious.Next and here() == "Pepper Patch" then
				vicious.Ends, vicious.Next, vicious.Thorn = time + 100, time + 180, time + 2
				local model, root, place = game.make("Vicious Bee"), game.make("vicious root"), PLACES["Pepper Patch"]
				vicious.X, vicious.Z = place[1] + roll(-20, 20), place[3] + roll(-15, 15)
				rawset(model, "Parent", game.world)
				rawset(root, "Parent", model)
				rawset(root, "IsA", game.constant(true))
				rawset(root, "Position", vector3(vicious.X, place[2], vicious.Z))
				Items.Vicious = { Instance = model, Root = root, Field = "Pepper Patch", Lvl = 8, Gifted = false }
				Manager.EnabledTasks.avoid_vicious = true
				Manager.CancelTask1("vicious")
				log("VICIOUS comes")
			elseif vicious.Ends and time >= vicious.Ends then
				rawset(Items.Vicious.Instance, "Parent", false)
				Items.Vicious, vicious.Ends = nil, nil
				log("VICIOUS leaves")
			end
			if vicious.Ends then
				vicious.Time += TICK
				vicious.Near += if (vicious.X - body.X) ^ 2 + (vicious.Z - body.Z) ^ 2 < 30 ^ 2 then TICK else 0
			end
			if vicious.Ends and time >= vicious.Thorn and body.Dead <= 0 and here() == "Pepper Patch" then
				vicious.Thorn = time + roll(1, 2.5)
				vicious.Count += 1
				local pos = vector3(body.X, body.Y, body.Z)
				table.insert(vicious.Thorns, { Pos = pos, At = time + 1.3, Gone = time + 3 })
				Items.Avoid[pos] = 8
				if State.Status == "farm" and time - (vicious.Stopped or 0) > 1 then
					vicious.Stopped = time
					State.Context.Cancelled2 = true
				end
			end
			for i = #vicious.Thorns, 1, -1 do
				local thorn = vicious.Thorns[i]
				local close = (thorn.Pos.X - body.X) ^ 2 + (thorn.Pos.Z - body.Z) ^ 2 < 5.5 ^ 2
				if time >= thorn.At and not thorn.Hit and close and body.Dead <= 0 then
					thorn.Hit = true
					vicious.Hits += 1
					vicious.Hurt += 1
					if vicious.Hurt >= 3 then
						vicious.Hurt, death_every = 0, time
					end
				elseif time >= thorn.Gone then
					Items.Avoid[thorn.Pos] = nil
					table.remove(vicious.Thorns, i)
				end
			end
		end
	end

	-- WORLD_PUFF=1: a Puffshroom in the field. Pollen that is collected within 25 studs of it takes its health
	local puff = { On = setting("WORLD_PUFF", 0) == 1, Next = 30, Near = 0, Time = 0, Count = 0, Done = 0 }
	if puff.On then
		Config.Set("puffs_enabled", true)
		function puff.Step(time)
			if not puff.Model and time >= puff.Next and here() == "Pepper Patch" then
				local model, place = game.make("Puffshroom"), PLACES["Pepper Patch"]
				rawset(model, "Parent", game.world)
				puff.Model, puff.Health = model, 60
				puff.X, puff.Z = place[1] + roll(-26, 26), place[3] + roll(-20, 20)
				puff.Count += 1
				local label = game.make("TimeLabel")
				rawset(label, "Text", "9:00")
				Items.Puffshroom[model] = {
					Rarity = 1,
					RarityName = "Common",
					Level = 3,
					TimeLabel = label,
					Pos = vector3(puff.X, place[2], puff.Z),
					Field = "Pepper Patch",
				}
				Manager.EnabledTasks.puffshrooms = true
				Manager.CancelTask1("puffshrooms")
				log("PUFF comes")
			elseif puff.Model then
				--a boost goes first, so only the time it is farmed counts
				local task1 = State.Task1
				local farmed = task1 ~= nil and task1.Name == "puffshrooms" and here() == "Pepper Patch"
				puff.Time += if farmed then TICK else 0
				if body.Dead <= 0 and (puff.X - body.X) ^ 2 + (puff.Z - body.Z) ^ 2 < 25 ^ 2 then
					puff.Near += if farmed then TICK else 0
					puff.Health -= TICK
				end
				if puff.Health <= 0 then
					puff.Done += 1
					rawset(puff.Model, "Parent", false)
					Items.Puffshroom[puff.Model] = nil
					puff.Model, puff.Next = nil, time + 30
					log("PUFF gone")
				end
			end
		end
	end

	-- WORLD_BALLOON=1: a balloon at the hive that takes a minute and a half to convert, after the bag. Only an empty one
	-- gives the blessing, for an hour. The world has twelve hours a day, so it runs out after twenty minutes here
	local balloon = { On = setting("WORLD_BALLOON", 0) == 1, Full = 90, Given = 0, Left = 0, Blessed = 0, AtHive = 0 }
	if balloon.On then
		balloon.Pollen = balloon.Full
		cache.HiveBalloon = { Pollen = 1e9, LastDecayUpdate = 0, PollenReached = 1e9 }
		function balloon.Work(near)
			if not near then
				if balloon.Working then
					balloon.Left += 1
					log("BALLOON left before it was empty")
				end
				balloon.Working = false
			elseif stats.Pollen.Value <= 0 and cache.HiveBalloon then
				balloon.Working = true
				balloon.AtHive += TICK
				balloon.Pollen -= TICK
				if balloon.Pollen <= 0 then
					balloon.Working = false
					balloon.Given += 1
					balloon.Until = game.now() + 1200
					--forty minutes of the hour are over already
					tiles["Balloon Blessing"] = { TimerStart = game.now() - 2400, TimerDur = 3600, Combo = 20, Obj = game.make("tile") }
					cache.HiveBalloon = nil
					balloon.Next = game.now() + 120
					log("BALLOON is empty")
				end
			end
		end
		function balloon.Step()
			if balloon.Next and game.now() >= balloon.Next then
				balloon.Next, balloon.Pollen = nil, balloon.Full
				cache.HiveBalloon = { Pollen = 1e9, LastDecayUpdate = 0, PollenReached = 1e9 }
			end
			if balloon.Until and game.now() < balloon.Until then
				balloon.Blessed += TICK
			elseif balloon.Until then
				balloon.Until, tiles["Balloon Blessing"] = nil, nil
			end
		end
	end

	-- WORLD_LOOT=1: Mondo Chick and a Sprout take turns. Both are gone after half a minute of farming next to them, and
	-- leave thirty items all over their field, for half a minute
	local loot = { On = setting("WORLD_LOOT", 0) == 1, Next = 60, Left = {}, Got = {}, All = {}, Seen = 0 }
	if loot.On then
		Config.Set("mondo", true)
		Config.Set("mondo_loot", true)
		Config.Set("mondo_prep", false)
		Config.Set("sprouts_enabled", true)
		for field in PLACES do
			if not Items.Field[field] then
				local bucket = {}
				for key in Items.Field["Pepper Patch"] do
					bucket[key] = {}
				end
				Items.Field[field] = bucket
			end
		end
		function loot.Step(time)
			if not loot.Model and time >= loot.Next then
				loot.Seen += 1
				loot.Kind = if loot.Seen % 2 == 1 then "Mondo" else "Sprout"
				loot.Field = if loot.Kind == "Mondo" then "Mountain Top Field" else "Strawberry Field"
				loot.Model, loot.Time = game.make(loot.Kind), 0
				rawset(loot.Model, "Parent", game.world)
				local place = PLACES[loot.Field]
				if loot.Kind == "Mondo" then
					Items.Mondo = loot.Model
				else
					Items.Sprout[loot.Model] = {
						Rarity = 3,
						RarityName = "Moon",
						Pos = vector3(place[1], place[2], place[3]),
						Field = loot.Field,
					}
					Manager.EnabledTasks.sprouts = true
				end
				log(`{loot.Kind} comes`)
			elseif loot.Model then
				loot.Time += if here() == loot.Field and body.Dead <= 0 then TICK else 0
				if loot.Time >= 30 then
					rawset(loot.Model, "Parent", false)
					Items.Mondo = nil
					Items.Sprout[loot.Model] = nil
					loot.Model, loot.Next = nil, time + 60
					local place = PLACES[loot.Field]
					for _ = 1, 30 do
						ids += 1
						local id = ids
						local pos = vector3(place[1] + roll(-32, 32), body.Y, place[3] + roll(-25, 25))
						tokens[id] = { Pos = pos, End = game.now() + 30, Loot = loot.Kind }
						loot.All[loot.Kind] = (loot.All[loot.Kind] or 0) + 1
						later(function()
							on_token("Spawn", { ID = id, Pos = pos, Dur = 30, Icon = "rbxassetid://900001" })
						end)
					end
					log(`{loot.Kind} is gone`)
				end
			end
		end
	end

	for tick = 1, total / TICK do
		game.pass(TICK)
		if loot.On then
			loot.Step(game.now() - started)
		end
		if balloon.On then
			balloon.Step()
		end
		if planting.On then
			planting.Step()
		end
		local now = game.now()
		local time = now - started

		-- walking
		if body.Dead > 0 then
			body.Dead -= TICK
			if body.Dead <= 0 then
				body.X, body.Y, body.Z = HIVE[1], HIVE[2], HIVE[3]
				rawset(humanoid, "Health", 100)
				new_character()
			end
		else
			local speed = humanoid.WalkSpeed
			body.X += body.WalkX * speed * TICK
			body.Z += body.WalkZ * speed * TICK
			--the controls of the game stop the character in every frame nobody moves it
			body.WalkX, body.WalkZ = 0, 0
			if setting("WORLD_FALL", 1) == 1 then
				body.Y = ground(body.X, body.Y, body.Z, if body.Air > 0 then 17 else 5)
			elseif tick % SERVER_EVERY == 0 then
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
			if not game.items.On then
				rawset(
					stats.Pollen,
					"Value",
					math.min(stats.Pollen.Value + 1e6 / 150 * (if tiles["Scorching Star Aura"] then 3 else 1) * TICK, 1e6)
				)
			end
			share.field += TICK
			precision_sum += stacks_of("Precision") * TICK
		elseif hive_distance() < 15 then
			share.hive += TICK
		else
			share.way += TICK
		end
		if game.busy and body.Dead <= 0 and field then
			if field == "Pepper Patch" then
				home += TICK
			elseif last_field == "Pepper Patch" then
				leaves += 1
			end
			last_field = field
			for i = #cache.Quests.Active, 1, -1 do
				local name = cache.Quests.Active[i].Name
				local task = quest_info[name].Tasks[1]
				if task.Item then
					continue
				elseif task.Zone == field or not task.Zone and Field.FieldColors[field] == task.Color then
					quest_left[name] -= TICK
					if quest_left[name] <= 0 then
						quest_left[name] = 0
						table.remove(cache.Quests.Active, i)
						busy_done.quests += 1
						table.insert(new_quests, time + 90)
					end
				end
			end
			for name, data in spawners do
				if data.Field == field and Remotes.IsMobReady(name) then
					mob_near[name] = (mob_near[name] or 0) + TICK
					if mob_near[name] > 9 then
						mob_near[name], mob_time[name] = 0, now
						busy_done.mobs += 1
					end
				end
			end
		end
		if new_quests[1] and time >= new_quests[1] then
			table.remove(new_quests, 1)
			new_quest()
		end
		if phase.Value ~= "Idle" then
			local part = math.min(stats.Pollen.Value, 1e6 / 25 * TICK)
			rawset(stats.Pollen, "Value", stats.Pollen.Value - part)
			rawset(stats.Honey, "Value", stats.Honey.Value + part)
			if balloon.On then
				balloon.Work(hive_distance() <= 30)
			end
			if (stats.Pollen.Value <= 0 and not cache.HiveBalloon) or hive_distance() > 30 then
				bags += if stats.Pollen.Value <= 0 then 1 else 0
				empty_trips += if pressed_with < 1e5 then 1 else 0
				log(`BAG {math.floor(pressed_with)} done, {math.floor(stats.Pollen.Value)} left`)
				rawset(phase, "Value", "Idle")
			end
		end

		-- what the server said a moment ago
		for i = #soon, 1, -1 do
			if soon[i].At <= now then
				table.remove(soon, i).Run()
			end
		end

		-- a star shower: ten stars, one after the other. They have to be caught where they come down
		if shower_at and time >= shower_at and shower_left > 0 and field then
			shower_left -= 1
			shower_at = time + 0.35
			stars_thrown += 1
			local x = PLACES[field][1] + roll(-34, 34)
			local z = PLACES[field][3] + roll(-27, 27)
			if first_star then
				x, z, first_star = first_star[1], first_star[2], nil
			end
			table.insert(falling, { X = x, Z = z, At = now + 2 })
			later(function()
				on_effect("FallingStar", { Pos = vector3(x, body.Y, z), Target = game.player, Radius = 4 })
			end)
		end
		for i = #falling, 1, -1 do
			local star = falling[i]
			if star.At <= now then
				table.remove(falling, i)
				local old = past[(tick - SERVER_LAG) % 40] or past[tick % 40]
				local way = math.sqrt((star.X - old[1]) ^ 2 + (star.Z - old[2]) ^ 2)
				stars_caught += if way < 4.5 then 1 else 0
				if REAL and way < 4.5 then
					tile("Inspire", 5, math.min(stacks_of("Inspire") + 1, 50))
				end
				if way < 4.5 and stars_caught % 5 == 0 and nuts.Every > 0 then
					nuts.Left += 5
				end
				log(`STAR {if way < 4.5 then "caught" else "missed"}, {math.floor(way)} studs away`)
			end
		end

		-- coconuts: caught under the 13 studs wide shadow, in the moment they are down
		if nuts.Every > 0 and time >= nuts.Next and field then
			nuts.Next = time + nuts.Every * roll(0.6, 1.4)
			nuts.Left += 5
		end
		drop_nut = drop_nut
			or function(times)
				local there = State.FieldName
				if not there or not PLACES[there] then
					return
				end
				local dur = if times then math.max(4 * 0.93 ^ times, 1.6) else 2.6
				local pos = vector3(PLACES[there][1] + roll(-34, 34), body.Y, PLACES[there][3] + roll(-27, 27))
				table.insert(nuts.List, { X = pos.X, Z = pos.Z, At = game.now() + dur, Combo = times })
				later(function()
					on_effect("FallingCoconut", {
						Target = game.player,
						Friendly = true,
						Radius = 13,
						Pos = pos,
						FallDuration = 0.6,
						Dur = dur,
						Combo = times,
						ComboOwner = if times then game.player else nil,
						Points = if times then times else nil,
					})
				end)
			end
		if nuts.Left > 0 and time >= nuts.At and field then
			nuts.Left -= 1
			nuts.At = time + 0.25
			nuts.Thrown += 1
			drop_nut()
		end
		if combo.Every > 0 and time >= combo.Next and field then
			combo.Next = time + combo.Every * roll(0.7, 1.3)
			combo.Count += 1
			drop_nut(0)
		end
		for i = #nuts.List, 1, -1 do
			local nut = nuts.List[i]
			if nut.At <= now then
				table.remove(nuts.List, i)
				local old = past[(tick - SERVER_LAG) % 40] or past[tick % 40]
				local way = math.sqrt((nut.X - old[1]) ^ 2 + (nut.Z - old[2]) ^ 2)
				if nut.Combo then
					--the first one has to be caught in its blue circle, else it goes on in the field of someone else
					if way < 11.7 and body.Dead <= 0 then
						combo.Catches += 1
						combo.Best = math.max(combo.Best, nut.Combo + 1)
						if REAL then
							tile("Coconut Combo", 30, nut.Combo + 1)
						end
						if nut.Combo > 0 or way < 13 * 0.45 then
							drop_nut(nut.Combo + 1)
						end
					end
				elseif way < 11.7 and body.Dead <= 0 then
					nuts.Caught += 1
					real.Score += 4
					if game.items.Convert then
						game.items.Convert(stacks_of(`{State.FieldName} Boost`))
					end
					local part = stats.Pollen.Value * 0.1
					rawset(stats.Pollen, "Value", stats.Pollen.Value - part)
					rawset(stats.Honey, "Value", stats.Honey.Value + part)
				end
				log(
					`NUT {if way < 11.7 then "caught" else "missed"}, {math.floor(way)} studs away{if nut.Combo
						then `, combo {nut.Combo}`
						else ""}`
				)
			end
		end

		if challenges then
			local converted = math.max(heard_bag - stats.Pollen.Value, 0)
			challenges.Step(
				TICK,
				if field == State.FieldName then field else nil,
				collected - heard_tokens,
				if converted > 1e4 then converted else 0
			)
			heard_tokens, heard_bag = collected, stats.Pollen.Value
		end

		-- three targets of a bee, seen by the server a bit later and only a few times a second
		--every token of it brings its own three: a Token Link can bring several bees at once
		while (if REAL then real.Targets > 0 else time >= next_targets) and field do
			real.Targets -= 1
			next_targets = time + roll(4, 9)
			ids += 1
			log(`TARGETS {ids}`)
			local group = ids
			groups_seen += 1
			for i = 1, 3 do
				local pos = vector3(
					math.clamp(body.X + roll(-SPREAD, SPREAD), PLACES[field][1] - 32, PLACES[field][1] + 32),
					body.Y,
					math.clamp(body.Z + roll(-SPREAD, SPREAD), PLACES[field][3] - 26, PLACES[field][3] + 26)
				)
				if PHONE then
					pos = vector3(PLACES[field][1] + roll(-36, 36), body.Y, PLACES[field][3] + roll(-29, 29))
				end
				ids += 1
				seen += 1
				local id = ids
				targets[id] = { Pos = pos, End = now + TARGET_SECONDS - SHOT, Group = group, Mark = i == 3 }
				later(function()
					on_effect("LocalTargetPracticeBeam", {
						Action = "Make",
						Player = game.player,
						Pos = pos,
						ID = id,
						FEID = group,
						Mark = i == 3,
					})
				end)
			end
		end
		for id, ends in mark_ends do
			if ends < now then
				mark_ends[id], Items.Mark[id], Items.PreciseMark[id] = nil, nil, nil
			end
		end
		if tick % SERVER_EVERY == 0 then
			local old = past[(tick - SERVER_LAG) % 40] or past[tick % 40]
			for id, target in targets do
				if target.End < now then
					if REAL and target.Shot == nil then
						--the shot comes a moment after it is too late to touch it
						target.Shot = now + SHOT
					end
					if REAL and target.Shot > now then
						continue
					elseif REAL then
						drop_token(if target.Touched then "Focus" else "Red Boost", target.Pos)
						if target.Touched then
							--29 flowers with double the attack of the bee, times up to 4 with Flame Heat
							real.Score += real.Shot
								* (real.Now or 1)
								* (if stacks_of("Flame Heat") > 0 then 1 else 0.35)
							if (target.Pos.X - old[1]) ^ 2 + (target.Pos.Z - old[2]) ^ 2 < REACH_SQ then
								real.Link = true
							end
						end
					end
					--only the marked one of three: a Precise Mark
					if target.Mark and target.Touched then
						local others = 0
						for other, touched in group_hits[target.Group] or {} do
							others += if other ~= id and touched then 1 else 0
						end
						if others == 0 then
							marks += 1
							Items.Mark[id] = { Position = target.Pos, Radius = 12, Field = nil }
							Items.PreciseMark[id] = true
							mark_ends[id] = now + 15
						end
					end
					if not target.Touched then
						log(
							`MISSED {id} of {target.Group}, {math.floor(
								math.sqrt((target.Pos.X - body.X) ^ 2 + (target.Pos.Z - body.Z) ^ 2)
							)} studs away`
						)
					end
					targets[id] = nil
				elseif not target.Touched and (target.Pos.X - old[1]) ^ 2 + (target.Pos.Z - old[2]) ^ 2 < REACH_SQ then
					target.Touched = true
					group_hits[target.Group] = group_hits[target.Group] or {}
					group_hits[target.Group][id] = true
					hit += 1
					star_hits += if tiles["Scorching Star Aura"] then 1 else 0
					log(`HIT {id} of {target.Group}, {string.format("%.1f", TARGET_SECONDS - SHOT - (target.End - now))} s`)
					later(function()
						on_effect("LocalTargetPracticeBeam", { Action = "Touch", Player = game.player, ID = id })
					end)
					local open = 0
					for _, other in targets do
						open += if other.Group == target.Group and not other.Touched then 1 else 0
					end
					if open == 0 then
						groups_done += 1
						real.Link = real.Link or REAL
						tile("Precision", 60, math.min(stacks_of("Precision") + 1, 10))
					end
				end
			end
		end

		-- tokens
		if REAL and time >= next_token and field then
			next_token = time + roll(0.2, 1.8) / real.Rate
			ids += 1
			local id, left = ids, roll(0, 100)
			local kind = real.Kinds[1]
			for _, other in real.Kinds do
				if left < other.Share then
					kind = other
					break
				end
				left -= other.Share
			end
			--the bees are where the player is, most of them
			local pos = vector3(
				math.clamp(body.X + roll(-26, 26), PLACES[field][1] - 38, PLACES[field][1] + 38),
				body.Y,
				math.clamp(body.Z + roll(-24, 24), PLACES[field][3] - 30, PLACES[field][3] + 30)
			)
			local dur = kind.Dur * real.Life
			tokens[id] = { Pos = pos, End = now + dur, Kind = kind, Boost = kind.Boost }
			--Melody and Flame Fuel have the other way to write a picture
			local icon = if kind.Name == "Melody"
				then `http://www.roblox.com/asset/?id={kind.Icon}`
				else `rbxassetid://{kind.Icon}`
			later(function()
				on_token("Spawn", { ID = id, Pos = pos, Dur = dur, Icon = icon })
			end)
		elseif not REAL and time >= next_token and field then
			next_token = time + roll(0.4, 1.4)
			ids += 1
			local names = { "1442859163", "1629649299", "65867881", "1472135114", "8173559749" }
			local pos = vector3(body.X + roll(-25, 25), body.Y, body.Z + roll(-25, 25))
			local id, kind = ids, math.floor(roll(1, 5.99))
			tokens[id] = { Pos = pos, End = now + 8, Boost = kind <= 3 }
			later(function()
				on_token("Spawn", { ID = id, Pos = pos, Dur = 8, Icon = `rbxassetid://{names[kind]}` })
			end)
		end
		real.Apply = real.Apply
			or function(token)
				local kind = token.Kind
				if not kind then
					return
				end
				real.Got[kind.Name] = (real.Got[kind.Name] or 0) + 1
				if kind.Stay then
					tile(kind.Name, kind.Stay, math.min(stacks_of(kind.Name) + 1, kind.Most))
				elseif kind.Name == "Target Practice" then
					real.Targets += 1
				elseif kind.Name == "Flame Fuel" then
					for flame, ends in flames do
						flames[flame] = ends + 2
					end
				elseif kind.Name == "Inferno" then
					for i = 1, 6 do
						local flame = vector3(body.X + math.cos(i) * 10, body.Y, body.Z + math.sin(i) * 10)
						flames[flame] = game.now() + 4
						on_effect("LocalFlames", { PID = 7, P = flame, T = 4 })
					end
				end
			end
		if REAL then
			local linked = real.Link
			real.Link = false
			for id, token in tokens do
				if
					token.Kind ~= nil and token.Kind.Name == "Token Link"
					and token.End >= now
					and (token.Pos.X - body.X) ^ 2 + (token.Pos.Z - body.Z) ^ 2 < 20
				then
					linked = true
				end
			end
			real.Links += if linked then 1 else 0
			for id, token in if linked then tokens else {} do
				if token.Kind and token.Kind.Name ~= "Honey" and token.Kind.Name ~= "Token Link" then
					--it comes to the player
					token.Pos = vector3(body.X, body.Y, body.Z)
				end
			end
		end
		for id, token in tokens do
			if token.End < now then
				tokens[id] = nil
			elseif token.Loot and (token.Pos.X - body.X) ^ 2 + (token.Pos.Z - body.Z) ^ 2 < 20 then
				tokens[id] = nil
				loot.Got[token.Loot] = (loot.Got[token.Loot] or 0) + 1
				on_token("Collect", { ID = id })
			elseif (token.Pos.X - body.X) ^ 2 + (token.Pos.Z - body.Z) ^ 2 < 20 then
				tokens[id] = nil
				collected += 1
				real.Apply(token)
				--every 40th Boost Token, half a minute apart at least
				boost_tokens += if token.Boost then 1 else 0
				battle_tokens = if time < x_ready
					then battle_tokens
					else battle_tokens + (if REAL then if token.Kind.Battle then 1 else 0 elseif ids % 3 == 0 then 0 else 1)
				if REAL and token.Boost and time >= real.StarReady then
					real.StarSize += 1
					if real.StarSize >= 30 then
						real.StarSize, real.StarReady, star_at = 0, time + 60, time
					end
				end
				--with the options of it turned off nothing listens
				pcall(game.fire, "PlayerAbilityEvent", {
					["X-Flame"] = { Action = "Update", Values = { battle_tokens } },
					["Scorching Star"] = if REAL and time < real.StarReady
						then { Action = "Remove" }
						else { Action = "Update", Values = { if REAL then real.StarSize else math.min(boost_tokens, 29) } },
				})
				if battle_tokens >= 25 then
					battle_tokens, x_ready = 0, time + 20
					x_flames += 1
					for i = -7, 7 do
						for _, side in { 1, -1 } do
							local flame = vector3(body.X + i * 4, body.Y, body.Z + i * 4 * side)
							flames[flame] = now + 5
							on_effect("LocalFlames", { PID = 7, P = flame, T = 5 })
						end
					end
					pcall(game.fire, "PlayerAbilityEvent", { ["X-Flame"] = { Action = "Use" } })
				end
				if boost_tokens >= SHOWER_TOKENS and time >= shower_ready and setting("WORLD_SHOWERS", 1) == 1 then
					boost_tokens, shower_ready = 0, time + 30
					shower_at, shower_left = time + 1, 10
					--WORLD_GUIDE=1: the big star shows where the first small one falls
					if setting("WORLD_GUIDE", 0) == 1 and field then
						shower_at = time + 1.5
						first_star = { PLACES[field][1] + roll(-34, 34), PLACES[field][3] + roll(-27, 27) }
						on_effect("StarShowerGuide", {
							Pos1 = vector3(body.X, body.Y, body.Z),
							Pos2 = vector3(first_star[1], body.Y, first_star[2]),
						})
					end
				end
				on_token("Collect", { ID = id })
			end
		end

		if game.anomaly then
			if not anomaly.Ends and time >= anomaly.Next then
				anomaly.Ends, anomaly.Next = time + 180, time + 420
				anomaly.Runs += 1
				for i = 1, 3 do
					anomaly.Models[i] = new_bramble()
				end
				log("ANOMALY")
			elseif anomaly.Ends and time >= anomaly.Ends then
				anomaly.Ends = nil
			end
			if anomaly.Ends and field == "Rose Field" and body.Dead <= 0 then
				anomaly.With += TICK
				for i, model in anomaly.Models do
					local top = model.Top.Position
					if (top.X - body.X) ^ 2 + (top.Z - body.Z) ^ 2 < 14 ^ 2 then
						anomaly.Near += TICK
						model.Values.Meter += 100 / 12 * TICK
						if model.Values.Meter >= 100 then
							anomaly.Done += 1
							anomaly.Models[i] = new_bramble()
							log("BRAMBLE defeated")
						end
						break
					end
				end
			end
		end

		-- lobs: caught where the server saw the player, when the ball is close to the ground
		if lob_rate > 0 and time >= next_lob and field then
			next_lob = time + 60 / lob_rate * roll(0.3, 1.7)
			ids += 1
			local turn, far, place = roll(0, 2 * math.pi), roll(24, 32), PLACES[field]
			local walls = {
				MinX = place[1] - 36,
				MaxX = place[1] + 36,
				MinZ = place[3] - 29,
				MaxZ = place[3] + 29,
			}
			local start = vector3(body.X, body.Y + 3, body.Z)
			local goal = vector3(
				math.clamp(body.X + math.cos(turn) * far, walls.MinX, walls.MaxX),
				body.Y - 3,
				math.clamp(body.Z + math.sin(turn) * far, walls.MinZ, walls.MaxZ)
			)
			local ground = if roll(0, 1) < 0.3 then 2 else 0
			local ball = {
				Flight = LobPath.Make(start, goal, body.Y - 3, nil, nil, 2),
				Start = now,
				Ground = ground,
				Walls = walls,
			}
			lobs[ids] = ball
			lobs_thrown += 1
			on_effect("Lob", {
				ID = ids,
				Start = start,
				Goal = goal,
				FloorY = body.Y - 3,
				FlightTime = 2,
				StartTime = now,
				GroundBounces = ground,
				Walls = walls,
				Icon = "rbxassetid://1442700745",
			})
		end
		if tick % SERVER_EVERY == 0 then
			local old = past[(tick - SERVER_LAG) % 40] or past[tick % 40]
			for id, ball in lobs do
				local kind, age = LobPath.NextTurn(ball.Flight, 2, ball.Walls, ball.Ground > 0)
				if kind and now >= ball.Start + age then
					local pos, velocity
					if kind == "Land" then
						local _, at, up = LobPath.Rebound(ball.Flight)
						pos, velocity = at, up
						ball.Ground -= 1
						lob_bounces += 1
					else
						pos, velocity = LobPath.Reflect(ball.Flight, age, ball.Walls, 2)
					end
					ball.Start += age
					ball.Flight = LobPath.MakeFrom(pos, velocity, ball.Flight.Gravity, ball.Flight.FloorY)
				end
				local at = LobPath.PositionAt(ball.Flight, now - ball.Start)
				local falls = ball.Flight.Velocity.Y < ball.Flight.Gravity * (now - ball.Start)
				local distance = (at.X - old[1]) ^ 2 + (at.Z - old[2]) ^ 2 + (at.Y - body.Y) ^ 2
				if body.Dead <= 0 and falls and distance < 81 then
					lobs[id] = nil
					lobs_caught += 1
					if REAL and real.Apply then
						--a lob is a token that flies
						real.Apply({ Kind = real.Kinds[math.floor(roll(1, #real.Kinds - 0.01))] })
					end
					on_effect("Lob", { Caught = id, By = game.player.UserId })
				elseif now - ball.Start > ball.Flight.TimeFloor and ball.Ground <= 0 then
					log(`LOB {id} lost, {math.floor(math.sqrt((at.X - body.X) ^ 2 + (at.Z - body.Z) ^ 2))} studs away`)
					lobs[id] = nil
				end
			end
		end

		-- flames and the star
		if time >= next_flame and field then
			next_flame = time + roll(0.5, 2)
			local flame = vector3(body.X + roll(-20, 20), body.Y, body.Z + roll(-20, 20))
			flames[flame] = now + 4
			on_effect("LocalFlames", { PID = 7, P = flame, T = 4 })
			if not REAL then
				tile("Flame Heat", 20, 1)
			end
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
		if REAL and near > 0 then
			tile("Flame Heat", 8, 1)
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

		if time >= star_at and setting("WORLD_STAR", 1) == 1 then
			star_at = if REAL then math.huge else time + 110
			stars += 1
			tile("Scorching Star Aura", 45, if REAL then 1 else math.floor(roll(80, 250)))
		end
		if REAL and field and body.Dead <= 0 then
			local star = tiles["Scorching Star Aura"]
			if star and star.TimerStart + star.TimerDur > now then
				star.Combo = math.min(star.Combo + near * real.Grow * TICK, 250)
			end
			--red pollen: boosts, stars and critical hits, like the buffs of the game say
			--a Precise Mark helps while the player is in it
			local inside = 0
			for id in mark_ends do
				local mark = Items.Mark[id]
				if mark and (mark.Position.X - body.X) ^ 2 + (mark.Position.Z - body.Z) ^ 2 < mark.Radius ^ 2 then
					inside += 1
				end
			end
			inside = math.min(inside, 3)
			real.InMarks = (real.InMarks or 0) + inside * TICK
			local critical = math.min(0.25 + 0.03 * stacks_of("Focus") + 0.07 * inside, 1)
			local power = 1 + stacks_of("Melody")
			local super = 0.02 * stacks_of("Precision") + 0.07 * inside
			local rate = (1 + 0.2 * stacks_of("Red Boost"))
				* (1 + stacks_of("Inspire"))
				* (if stacks_of("Baby Love") > 0 then 2 else 1)
				* (if stacks_of("Scorching Star Aura") > 0 then 2 + 3 * stacks_of("Scorching Star Aura") / 250 else 1)
				* (if stacks_of("Coconut Combo") > 0 then 1.2 + 0.8 * stacks_of("Coconut Combo") / 100 else 1)
				* (1 + critical * power * (1 + super * 2))
			local breeze = tiles["Cool Breeze"]
			if breeze then
				local part = math.clamp(breeze.TimerStart + breeze.TimerDur - now, 0, 900) / 900
				rate *= (1.05 + 0.2 * part) * (1.01 + 0.04 * part)
			end
			--flowers are empty where the player stand.Tasks
			rate *= if time - stand.From > 1 then 0.6 else 1
			if game.items.Rate then
				rate *= game.items.Rate(time, TICK, rate, stacks_of(`{field} Boost`))
			end
			real.Score += rate * TICK
			real.Now = rate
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

		if boss.Step then
			boss.Step(time)
		end
		if puff.Step then
			puff.Step(time)
		end
		if vicious.Step then
			vicious.Step(time)
		end
		if mobs.Step then
			mobs.Step(time)
		end
		if fight.Step then
			fight.Step(time, collected, started)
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


		-- a player who tries out the menu: changes something, and puts it back a bit later
		if game.chaos then
			for index = #changes, 1, -1 do
				local change = changes[index]
				if time >= change.Until or time > calm_from then
					table.remove(changes, index)
					log(`CHAOS {change.ID} back to {change.Old}`)
					Config.Set(change.ID, change.Old)
				end
			end
			if time >= next_change and time < calm_from then
				next_change = time + roll(2, 15)
				local pick, id = roll(0, 1), nil
				local new, length = nil, roll(3, 60)
				if pick < 0.15 then
					id, new, length = "autofarm", false, roll(0.1, 12)
				elseif pick < 0.3 then
					id, new = "field", FIELDS[math.floor(roll(1, #FIELDS + 0.99))]
				elseif pick < 0.4 then
					local mode = import("@s/plus/boost_mode")
					if mode.Current() then
						mode.Stop()
					else
						mode.Start(({ "Easy", "Medium", "Max" })[math.floor(roll(1, 3.99))])
					end
					log(`CHAOS boost {mode.Current() ~= nil}`)
				elseif pick < 0.45 then
					rawset(humanoid, "Health", 0)
					resets -= 1
					log("CHAOS died")
				else
					id = change_ids[math.floor(roll(1, #change_ids + 0.99))]
					local slider = Config.Sliders[id]
					if slider then
						new = Config.GetSliderValue(
							roll(slider.Min, slider.Max),
							slider.Min,
							slider.Max,
							if slider.Options then slider.Options.Step else nil
						)
					else
						new = not Config.State[id]
					end
				end
				local open = false
				for _, change in changes do
					open = open or change.ID == id
				end
				if id and not open then
					log(`CHAOS {id} = {new}`)
					table.insert(changes, { ID = id, Old = Config.State[id], Until = time + length })
					Config.Set(id, new)
				end
			end
			if time > calm_from and not calm then
				calm = true
				import("@s/plus/boost_mode").Stop()
			--a trip that was asked for by turning something on may still go on
			elseif time > calm_from + 120 and at_home() then
				calm_seconds += TICK
				calm_field += if field == "Pepper Patch" and body.Dead <= 0 then TICK else 0
			end
		end

		-- the player starts a boost after six minutes
		if
			not game.chaos
			and not game.busy
			and not game.anomaly
			and not game.rbc
			and not boost_started
			and process.env.WORLD_BOOST ~= "0"
			and not game.watch.On
			and not fight.On
			and time > 360
		then
			boost_started = true
			Config.State.boost_length = tonumber(process.env.WORLD_BOOST) or 5
			local ok, text = import("@s/plus/boost_mode").Start(game.level)
			if not ok then
				report("world", `the boost did not start: {text}`)
			end
		end

		game.seconds = time
		if game.maker.Step then
			game.maker.Step(time)
		end
		if game.stick.Step then
			game.stick.Step(time)
		end
		if game.watch.Step then
			game.watch.Step(time, field, TICK)
		end

		-- the script
		game.fire("Heartbeat", TICK)
		local moved_before = body.WalkX ~= 0 or body.WalkZ ~= 0
		for i = 1, #game.background do
			local thread = game.background[i]
			if coroutine.status(thread) ~= "suspended" then
				continue
			end
			local wake = wakes[thread]
			if wake == "respawn" and body.Dead > 0 or type(wake) == "number" and wake > now then
				continue
			end
			local before = os.clock()
			local ok, wanted = coroutine.resume(thread, TICK)
			local took = (os.clock() - before) * 1000
			busy += took
			if took > 4 then
				hitches += 1
				log(string.format("SLOW %.1f ms %s", took, debug.traceback(thread):gsub("\n", " < "):sub(1, 260)))
			end
			if took > slowest then
				local task2 = State.Task2
				slowest = took
				slowest_at =
					`{if task2 then task2.Name else "none"} at {time // 60}:{time % 60 // 1} {State.StatusText}`
			end
			if not ok then
				report("world", wanted)
			end
			wakes[thread] = if wanted == "respawn" then wanted elseif type(wanted) == "number" then now + wanted else nil
		end

		-- a frame without a direction stops the character
		if field and body.Dead <= 0 and field == State.FieldName then
			if body.WalkX == 0 and body.WalkZ == 0 and not moved_before then
				halts += 1
				local task2 = State.Task2
				local who = if task2 then task2.Name else "between tasks"
				halts_in[who] = (halts_in[who] or 0) + 1
			end
			field_ticks += 1
		end

		if (body.X - stand.X) ^ 2 + (body.Z - stand.Z) ^ 2 > 1 or not field or phase.Value ~= "Idle" or body.Dead > 0 then
			stand.X, stand.Z, stand.From = body.X, body.Z, time
		elseif time - stand.From > 1 then
			local task2 = State.Task2
			local who = if task2 then task2.Name else "between tasks"
			stand.Tasks[who] = (stand.Tasks[who] or 0) + (if time - stand.From <= 1 + TICK then 1 else TICK)
			if time - stand.From > stand.Longest then
				stand.Longest, stand.Task = time - stand.From, `{who} at {time // 60}:{time % 60 // 1}`
			end
		end

		-- standing around
		local task1, task2 = State.Task1, State.Task2
		local name = `{if task1 then task1.Name else "none"}/{if task2 then task2.Name else "none"}`
		tasks[name] = (tasks[name] or 0) + TICK
		if name ~= last_name then
			last_name = name
			log(`{name} {State.StatusText or ""}`)
		end
		if (body.X - last_x) ^ 2 + (body.Z - last_z) ^ 2 > 9 or phase.Value ~= "Idle" or body.Dead > 0 then
			last_x, last_z, still_since = body.X, body.Z, time
		elseif time - still_since > longest_still then
			longest_still, still_task = time - still_since, `{name} at {time // 60}:{time % 60 // 1} {State.StatusText}`
		end
		if process.env.WORLD_LOG and time - still_since > 15 and tick % 200 == 0 then
			for _, thread in game.background do
				local trace = debug.traceback(thread)
				if
					trace:find("Farm\n", 1, true)
					or trace:find("run_fallback", 1, true)
					or trace:find("run_task", 1, true)
				then
					log(`STUCK {trace:gsub("\n", " < "):sub(1, 600)}`)
				end
			end
		end
		local boost = import("@s/plus/boost_mode").Current()
		if boost and boost.Phase == "Boost" then
			real.Boost = (real.Boost or 0) + TICK
			real.BoostHome = (real.BoostHome or 0) + (if field == "Pepper Patch" then TICK else 0)
		end
		if boost and boost.Phase == "Booster" and field == "Pepper Patch" and phase.Value == "Idle" then
			--it was at the hive before this, and the booster is on the way
			detour += TICK
		elseif boost and boost.Phase == "Boost" then
			prepared_at = prepared_at or time
		elseif boost_started and not boost then
			boost_over = true
		end
	end

	local expect_later: any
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
	print(
		string.format(
			"Precision x%.1f, %d of %d groups complete, %d Precise Marks",
			precision_sum / math.max(share.field, 1),
			groups_done,
			groups_seen,
			marks
		)
	)
	print(string.format("lobs: %d of %d caught, %d bounced", lobs_caught, lobs_thrown, lob_bounces))
	print(string.format("X-Flames: %d", x_flames))
	if real.Boost then
		print(
			string.format("boost: %.0f s, %.0f%% of it in the field", real.Boost, real.BoostHome / real.Boost * 100)
		)
	end
	if mobs.On then
		print(
			string.format(
				"mobs: %.0f tokens a minute while they follow, %d hits in %.0f minutes",
				mobs.Tokens / math.max(mobs.Time / 60, 1),
				mobs.Hits,
				mobs.Time / 60
			)
		)
	end
	if vicious.On then
		print(
			string.format(
				"Vicious Bee: %d of %d thorns hit, %.0f%% of the time within 30 studs",
				vicious.Hits,
				vicious.Count,
				vicious.Near / math.max(vicious.Time, 1) * 100
			)
		)
	end
	if puff.On then
		print(
			string.format(
				"Puffshrooms: %d of %d, %.0f%% of their time within 25 studs",
				puff.Done,
				puff.Count,
				puff.Near / math.max(puff.Time, 1) * 100
			)
		)
	end
	if boss.On then
		print(
			string.format(
				"Windy Bee: %d fights, %d hits, %.1f%% of the time too close",
				boss.Fights,
				boss.Hits,
				boss.Close / math.max(boss.Time, 1) * 100
			)
		)
	end
	print(string.format("showers: %d of %d stars caught", stars_caught, stars_thrown))
	if REAL then
		local kinds = {}
		for name, count in real.Got do
			table.insert(kinds, `{name} {count}`)
		end
		table.sort(kinds)
		print(
			string.format(
				"score: %.2f a second in the field; %d links, in %.2f marks, %s",
				real.Score / total,
				real.Links,
				(real.InMarks or 0) / math.max(share.field, 1),
				table.concat(kinds, ", ")
			)
		)
	end
	print(
		string.format(
			"coconuts: %d of %d caught, %d combos with %d catches, %d in a row",
			nuts.Caught,
			nuts.Thrown,
			combo.Count,
			combo.Catches,
			combo.Best
		)
	)
	local standing, stood = {}, 0
	for who, seconds in stand.Tasks do
		table.insert(standing, string.format("%s %.0f s", who, seconds))
		stood += seconds
	end
	table.sort(standing)
	print(
		string.format(
			"stood in the field for over a second: %.1f%% of the time, %.1f s at most in %s (%s)",
			stood / math.max(share.field, 1) * 100,
			stand.Longest,
			stand.Task,
			table.concat(standing, ", ")
		)
	)
	if game.busy then
		print(
			string.format(
				"busy: %d%% in Pepper Patch, left it %d times an hour, %d quests, %d mobs, %d toys, Precision x%.1f",
				home / total * 100,
				leaves / total * 3600,
				busy_done.quests,
				busy_done.mobs,
				busy_toys,
				precision_sum / math.max(share.field, 1)
			)
		)
	end
	if challenges then
		local done = challenges.Done
		print(
			string.format(
				"challenges: %d, %d rounds, best %d, %.0f s a round, %.0f s from one to the next, %.0f%% in menus, %d locks, %d kept, %d golden",
				done.Challenges,
				done.Rounds,
				done.Best,
				done.RoundSum / math.max(done.Rounds, 1),
				done.Walk / math.max(done.Rounds, 1),
				done.Menu / total * 100,
				done.Locks,
				done.Kept,
				done.Gold
			)
		)
		expect_later = function(expect)
			expect(done.Rounds >= 5, `only {done.Rounds} rounds`)
		end
	end
	if game.anomaly then
		print(
			string.format(
				"anomalies: %d, %d%% of their time in the field, %d%% of that near a Bramble, %d Brambles",
				anomaly.Runs,
				anomaly.With / (anomaly.Runs * 180) * 100,
				anomaly.Near / math.max(anomaly.With, 1) * 100,
				anomaly.Done
			)
		)
		expect_later = function(expect)
			expect(anomaly.With / (anomaly.Runs * 180) > 0.6, "it was not in the field of the anomaly")
			--in 120 games it was never below 57%, and without Farm In The Right Place never more than 46%
			expect(anomaly.Near / anomaly.With > 0.52, "it did not stay near the Brambles")
		end
	end
	print(
		string.format(
			"the script took %.3f ms a frame, %.1f ms at most in %s",
			busy / (total / TICK),
			slowest,
			slowest_at
		)
	)
	local halting = {}
	for who, count in halts_in do
		if count / field_ticks >= 0.005 then
			table.insert(halting, string.format("%s %.1f%%", who, count / field_ticks * 100))
		end
	end
	table.sort(halting)
	print(
		string.format(
			"walking: no direction in %.1f%% of the frames in a field: %s",
			halts / math.max(field_ticks, 1) * 100,
			table.concat(halting, ", ")
		)
	)
	print(`longest stand still {math.floor(longest_still)} s in {still_task}`)
	local parts = {}
	for i = 1, math.min(#spent, 9) do
		parts[i] = `{spent[i][1]} {math.floor(spent[i][2] / total * 100 + 0.5)}%`
	end
	print(table.concat(parts, ", "))
	print(import("@s/plus/farm_check").Text())
	if game.items.On then
		print(game.items.Text())
	end
	if game.watch.On then
		print(game.watch.Text())
		expect_later = game.watch.Check
	end
	if game.stick.On then
		print(game.stick.Text())
		expect_later = game.stick.Check
	end
	if game.maker.On then
		print(game.maker.Text())
		expect_later = game.maker.Check
	end
	if fight.On then
		print(fight.Text())
		expect_later = fight.Check
	end

	if balloon.On then
		print(
			string.format(
				"balloon: %d blessings for %d%% of the time, left %d times before the end, %d s at the hive",
				balloon.Given,
				balloon.Blessed / total * 100,
				balloon.Left,
				balloon.AtHive
			)
		)
		expect_later = function(expect)
			expect(balloon.Given >= 3 and balloon.Blessed / total > 0.85, `{balloon.Given} blessings`)
			expect(balloon.Left == 0, `the balloon was left {balloon.Left} times before it was empty`)
			expect(balloon.AtHive <= balloon.Given * balloon.Full + balloon.Full, "it stays at the hive too long")
		end
	end
	if loot.On then
		local shares = {}
		for kind, all in loot.All do
			shares[kind] = (loot.Got[kind] or 0) / all
			print(`loot: {loot.Got[kind] or 0} of {all} items of {kind} collected`)
		end
		expect_later = function(expect)
			expect((shares.Mondo or 0) > 0.7, `only {(shares.Mondo or 0) * 100 // 1}% of what Mondo Chick left`)
			expect((shares.Sprout or 0) > 0.7, `only {(shares.Sprout or 0) * 100 // 1}% of what Sprouts left`)
		end
	end
	if planting.On then
		--the buff of each nectar, weighted in the order that red hives want them
		local WEIGHTS = { Invigorating = 1, Refreshing = 1, Satisfying = 0.7, Motivating = 0.5, Comforting = 0.3 }
		local value, full, list = 0, 0, {}
		for nectar, weight in WEIGHTS do
			local average = planting.Sum[nectar] / planting.Time
			value += weight * (average / 24) ^ 0.7
			full += weight
			table.insert(list, string.format("%s %.1f h", nectar, average))
		end
		table.sort(list)
		expect_later = function(expect)
			expect(planting.Count >= 6 and planting.Lost == 0, `{planting.Count} planters harvested, {planting.Lost} refused`)
			expect(planting.Away / total < 0.2, `planters took {planting.Away // 60} minutes`)
		end
		print(
			string.format(
				"planters: %d planted, %d harvested, %d refused, away for %.1f%% of the time. Nectar %.0f%%: %s",
				planting.Planted,
				planting.Count,
				planting.Lost,
				planting.Away / total * 100,
				value / full * 100,
				table.concat(list, ", ")
			)
		)
	end

	local Errors = import("@s/plus/errors")
	if Errors.Count() > 0 then
		report("world", Errors.Text())
	end
	local function expect(fine, what)
		if not fine then
			report("world", what)
		end
	end
	expect(share.field > 0 and collected > 0, "nothing was farmed")
	if expect_later then
		expect_later(expect)
	end
	--WORLD_LEAST=45: so many of 100 targets have to be hit
	local least = setting("WORLD_LEAST", 0)
	expect(hit / math.max(seen, 1) * 100 >= least, `only {hit} of {seen} targets hit`)
	if boss.On then
		--it was 48 in five fights before the way out was played first, and with the dodging 3 in twelve
		expect(boss.Fights >= 3 and boss.Hits <= boss.Fights * 1.5, `{boss.Hits} hits in {boss.Fights} fights`)
	elseif mobs.On then
		--before there was a step aside it was 41 to 89 hits in six minutes
		expect(mobs.Hits / mobs.Time * 60 < 5, `{mobs.Hits} hits in {mobs.Time // 60} minutes`)
		expect(mobs.Tokens / mobs.Time * 60 > 45, "nothing was collected while mobs followed")
	elseif vicious.On then
		expect(
			vicious.Count > 100 and vicious.Hits / vicious.Count < 0.025,
			`{vicious.Hits} of {vicious.Count} thorns hit`
		)
		expect(vicious.Near / vicious.Time > 0.8, "it did not stay near Vicious Bee")
	elseif puff.On then
		expect(puff.Done >= 3 and puff.Near / puff.Time > 0.85, `only {puff.Near // 1} of {puff.Time // 1} s near Puffshrooms`)
	end
	if game.busy then
		print(`Gumdrops for a quest: {drops_in} in the field, {drops_out} elsewhere`)
		expect(drops_out == 0 and drops_in >= 60, `{drops_in} Gumdrops in the field and {drops_out} elsewhere`)
		expect(busy_done.quests > 3 and busy_done.mobs > 3 and busy_toys > 3, "quests, mobs or toys were left out")
		if game.stay ~= 0 then
			expect(home / total > 0.25, `only {math.floor(home / total * 100)}% of the time in the own field`)
			expect(leaves / total * 3600 < 8, `it left the field {leaves} times`)
		end
	elseif game.chaos then
		expect(calm_seconds > 60, "the trips never end")
		print(`after the menu was left alone: {math.floor(calm_field / calm_seconds * 100)}% in Pepper Patch`)
		--in a shorter time the way from the hive is too much of it
		if calm_seconds > 200 then
			expect(calm_field / calm_seconds > 0.7, "it does not farm like before after options were changed")
		end
		--a booster is below a platform, and nobody falls in this world: every try there takes half a minute
		expect(longest_still < 90, `it stood still for {math.floor(longest_still)} s in {still_task}`)
	elseif not game.everything and not game.anomaly and not game.rbc and not boss.On and not puff.On and not vicious.On and not mobs.On and not fight.On and not game.maker.On and not game.stick.On and not game.watch.On and least == 0 and not planting.On and not loot.On and not balloon.On then
		expect(
			share.field / total > (if setting("WORLD_STAR", 1) == 1 then 0.7 else 0.5),
			`only {math.floor(share.field / total * 100)}% of the time in the field`
		)
		expect(empty_trips <= 1, `{empty_trips} trips to the hive with an empty bag`)
		expect(resets == 0, `the script reset the character {resets} times`)
		expect(longest_still < 30, `it stood still for {math.floor(longest_still)} s in {still_task}`)
		if PHONE then
			--a target that is left out leaves a Red Boost, so complete groups count and not every single one
			expect(hit / seen > 0.35, `only {math.floor(hit / seen * 100)}% of the targets were hit`)
			if REAL then
				--in four games it was 36 to 47, and 28 to 35 before there was one plan for everything
				local score = real.Score / total
				expect(score > 33, string.format("the score is only %.1f", score))
				expect(combo.Best >= 8, `only {combo.Best} Combo Coconuts in a row`)
			end
			expect(stars_caught / stars_thrown > 0.18, `only {stars_caught} of {stars_thrown} falling stars`)
		else
			expect(precision_sum / share.field > 7, string.format("Precision was only x%.1f", precision_sum / share.field))
		end
		expect(boost_over, "the boost never ended")
		expect(detour < 3, `{math.floor(detour)} s in the field before the way to the booster`)
		expect(prepared_at and prepared_at < 600, `the boost was ready after {(prepared_at or 0) - 360} s`)
		if game.micros == 0 then
			-- the ready-made config uses nothing up while farming
			for item, count in used_outside do
				report("world", `{count} {item} were used without a boost`)
			end
			local most = Config.State.boost_micros_most
			--100 of 200 are kept. Easy takes none
			local flakes = used.Snowflake or 0
			expect(if game.level == "Easy" then flakes == 0 else flakes >= 60 and flakes <= 100, `{flakes} Snowflakes`)
			for item, option in { Gumdrops = "boost_gumdrops", Coconut = "boost_coconuts", ["Cloud Vial"] = "boost_clouds" } do
				local limit = if Config.State[option] then Config.State[`{option}_most`] else 0
				local count = used[item] or 0
				expect(count <= limit and count >= limit * 0.5, `{count} of {limit} {item} in one boost`)
			end
			expect(
				(used["Micro-Converter"] or 0) <= most,
				`{used["Micro-Converter"]} of {most} Micro-Converters in one boost`
			)
		end
		if game.micros > 0 then
			local left = cache.Eggs["Micro-Converter"]
			expect(left >= 2 and left < game.micros, `{left} Micro-Converters are left, 2 are kept`)
			expect(star_micros > 0, "no Micro-Converter was used in a star")
		end
	end
	return true
end

-- Run from the repo root with lune run tests/lobs.luau
-- What lobs are, where they land and which one is worth walking to. Returns a small LobPath like the one of the
-- game, tests/world.luau throws its lobs with it.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")
local vector3 = roblox.Vector3.new

-- straight on over the ground, up and down like a thrown ball
local LobPath = { BALL_DIAMETER = 4 }
function LobPath.MakeFrom(pos, velocity, gravity, floor, top)
	local up, high = velocity.Y, math.max(pos.Y - floor, 0)
	local seconds = (up + math.sqrt(up * up + 2 * gravity * high)) / gravity
	return {
		From = pos,
		Velocity = velocity,
		Gravity = gravity,
		FloorY = floor,
		TopY = top or floor,
		TimeFloor = seconds,
		GoalX = pos.X + velocity.X * seconds,
		GoalZ = pos.Z + velocity.Z * seconds,
	}
end
function LobPath.Make(start, goal, floor, top, _, seconds)
	seconds = seconds or 2
	local gravity = 40
	local up = (gravity * seconds * seconds / 2 - (start.Y - floor)) / seconds
	local velocity = vector3((goal.X - start.X) / seconds, up, (goal.Z - start.Z) / seconds)
	return LobPath.MakeFrom(start, velocity, gravity, floor, top)
end
function LobPath.PositionAt(flight, age)
	local v = flight.Velocity
	return vector3(
		flight.From.X + v.X * age,
		flight.From.Y + v.Y * age - flight.Gravity * age * age / 2,
		flight.From.Z + v.Z * age
	)
end
function LobPath.NextTurn(flight, radius, walls, ground)
	local wall
	for _, side in if walls then { { "X", walls.MinX, walls.MaxX }, { "Z", walls.MinZ, walls.MaxZ } } else {} do
		local from, speed = flight.From[side[1]], flight.Velocity[side[1]]
		if speed ~= 0 then
			local at = ((if speed > 0 then side[3] - radius else side[2] + radius) - from) / speed
			wall = if at > 1e-6 and at < math.min(wall or math.huge, flight.TimeFloor) then at else wall
		end
	end
	if wall then
		return "Wall", wall
	elseif ground then
		return "Land", flight.TimeFloor
	end
	return nil
end
function LobPath.Rebound(flight)
	local v = flight.Velocity
	return flight.TimeFloor, LobPath.PositionAt(flight, flight.TimeFloor), vector3(v.X, 20, v.Z)
end
function LobPath.Reflect(flight, age, walls, radius)
	local pos, v = LobPath.PositionAt(flight, age), flight.Velocity
	local x, z = v.X, v.Z
	if pos.X <= walls.MinX + radius + 0.01 or pos.X >= walls.MaxX - radius - 0.01 then
		x = -x
	else
		z = -z
	end
	return pos, vector3(x, v.Y - flight.Gravity * age, z)
end

if debug.info(1, "s") == '[string "lob_path"]' then
	return LobPath
end

local function near(a, b)
	return math.abs(a - b) < 0.05
end
local Core = luau.load(fs.readFile("src/features/lobs_core.luau"), { debugName = "lobs_core" })()

-- names
local names = { [1442725244] = "Bomb", [55] = "Bomb+", [1442700745] = "Rage" }
assert(Core.Name(names, "rbxassetid://1442700745", nil, 1, 1) == "Rage")
assert(Core.Name(names, "http://www.roblox.com/asset/?id=1442700745", nil, 1, 1) == "Rage", "the old kind of address")
assert(Core.Name(names, "rbxassetid://1442725244", nil, 250 / 255, 250 / 255) == "Buzz Bomb")
assert(Core.Name(names, "rbxassetid://1442725244", nil, 248 / 255, 40 / 255) == "Red Bomb")
assert(Core.Name(names, "rbxassetid://55", nil, 70 / 255, 251 / 255) == "Blue Bomb+")
assert(Core.Name(names, "rbxassetid://777", true, 1, 1) == "Other Items")
assert(Core.Name(names, "rbxasset://textures/x.png", nil, 1, 1) == "Other Lobs", "a new kind of lob")
assert(Core.Key("Red Bomb+") == "lobs_red_bomb+" and Core.Key("Buzz Bomb") == "lobs_buzz_bomb")

-- every kind has its own options, and no picture belongs to two
local keys, ids = {}, {}
for _, lob in luau.load(fs.readFile("src/utils/constants/lobs.luau"), { debugName = "lobs" })() do
	local key = Core.Key(lob.Name)
	assert(not keys[key], key)
	keys[key] = true
	for _, id in lob.Ids or {} do
		assert(not ids[id], `{lob.Name} and {ids[id]} have the same picture`)
		ids[id] = lob.Name
	end
end
for _, name in
	{ "Red Bomb", "Red Bomb+", "Blue Bomb", "Blue Bomb+", "Buzz Bomb", "Buzz Bomb+", "Other Items", "Other Lobs" }
do
	assert(keys[Core.Key(name)], `{name} has no options`)
end

-- which one
local function lob(id, at, x, z, priority)
	return { ID = id, Landings = { { At = at, X = x, Z = z } }, Priority = priority or 1 }
end
local function pick(targets, speed)
	return Core.Pick(targets, 0, 0, 0, 5, speed or 30)
end
assert(pick({}) == nil)
assert(pick({ lob(1, 2, 10, 0) }, 0) == nil, "somebody who can't walk")
local one = pick({ lob(1, 2, 35, 0) })
assert(one.ID == 1 and near(one.Slack, 2 - 1 - 0.15), one.Slack)
assert(pick({ lob(1, 1, 40, 0) }) == nil, "too far to be there in time")
assert(pick({ lob(1, 1, 200, 0), lob(2, 3, 20, 0) }).ID == 2)
--the near one lands first, then there is time for the other
assert(pick({ lob("far", 2.5, 35, 0), lob("near", 1, 10, 0) }).ID == "near")
--only one of them can be caught
assert(pick({ lob("left", 1, -25, 0), lob("right", 1.1, 25, 0, 5) }).ID == "right", "the priority decides")
--two small ones are worth more than one
assert(pick({ lob("alone", 1, -25, 0), lob("first", 1, 25, 0), lob("second", 1.8, 40, 0) }).ID == "first")
--the first landing is lost, but it bounces
local bounced = Core.Pick(
	{ { ID = 1, Landings = { { At = 0.5, X = 40, Z = 0 }, { At = 2, X = 45, Z = 0 } }, Priority = 1 } },
	0,
	0,
	0,
	5,
	30
)
assert(bounced and bounced.At == 2 and bounced.X == 45)
--waiting for half of what is left never makes it too late
assert(Core.Spare(1) == 0.5 and Core.Spare(-1) == 0)

-- lobs that nobody can catch
local luck = Core.NewLuck()
for i = 1, 4 do
	luck.Missed(i)
end
assert(not luck.Paused(4))
luck.Caught()
for i = 5, 9 do
	assert(not luck.Paused(i))
	luck.Missed(i)
end
assert(luck.Paused(10) and not luck.Paused(100))

-- the flight, by the rules of the game
local time, cancelled = 1000, 0
local bucket, waiting = {}, nil
local decal = { Texture = "rbxassetid://55" }
local folders = {
	PollenBomb = {
		IconPlus = decal,
		Icon = { Texture = "rbxassetid://1442725244" },
	},
	["Beamstorm"] = { Icon = { Texture = "http://www.roblox.com/asset/?id=8888" } },
	["Rain Call"] = { Icon = { Texture = "rbxassetid://9999" } },
}
local function with_find(instance)
	instance.FindFirstChild = function(_, name)
		return rawget(instance, name)
	end
	return instance
end
for _, folder in folders do
	with_find(folder)
end
local function flights(path)
	return luau.load(fs.readFile("src/features/lobs.luau"), {
		debugName = "features/lobs",
		injectGlobals = true,
		environment = {
			Vector3 = roblox.Vector3,
			workspace = {
				GetServerTimeNow = function()
					return time
				end,
			},
			os = {
				clock = function()
					return time - 900
				end,
			},
			typeof = function(value)
				return if type(value) == "userdata" then "Vector3" else type(value)
			end,
			task = {
				cancel = function()
					waiting = nil
					cancelled += 1
				end,
				delay = function(seconds, fn)
					waiting = { Seconds = seconds, Run = fn }
					return waiting
				end,
			},
			require = function(name)
				if name == "@s/features/lobs_core" then
					return Core
				elseif name == "@s/utils/constants/lobs" then
					return luau.load(fs.readFile("src/utils/constants/lobs.luau"), { debugName = "lobs" })()
				elseif name == "@s/services" then
					return { ReplicatedStorage = with_find({ Collectibles = with_find(folders), LobPath = path }) }
				elseif name == "@s/features/beesmas/game_module" then
					return function(module)
						return module
					end
				elseif name == "@s/listeners/state" then
					return { Items = { Lob = bucket } }
				elseif name == "@s/core/manager" then
					return {
						CancelTask2 = function(what)
							cancelled = what
						end,
					}
				elseif name == "@s/state" then
					return { Root = { Position = vector3(0, 3, 0) }, Humanoid = { WalkSpeed = 30 } }
				end
				return {}
			end,
		},
	})()
end
local function throw(more)
	local data = { ID = 1, Start = vector3(0, 6, 0), Goal = vector3(20, 0, 10), Icon = "rbxassetid://1442700745" }
	for key, value in more or {} do
		data[key] = value
	end
	return data
end

for _, path in { LobPath, false } do
	local Lobs = flights(path or nil)
	local plain = assert(Lobs.Read(throw()))
	assert(plain.Name == "Rage" and #plain.Landings == 1)
	assert(near(plain.Landings[1].At, 102) and near(plain.Landings[1].X, 20) and near(plain.Landings[1].Z, 10))
	assert(plain.End > 102 and plain.End < 103)
	--thrown a second ago
	assert(near(Lobs.Read(throw({ StartTime = 999 })).Landings[1].At, 101))
	assert(Lobs.Read(throw({ Icon = "rbxassetid://8888" })).Name == "Beamstorm", "a picture from the game")
	assert(Lobs.Read(throw({ Icon = "rbxassetid://9999" })).Name == "Other Lobs", "one without an option of its own")
	assert(
		Lobs.Read(throw({ Icon = "rbxassetid://55", IconColor = { R = 0.97, G = 0.3, B = 0.15 } })).Name == "Red Bomb+"
	)
	assert(Lobs.Read(throw({ Goal = false })) == nil and Lobs.Read({ ID = 1 }) == nil)
	--what the server says about a bounce that is not understood changes nothing
	assert(Lobs.Bounce(plain, { Bounce = 1 }) and #plain.Landings == 1)
end

local Lobs = flights(LobPath)
local ground = Lobs.Read(throw({ GroundBounces = 2 }))
assert(#ground.Landings == 3, #ground.Landings)
for i = 2, 3 do
	--the same way on, a second in the air
	assert(near(ground.Landings[i].At - ground.Landings[i - 1].At, 1))
	assert(near(ground.Landings[i].X - ground.Landings[i - 1].X, 10))
end
local walls = { MinX = -12, MaxX = 12, MinZ = -50, MaxZ = 50 }
local wall = Lobs.Read(throw({ Walls = walls }))
--it turns around 2 studs before the edge at 12, where its side touches it
assert(#wall.Landings == 1 and near(wall.Landings[1].X, 0) and near(wall.Landings[1].Z, 10), wall.Landings[1].X)
assert(near(wall.Landings[1].At, 102), "a wall does not change when it lands")
assert(#Lobs.Read(throw({ GroundBounces = 500, Walls = walls })).Landings < 24, "one that never stops")
assert(#Lobs.Read(throw({ Walls = { MinX = 1 } })).Landings == 1, "edges that are not complete")

--the server changes a flight
assert(
	Lobs.Bounce(
		ground,
		{ Bounce = 1, Pos = vector3(5, 3, 5), Velocity = vector3(-10, 20, 0), Gravity = 40, GroundBounces = 0 }
	)
)
assert(#ground.Landings == 1 and near(ground.Landings[1].At, 101) and near(ground.Landings[1].X, -5))

--other things go on until it is time
Lobs.Notice(1, Lobs.Read(throw()))
--22.4 studs without the reach of 5 take 0.58 seconds, and half of the rest is safe
assert(waiting and near(waiting.Seconds, (2 - 0.15 - (math.sqrt(500) - 5) / 30) / 2), waiting.Seconds)
Lobs.WakeIn(5, 1)
assert(waiting.Seconds < 1, "a later lob does not move the first one")
local first = waiting
Lobs.WakeIn(0.2, 1)
assert(waiting ~= first and waiting.Seconds == 0.2)
bucket[1] = {}
waiting.Run()
assert(cancelled == "lobs")
print("Lob tests passed")

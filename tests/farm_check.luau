-- Run from the repo root with lune run tests/farm_check.luau
-- What the Farming Check says about made up sessions, and walking to a target at a few frames a second.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local source = fs.readFile("src/features/farm_check_core.luau")
local Core = require("../src/features/farm_check_core")

local function session(changes)
	local m = Core.New()
	m.Farm, m.Convert, m.Way, m.Frames, m.Own = 540, 30, 30, 600 * 45, 540
	m.Trips, m.PrecisionSum, m.Targets, m.Hit = 1, 540 * 9, 90, 80
	m.Stars, m.StarSum, m.Heat, m.Honey = 5, 5 * 230, 400, 1e12
	for key, value in changes or {} do
		m[key] = value
	end
	return m
end
local function setup(changes)
	local s = {
		Color = "Red",
		Field = "Pepper Patch",
		Precise = true,
		PreciseBees = 10,
		Flames = true,
		XFlame = true,
		Scorching = true,
		RedBoostFirst = true,
		Cannon = false,
		CannonField = false,
		Micro = false,
		Micros = 0,
		AvoidMobs = true,
		AfterBoost = false,
		Stay = true,
	}
	for key, value in changes or {} do
		s[key] = value
	end
	return s
end
local function says(m, s, ...)
	local advice = Core.Advice(session(m), setup(s))
	assert(advice, "nothing was measured")
	local all = {}
	for i, entry in advice do
		all[i] = entry.Text
	end
	local text = table.concat(all, "\n")
	for _, part in { ... } do
		assert(text:find(part, 1, true), `"{part}" is not in: {text}`)
	end
	return advice, text
end

assert(Core.Advice(Core.New(), setup()) == nil and Core.Advice(session({ Farm = 200 }), setup()) == nil, "too early")
assert(#Core.Advice(session(), setup()) == 0, "a good session needs no advice")

says({ Frames = 600 * 12 }, nil, "12 FPS", "yourself")
-- quests in other fields all the time, like in the first long log of a player
says({ Own = 24 }, { Stay = false }, "Only 4% of the time was spent in Pepper Patch", "is off, 15 minutes")
says({ Own = 150 }, nil, "can be longer")
-- a bag every two minutes: 55 seconds for each at the hive and on the way
local slow = { Convert = 105, Way = 170, Trips = 5 }
says(slow, { Micros = 6 }, "55 seconds for every bag", "6 Micro-Converters", "Instant Convert")
says(slow, { CannonField = true, Field = "Rose Field" }, "Use Red Cannon makes the way to Rose Field shorter")
local _, text = says(slow, { Micro = true, Micros = 6 }, "bigger bag")
assert(not text:find("turn on Instant Convert", 1, true), "it is on already")
says({ Full = 100 }, nil, "full for 19%", "Instant Convert with Micro Converter")
says({ Full = 100 }, { AfterBoost = true, Micro = true }, "Convert After Field Boost")
says({ Full = 100 }, { Micro = true }, "Convert Honey At")
says({ PrecisionSum = 540 * 5, Hit = 30 }, nil, "x5.0", "33% of the targets")
says({ PrecisionSum = 540 * 5 }, { PreciseBees = 4 }, "You have 4 Precise Bees")
says({ Targets = 0 }, { Precise = false }, "Farm Precise is off")
says({ Heat = 50 }, { Flames = false }, "Flame Heat was on for 9%", "Farm Fires is off")
says({ Stars = 1 }, { RedBoostFirst = false }, "1 Scorching Stars in 10 minutes", "Priority Tokens")
says({ StarSum = 300 }, { XFlame = false }, "ended at 60 of 250", "Auto Line Up X-Flame")
says({ Errands = { toys = 200, mobs = 150, windy = 5 } }, nil, "toys and boosters 21%, mobs 16%")
says({ Deaths = 3 }, { AvoidMobs = false }, "Died 3 times", "Auto Avoid Mobs is off")
-- nothing red for a blue hive
assert(#Core.Advice(session({ Heat = 0, Stars = 0, StarSum = 0 }), setup({ Color = "Blue", Flames = false })) == 0)

-- the worst first
local advice = says({ Convert = 200, Way = 300, Trips = 4, Deaths = 2 }, nil, "Died 2 times")
assert(#advice == 2 and advice[1].Share > advice[2].Share and advice[1].Text:find("converting", 1, true))

local lines = table.concat(
	Core.Numbers(session({ Deaths = 1 }), function(number)
		return `{number / 1e12}T`
	end),
	"\n"
)
for _, part in
	{ "10 minutes, 6T honey per hour", "90% field", "45 FPS", "Precision x9.0, 80 of 90", "5 stars, 230", "1 deaths" }
do
	assert(lines:find(part, 1, true), `"{part}" is not in: {lines}`)
end
local blank = Core.Numbers(Core.New(), tostring)
assert(#blank == 5 and blank[2] == "no time measured")
assert(blank[1] == "time unavailable, hourly rate unavailable")
local invalid = Core.Numbers(session({ Farm = -1 }), tostring)
assert(invalid[2] == "invalid time data" and not table.concat(invalid):find("%%"))
local partial = Core.Numbers(session({ Farm = 0.25, Convert = 0, Way = 0, Own = 0 }), tostring)
assert(partial[1] == "under 1 second, hourly rate unavailable")
local split = Core.Numbers(session({ Farm = 1, Convert = 1, Way = 1, Errands = { other = 5 }, Own = 1 }), tostring)
assert(split[1]:find("8 seconds,", 1, true))
assert(split[2] == "13% field, 12% converting, 13% estimated travel, 62% other | selected field 13% (overlaps)")
assert(split[4]:find("80 of 90 targets hit (88.9%)", 1, true))
assert(Core.Numbers(session({ Hit = 0, Targets = 0 }), tostring)[4]:find("no targets recorded", 1, true))

-- every option it names is really called that
local menus = ""
for _, name in fs.readDir("src/ui_schema") do
	menus ..= fs.readFile(`src/ui_schema/{name}`)
end
for _, title in
	{
		"Instant Convert",
		"Micro Converter",
		"Use Red Cannon",
		"Convert After Field Boost",
		"Convert Honey At",
		"Farm Precise",
		"Farm Fires",
		"Auto Line Up X-Flame",
		"Priority Tokens",
		"Auto Avoid Mobs",
		"Anti Lag",
	}
do
	assert(source:find(title, 1, true) and menus:find(`"{title}`, 1, true), `there is no option "{title}"`)
end

-- Walking: look once a frame, then walk for a frame. A target has to be reached within 2 studs.
local stride = luau.load(fs.readFile("src/movement/stride.luau"))()
local seed = 11
local function roll(from, to)
	seed = (seed * 1103515245 + 12345) % 2147483648
	return from + (to - from) * (seed // 65536 % 10000) / 10000
end
local function walk(fps, speed, slower)
	local x, z, vx, vz, time = 0, 0, 0, 0, 0
	local goal_x, goal_z = roll(-33, 33), roll(-40, 40)
	local frame = 1 / 60
	while time < 4 do
		local dx, dz = goal_x - x, goal_z - z
		local distance = dx * dx + dz * dz
		if distance < 4 then
			break
		end
		local length = 1 / fps * roll(0.7, 1.3)
		local part = if slower then stride(distance, speed, frame) else 1
		local wanted_x, wanted_z = dx / math.sqrt(distance) * speed * part, dz / math.sqrt(distance) * speed * part
		for _ = 1, 8 do
			local h = length / 8
			vx += (wanted_x - vx) * math.min(1, h * 30)
			vz += (wanted_z - vz) * math.min(1, h * 30)
			x += vx * h
			z += vz * h
		end
		time += length
		frame = length
	end
	return time
end
for _, case in { { 8, 60 }, { 8, 75 }, { 12, 75 }, { 30, 45 }, { 60, 32 } } do
	local times = {}
	for _, slower in { false, true } do
		seed = 11
		local sum = 0
		for _ = 1, 600 do
			sum += walk(case[1], case[2], slower)
		end
		times[if slower then 2 else 1] = sum / 600
	end
	print(string.format("%d FPS, speed %d: %.2f s to a target, was %.2f s", case[1], case[2], times[2], times[1]))
	assert(times[2] <= times[1] * 1.01, "slower than before")
end
print("Farming Check tests passed")

-- Run from the repo root with lune run tests/farm_check.luau
-- What the Farming Check says about made up sessions, and walking to a target at a few frames a second.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local source = fs.readFile("src/plus/farm_check_core.luau")
local Core = require("../src/plus/farm_check_core")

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
-- coconuts and standing around are told, the longest first
do
	local fights = table.concat(Core.Numbers(session({ Dodged = 30, Hurt = 4 }), tostring), "\n")
	assert(fights:find("30 attacks, hit 4 times", 1, true), fights)
	local m = session({ Nuts = 20, NutsCaught = 9, Stood = { coconuts = 27, precise = 54 } })
	local text = table.concat(Core.Numbers(m, tostring), "\n")
	assert(text:find("9 of 20 coconuts caught", 1, true), text)
	assert(text:find("Stood still for 15.0% of the farming: Precise targets 54 s, coconuts 27 s", 1, true), text)
	assert(not table.concat(Core.Numbers(session(), tostring), "\n"):find("Stood", 1, true))
end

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
says({ PrecisionSum = 540 * 5, Hit = 30 }, nil, "x5.0", "33% of the bees")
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
for _, folder in { "src/ui_schema", "src/plus/ui/pages" } do
	for _, name in fs.readDir(folder) do
		menus ..= fs.readFile(`{folder}/{name}`)
	end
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

-- why targets were missed
do
	local Watch = require("../src/plus/target_watch_core")
	local watch = Watch.New()
	watch.Look(1, 60, 30, 1.5, "targets")
	assert(watch.Over(1, nil) == "far", "nobody gets there in time")
	watch.Look(2, 20, 30, 2, "tokens")
	watch.Look(2, 15, 30, 1.5, "stars")
	watch.Look(2, 25, 30, 1, "stars")
	assert(watch.Over(2, nil) == "stars", "what it did most of the time")
	watch.Look(3, 3, 30, 2, "targets")
	assert(watch.Over(3, "server") == "server" and watch.Over(3, "server") == nil and watch.Over(4, nil) == nil)
	watch.Look(5, 3, 30, 2, "targets")
	assert(watch.Over(5, "late") == "late")
	local function name(what)
		return what
	end
	assert(Watch.Text({}, name) == nil)
	local text = Watch.Text({ far = 1, stars = 3, dodge = 4 }, name)
	assert(text == "8 targets missed. What it did instead: dodge 50%, falling stars 38%, too far away 12%", text)
end

print("Farming Check tests passed")

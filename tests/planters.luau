-- Run from the repo root with lune run tests/planters.luau
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local Core = luau.load(fs.readFile("src/features/planters/tracker_core.luau"))()

-- the time left is right for every growth speed, although the game only sends steps
for _, speed in { 0.5, 1, 1.25, 2.4 } do
	local rate = speed / 14400
	local sample
	for now = 0, 600, 5 do
		local shown = math.floor((0.2 + now * rate) * 2000) / 2000
		sample = Core.Track(sample, shown, now)
	end
	local measured = Core.Rate(sample)
	assert(measured and math.abs(measured / rate - 1) < 0.06, `speed {speed}: {measured} instead of {rate}`)
	local left = Core.Left(0.2 + 600 * rate, 1, measured)
	local truth = (0.8 - 600 * rate) / rate
	assert(math.abs(left / truth - 1) < 0.07)
end

-- a new speed is noticed
local sample
local growth = 0
for now = 0, 7200, 5 do
	growth += 5 * (if now < 3600 then 1 else 2) / 28800
	sample = Core.Track(sample, growth, now)
end
assert(math.abs(Core.Rate(sample) * 28800 - 2) < 0.15, `{Core.Rate(sample) * 28800}`)

sample = Core.Track(sample, 0.01, 7300)
assert(Core.Rate(sample) == nil, "a new planter starts a new measurement")
assert(Core.Rate(nil) == nil)
assert(Core.Left(0.9, 0.8, 0) == 0 and Core.Left(0.5, 1, 0) == math.huge)

-- nectars: what is growing counts
local function nectar(name, hours, coming, growing, minimum, priority)
	return { Name = name, Hours = hours, Coming = coming, Growing = growing, Minimum = minimum, Priority = priority }
end
local wanted = Core.Wanted({
	nectar("Comforting", 2, 20, 1, 16, 1),
	nectar("Motivating", 5, 4, 1, 16, 2),
	nectar("Satisfying", 1, 0, 0, 16, 3),
	nectar("Refreshing", 20, 0, 0, 16, 4),
	nectar("Invigorating", 23, 5, 2, 16, 5),
})
assert(table.concat(wanted, " ") == "Motivating Satisfying Refreshing", table.concat(wanted, " "))

assert(table.concat(Core.Rested({ "A", "B", "C" }, { A = 50, B = 20 }), "") == "CBA")
assert(table.concat(Core.Rested({ "A", "B", "C" }, {}), "") == "ABC")
print("Planter tests passed")

-- Run from the repo root with lune run tests/journal.luau
local Core = require("../src/features/journal_core")

local entries = {}
local entry, new = Core.Add(entries, "Farm", "1:00", "Converted")
assert(new and Core.Line(entry) == "1:00  Converted")
entry, new = Core.Add(entries, "Farm", "1:05", "Converted")
assert(not new and #entries == 1 and Core.Line(entry) == "1:05  Converted  x2", "the same line is counted")
entry, new = Core.Add(entries, "Warn", "1:06", "Converted")
assert(new and #entries == 2, "a warning is another line")
for i = 1, 500 do
	Core.Add(entries, "Info", "2:00", `line {i}`)
end
assert(#entries == 200 and entries[200].Text == "line 500")
local history = {}
Core.Add(history, "Info", "1:00", "Stopped farming")
Core.Add(history, "Info", "1:01", "Waiting")
local passive = Core.Add(history, "Farm", "1:02", "Scorching Star started")
assert(Core.Line(passive) == "1:02  [after stop] Scorching Star started")
Core.Add(history, "Info", "1:03", "Started farming")
local resumed = Core.Add(history, "Farm", "1:04", "Scorching Star started")
assert(Core.Line(resumed) == "1:04  Scorching Star started")
assert(Core.Line(passive) == "1:02  [after stop] Scorching Star started")

assert(Core.KindOf("mobs") == "Fight" and Core.KindOf("huntwindy") == "Fight" and Core.KindOf("bosses") == "Fight")
assert(Core.KindOf("dice") == "Boost" and Core.KindOf("boostfirst") == "Boost")
assert(Core.KindOf("quests") == "Info" and Core.KindOf(nil) == "Info")

local function shown(kind, filter)
	return Core.Shown({ Kind = kind, Text = "", Time = "", Count = 1 }, filter)
end
assert(shown("Error", "All") and shown("Warn", "Errors") and not shown("Farm", "Errors"))
assert(shown("Info", "Farm") and not shown("Boost", "Farm") and shown("Fight", "Fights"))

local watch = Core.Watch()
assert(watch(nil, 10) == nil and watch(9, 10) == nil and watch(10, 10) == "up" and watch(10, 10) == nil)
assert(watch(3, 10) == "down" and watch(nil, 10) == nil)
assert(
	Core.ShareText({ Farm = 450, Convert = 90, Way = 60 })
		== "75% in the field, 15% converting, 10% travel and other activities"
)
assert(Core.ShareText({ Farm = 0, Convert = 0, Way = 0 }) == "no time measured")
assert(Core.ShareText({ Farm = -1, Convert = 1, Way = 1 }) == "invalid time data")
assert(
	Core.ShareText({ Farm = 1, Convert = 1, Way = 1 })
		== "33% in the field, 34% converting, 33% travel and other activities"
)
local precision = Core.PrecisionText({ a = true, b = false, c = true }, 7.44)
assert(precision == "Precision x7.4 on average, 2 of 3 targets hit (66.7%)")
local line = Core.Add(history, "Farm", "1:05", precision .. ", 100% at the first try")
assert(Core.Line(line) == "1:05  Precision x7.4 on average, 2 of 3 targets hit (66.7%), 100% first-try confirmations")
assert(Core.PrecisionText({}, 0) == nil)
assert(Core.GroupText({}) == nil)
local function seen(group, hit)
	return { Group = group, Away = 20, Speed = 40, Hit = hit }
end
assert(
	Core.GroupText({ seen(1, true), seen(1, true), seen(1, true), seen(2, true), seen(2, false), seen(2, true) })
		== "Precise: groups with at least 3 hits 1 of 2, 20 studs away on average, walking speed 40"
)
assert(
	Core.GroupText({ seen(1, true), seen(1, true), seen(1, true), seen(1, false) })
		== "Precise: groups with at least 3 hits 1 of 1, 20 studs away on average, walking speed 40"
)
print("Journal tests passed")

-- Run from the repo root with lune run tests/still.luau
-- Noticing a character that does not move in the field.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local Core = luau.load(fs.readFile("src/plus/still_core.luau"))()

local function play(steps)
	local still, found = Core.New(), {}
	for i, step in steps do
		local stood = Core.Look(still, i * 0.5, step[1], 0, step[2])
		if stood then
			table.insert(found, stood)
		end
	end
	return found
end

-- three seconds under a coconut, then it walks on
local steps = { { 0, "token" } }
for _ = 1, 7 do
	table.insert(steps, { 10, "coconuts" })
end
table.insert(steps, { 30, "token" })
local found = play(steps)
assert(#found == 1 and found[1].What == "coconuts" and math.abs(found[1].Seconds - 3) < 1e-6)
assert(Core.Name(found[1].What) == "coconuts" and Core.Name("something") == "something")

-- a stop of a second, and a walk
assert(#play({ { 0, "token" }, { 0, "token" }, { 0, "token" }, { 9, "token" }, { 18, "token" } }) == 0)

-- leaving the field ends it: the time at the hive does not count
steps = {}
for _ = 1, 6 do
	table.insert(steps, { 5, "precise" })
end
for _ = 1, 60 do
	table.insert(steps, { 5, nil })
end
table.insert(steps, { 5, "token" })
found = play(steps)
assert(#found == 1 and found[1].What == "precise" and math.abs(found[1].Seconds - 2.5) < 1e-6)

-- the task that took the most of it is blamed
steps = { { 0, "lobs" } }
for i = 1, 8 do
	table.insert(steps, { 0, if i <= 2 then "lobs" else "xflame" })
end
table.insert(steps, { 20, "lobs" })
assert(play(steps)[1].What == "xflame")
print("Still tests passed")

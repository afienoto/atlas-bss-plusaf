-- Run from the repo root with lune run tests/balloon.luau
-- When the hive balloon is converted.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local Core = luau.load(fs.readFile("src/features/balloon_core.luau"))()

assert(Core.ParseAmount("1.5T") == 1.5e12 and Core.ParseAmount(" 500 b ") == 5e11 and Core.ParseAmount("0") == 0)
assert(Core.ParseAmount("2qd") == 2e15 and Core.ParseAmount("abc") == nil and Core.ParseAmount("5x") == nil)

-- stacks: between known balloons, never past x100, and what this account saw counts more than the old number
assert(Core.Estimate(1e13, {}) == 100 and Core.Estimate(5e14, {}) == 100)
assert(Core.Estimate(1e9, {}) == nil, "nothing as small is known")
local middle = Core.Estimate(1e12, {})
assert(middle > 60 and middle < 80, middle)
local pairs_seen = {}
Core.Learn(pairs_seen, 1e12, 42)
assert(Core.Estimate(1e12, pairs_seen) == 42, "the account's own balloon decides")
assert(Core.Estimate(5e11, pairs_seen) == nil, "x50 for 165B is wrong here, so it is not used")
assert(Core.Estimate(3e12, pairs_seen) > 42 and Core.Estimate(3e12, pairs_seen) < 100)
Core.Learn(pairs_seen, 1.1e12, 44)
assert(#pairs_seen == 1 and pairs_seen[1].Stacks == 44, "about the same size replaces it")
for i = 1, 60 do
	Core.Learn(pairs_seen, 2 ^ i, i)
end
assert(#pairs_seen == 20)

local function decide(look, options)
	local full = { Pollen = 1e12, Stacks = 60, Left = 3000, Rate = 1e10, Busy = false, AtHive = false, Pairs = {} }
	for key, value in look do
		full[key] = value
	end
	local chosen = { When = "Smart", Timer = 1800, Every = 1800, Size = 2e12, Least = 0, Hold = true }
	for key, value in options or {} do
		chosen[key] = value
	end
	local go, reason = Core.Decide(full, chosen)
	assert(type(reason) == "string" and #reason > 0)
	return go
end

-- smart: 1T with 10B a second takes 100 s, so it leaves about 205 s before the end
assert(not decide({ Pollen = 0, Stacks = 0, Left = 0 }), "no balloon")
assert(decide({ Stacks = 0, Left = 0 }), "no blessing yet")
assert(not decide({ Stacks = 70, Left = 3000 }))
assert(not decide({ Stacks = 70, Left = 210 }) and decide({ Stacks = 70, Left = 200 }), "just in time")
assert(decide({ Stacks = 70, Left = 200, Busy = true }), "the stacks are worth more than the rest of a star")
assert(decide({ Stacks = 70, Left = 110, Pollen = 5 }, { Least = 1e12 }), "any balloon starts the hour again")
assert(not decide({ Stacks = 70, Left = 200, Pollen = 5 }), "a tiny one is quick, so it can wait longer")
assert(decide({ Stacks = 50, Left = 3000 }), "many more stacks")
assert(not decide({ Stacks = 50, Left = 3000, Busy = true }), "but not during a star")
assert(decide({ Stacks = 50, Left = 3000, Busy = true }, { Hold = false }))
assert(not decide({ Stacks = 0, Left = 0, Pollen = 1e9 }, { Least = 1e10 }), "too small")
assert(decide({ Stacks = 70, Left = 1400, AtHive = true }), "no extra walk when already at the hive")
assert(not decide({ Stacks = 70, Left = 1400 }))
assert(
	decide({ Stacks = 100, Left = 100, Rate = nil })
		and not decide({ Stacks = 100, Left = 3000, Pollen = 9e15, Rate = 1e13 })
)
-- a big balloon needs more time
assert(decide({ Stacks = 100, Left = 900, Pollen = 1e13, Rate = 1e10 }) and not decide({ Stacks = 70, Left = 900 }))

local timer = { When = "Blessing Timer", Timer = 1200 }
assert(
	decide({ Left = 1200 }, timer) and not decide({ Left = 1201 }, timer) and decide({ Stacks = 0, Left = 0 }, timer)
)
local every = { When = "Every N Minutes", Every = 1800 }
assert(decide({}, every) and not decide({ Since = 1799 }, every) and decide({ Since = 1800 }, every))
local size = { When = "Balloon Size", Size = 2e12 }
assert(not decide({ Pollen = 1.9e12, Stacks = 0, Left = 0 }, size) and decide({ Pollen = 2e12 }, size))
assert(not decide({ Pollen = 2e12, Busy = true }, size))
print("Balloon tests passed")

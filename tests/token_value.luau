-- Run from the repo root with lune run tests/token_value.luau
-- What a token is worth, compared with the others in the same moment.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local Value = luau.load(fs.readFile("src/plus/token_value_core.luau"))().Ability

local function moment(buffs, changes)
	local result = {
		Buff = function(name)
			return buffs[name]
		end,
		StarWaits = false,
		Star = false,
	}
	for key, value in changes or {} do
		result[key] = value
	end
	return result
end
local nothing = moment({})

-- x2 pollen for half a minute is the best there is, and again only when it is nearly over
local running = moment({ ["Baby Love"] = { Left = 27, Stacks = 1 } })
local ending = moment({ ["Baby Love"] = { Left = 2, Stacks = 1 } })
assert(Value("Baby Love", nothing) > 5 and Value("Baby Love", running) < 1)
assert(Value("Baby Love", ending) > Value("Baby Love", running) * 4)

-- stacks: one more is worth less the more there are, but all of them are kept by one that comes in time
local few = moment({ ["Red Boost"] = { Left = 14, Stacks = 1 } })
local many = moment({ ["Red Boost"] = { Left = 14, Stacks = 9 } })
local losing = moment({ ["Red Boost"] = { Left = 1, Stacks = 9 } })
assert(Value("Red Boost", few) > Value("Red Boost", many))
assert(Value("Red Boost", losing) > Value("Red Boost", many) * 2)

-- 30 Boost tokens start a star. In a star flames are wanted instead
local waits, star = moment({}, { StarWaits = true }), moment({}, { Star = true })
assert(Value("Blue Boost", waits) > Value("Blue Boost", nothing) + 2)
assert(Value("Red Boost", waits) > Value("Blue Boost", waits))
assert(Value("Inferno", star) > Value("Inferno", nothing) + 2)
assert(Value("Focus", star) == Value("Focus", nothing))

-- every other token is worth something, and never less than nothing
for _, name in { "Haste", "Focus", "Melody", "Inspire", "Rage", "Triangulate", "Festive Mark", "Something New" } do
	for _, state in { nothing, few, many, losing, star, waits } do
		local value = Value(name, state)
		assert(value > 0 and value < 20, `{name} is worth {value}`)
	end
end
assert(Value(nil, nothing) > 0)
assert(Value("Bear Morph", nothing) > Value("Haste", nothing))
print("Token value tests passed")

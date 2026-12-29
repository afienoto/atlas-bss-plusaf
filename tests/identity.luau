-- Run from the repo root with lune run tests/identity.luau
-- Functions of the game leave the rights of a game script behind on some executors. The script has to get its own
-- back, or it can't write into its window any more.
local fs = require("@lune/fs")
local luau = require("@lune/luau")

local level = 8
local env = {
	getthreadidentity = function()
		return level
	end,
	setthreadidentity = function(value)
		level = value
	end,
}
local Identity = luau.load(fs.readFile("src/core/identity.luau"), { environment = env })()

local seen
local raw = { Count = 3, List = { "a", "b" } }
function raw.Lower(...)
	seen = level
	level = 2
	return ...
end
function raw.Break()
	level = 2
	error("broken")
end
function raw:Me()
	return self == raw
end
env.require = function(name)
	return if name == "@s/core/identity" then Identity else name.Module
end
local GameModule = luau.load(fs.readFile("src/features/beesmas/game_module.luau"), { environment = env })()
local function module(content)
	return {
		Module = content,
		IsA = function()
			return true
		end,
	}
end

local proxy, inside = GameModule(module(raw))
assert(inside == raw and proxy.Count == 3 and proxy.List == raw.List and proxy.Missing == nil)
local a, b, c = proxy.Lower(1, nil, 3)
assert(a == 1 and b == nil and c == 3, "all results come through")
assert(seen == 2 and level == 8, `it ran with {seen} and left {level}`)
assert(not pcall(proxy.Break) and level == 8, "also after an error")
assert(proxy:Me(), "a method gets the module itself")
assert(proxy.Lower == proxy.Lower, "one function for one function")
raw.Count = 4
assert(proxy.Count == 4, "it is not a copy")
local keys = 0
for _ in proxy do
	keys += 1
end
assert(keys == 5)
assert(GameModule(nil) == nil)
assert(GameModule(module(raw.Lower)) == raw.Lower, "a module that is one function")

-- writing into the window after somebody else lowered the rights
local wrote
local write = Identity.Own(function(text)
	wrote = level
	return text
end)
level = 2
assert(write("x") == "x" and wrote == 8 and level == 2)
level = 8
assert(write("y") == "y" and wrote == 8 and level == 8)
print("Identity tests passed")

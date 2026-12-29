-- Run from the repo root with lune run tests/rejoin.luau
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local Rejoin = luau.load(fs.readFile("src/features/rejoin_core.luau"))()
local Badges = luau.load(fs.readFile("src/features/badges_core.luau"))()
local url = luau.load(fs.readFile("src/utils/constants/source_url.luau"))()

assert(Rejoin.Wait(1) == 10 and Rejoin.Wait(3) == 40 and Rejoin.Wait(20) == 300)
assert(Rejoin.May("Lost connection to the game server, please reconnect (Error Code: 277)"))
assert(Rejoin.May("You were disconnected for being idle for 20 minutes (Error Code: 278)"))
assert(Rejoin.May("Server shutdown (Error Code: 288)"))
for _, message in
	{
		"You have been kicked by this experience or its moderators (Error Code: 267)",
		"You are banned from this experience",
		"Same account launched experience from different device (Error Code: 273)",
		"",
	}
do
	assert(not Rejoin.May(message), message)
end

-- the code that runs after a rejoin starts what was downloaded, and does not break without it
local code = Rejoin.StartCode(url)
for _, answer in { "started = true", "not luau at all (" } do
	local result = {}
	luau.load(code, {
		environment = {
			game = {
				HttpGet = function(_, address)
					assert(address == url)
					return answer
				end,
			},
			loadstring = function(text)
				return if text == "started = true"
					then function()
						result.started = true
					end
					else nil
			end,
			warn = function()
				result.warned = true
			end,
		},
		injectGlobals = true,
	})()
	assert(if answer == "started = true" then result.started else result.warned)
end
do
	local started = false
	luau.load(code, {
		environment = {
			game = {},
			readfile = function(path)
				return path
			end,
			loadstring = function(text)
				assert(text == "atlas/_script.lua")
				return function()
					started = true
				end
			end,
		},
		injectGlobals = true,
	})()
	assert(started, "without a connection the copy of the loader starts")
end
assert(fs.readFile("README.md"):find(url, 1, true), "the readme and the rejoin use the same address")

local list = {
	{ Name = "Rose", Field = "Rose Field", Tier = 3, Current = 90, Goal = 100 },
	{ Name = "Clover", Field = "Clover Field", Tier = 1, Current = 0, Goal = 5 },
	{ Name = "Cactus", Field = "Cactus Field", Tier = 0, Current = 1, Goal = 50 },
	{ Name = "Done", Field = "Bamboo Field", Tier = 0, Current = 9, Goal = 9 },
}
assert(Badges.Choose(list, "Highest Level").Name == "Rose")
assert(Badges.Choose(list, "Lowest Level").Name == "Cactus")
assert(Badges.Choose(list, "Lowest Pollen Needed").Name == "Clover")
assert(Badges.Choose({ list[4] }, "Lowest Level") == nil)
print("Rejoin and badge tests passed")

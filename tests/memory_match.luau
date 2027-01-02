-- Run from the repo root with lune run tests/memory_match.luau
-- Plays whole games of Memory Match with the real code: every chance turns two tiles around.
local fs = require("@lune/fs")
local luau = require("@lune/luau")

local seed = 11
local function random(most)
	seed = seed * 16807 % 2147483647
	return seed % most + 1
end

--- One game. Returns the pairs that were found, and the ones of `unwanted`
local function play(tiles, chances, unwanted)
	local prizes = {}
	for i = 1, tiles / 2 do
		prizes[i * 2 - 1], prizes[i * 2] = `Prize{i}`, `Prize{i}`
	end
	for i = tiles, 2, -1 do
		local j = random(i)
		prizes[i], prizes[j] = prizes[j], prizes[i]
	end
	local game_now = {
		GameType = { Name = "Basic" },
		NumTiles = tiles,
		Chances = chances,
		MatchedTiles = {},
		RevealedTiles = {},
		Finished = false,
		WaitingForResponse = false,
	}
	local clicks = 0
	local slots = {}
	for i = 1, tiles do
		local slot = { Index = i, Tile = { Flipped = true } }
		slot.Tile.Button = {
			IsA = function()
				return true
			end,
			Activated = function()
				clicks += 1
				assert(clicks <= chances * 2, "it clicks on without a chance")
				assert(slot.Tile.Flipped and not game_now.MatchedTiles[i], "it clicks a tile that is open already")
				game_now.RevealedTiles[i] = prizes[i]
				local first = game_now.LastSelectedIndex
				if not first then
					game_now.LastSelectedIndex, slot.Tile.Flipped = i, false
					return
				end
				game_now.LastSelectedIndex = nil
				game_now.Chances -= 1
				if prizes[first] == prizes[i] then
					game_now.MatchedTiles[first], game_now.MatchedTiles[i] = true, true
					slot.Tile.Flipped = false
				else
					slots[first].Tile.Flipped = true
				end
				game_now.Finished = game_now.Chances == 0
			end,
		}
		slots[i] = slot
	end
	game_now.Grid = { SlotArray = slots, InputActive = true, Alive = true }

	local clock = 0
	local problems = {}
	local anything = setmetatable({}, {
		__index = function(self)
			return self
		end,
	})
	local modules = {
		["@s/types"] = {},
		["@s/core/config"] = { Values = { memorymatch_bl_Basic = unwanted or {} } },
		["@s/state"] = {
			Context = {},
			Console = {
				Status = function() end,
				Error = function(...)
					table.insert(problems, table.concat({ ... }, " "))
				end,
			},
		},
		["@s/services"] = {
			WaitWhile = function(check, seconds)
				return not check() or seconds == nil
			end,
		},
		["@s/remotes"] = { MemoryMatchManager = {} },
		["@s/remotes/secure_call"] = function(fn)
			fn()
		end,
		["@s/utils/constants/memory_match"] = { Titles = { Basic = "Memory Match" } },
	}
	local done = luau.load(fs.readFile("src/features/memory_match.luau"), {
		debugName = "memory_match",
		environment = {
			require = function(name)
				return modules[name] or { InitListeners = function() end }
			end,
			game = {
				GetService = function()
					return anything
				end,
			},
			task = {
				spawn = function() end,
				wait = function(seconds)
					clock += seconds or 0.03
				end,
			},
			os = {
				clock = function()
					clock += 0.01
					return clock
				end,
			},
			debug = {
				getupvalue = function()
					return game_now
				end,
			},
			getconnections = function(event)
				return { { Function = event } }
			end,
			math = setmetatable({ random = random }, { __index = math }),
		},
	})()()
	assert(#problems == 0, problems[1])
	local pairs_found, bad = 0, 0
	for i in game_now.MatchedTiles do
		pairs_found += 0.5
		bad += if (unwanted or {})[prizes[i]] then 0.5 else 0
	end
	return pairs_found, bad, done, game_now.Chances
end

for _, size in { { 16, 3 }, { 16, 9 }, { 20, 5 }, { 20, 10 }, { 20, 20 } } do
	local tiles, chances = size[1], size[2]
	local sum, GAMES = 0, 200
	for _ = 1, GAMES do
		local found, _, done, left = play(tiles, chances)
		assert(done and (left == 0 or found == tiles / 2), "the game was not played to the end")
		sum += found
	end
	print(string.format("%d tiles, %d chances: %.2f pairs", tiles, chances, sum / GAMES))
end
-- what the player does not want is left alone while there is something else
local unwanted = { Prize1 = true, Prize2 = true, Prize3 = true }
local bad = 0
for _ = 1, 200 do
	bad += select(2, play(16, 6, unwanted))
end
assert(bad / 200 < 0.45, `{bad / 200} unwanted pairs a game`)
print("Memory Match tests passed")

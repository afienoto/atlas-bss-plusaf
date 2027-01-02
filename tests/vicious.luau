-- Run from the repo root with lune run tests/vicious.luau
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local vec = require("@lune/roblox").Vector3
local now, saved = 100, nil
local function node(name, x)
	local n = { Name = name, Parent = true, AssemblyLinearVelocity = vec.zero, Size = vec.new(2,2,2), Position = vec.new(x or 0, 0, 0) }
	function n:IsA(class) return class == "BasePart" end
	function n:FindFirstChild(key) return self[key] end
	return n
end
local world = node("workspace")
function world:GetServerTimeNow() return now end
local config = { vicious_min = 1, vicious_max = 12 }
local items = { Avoid = {} }
local state = { Root = node("Player", 100), Console = { Status = function() end } }
state.Humanoid = { Health = 100, FloorMaterial = "Grass" }
local run, event, refresh, enabled, moved
local cache: any = { SystemTimes = {} }
local blocked: string?
local modules = {
	["@s/services"] = {
		LocalPlayer = { UserId = 42 },
	},
	["@s/core/manager"] = {
		Add = function(_, fn) run = fn end,
		Cancel = function(_, value) enabled = value end,
	},
	["@s/core/config"] = { State = config, Subscribe = function(_, fn) refresh = fn end },
	["@s/state"] = state,
	["@s/movement/field"] = {
		Find = function(pos) return if pos.X < 0 then nil elseif pos.X < 50 then "A" else "B" end,
		Set = function(field) state.FieldName = field end,
	},
	["@s/listeners/state"] = { Items = items },
	["@s/movement"] = { FarmParticle = function(pos) moved = pos return true end },
	["@s/core/listeners"] = { Add = function() end },
	["@s/plus/remotes"] = { Events = { ServerMonsterEvent = { OnClientEvent = {
		Connect = function(_, fn) event = fn end,
	} } } },
	["@s/types"] = {},
	["@s/remotes"] = { Cache = function() return cache end },
	["@s/features/field_available"] = function(field) return field ~= blocked end,
}
local delayed = {}
local function loadModule(path)
	return luau.load(fs.readFile(path), { environment = {
		require = function(key) return assert(modules[key], key) end,
		task = { delay = function(_, fn) table.insert(delayed, fn) end }, Vector3 = vec, workspace = world, Enum = { Material = { Air = "Air" } }, os = { clock = function() return now end },
		isfile = function() return saved ~= nil end,
		readfile = function() return saved end,
		writefile = function(_, text) saved = text end,
	} })()
end
local dailyPath = "src/plus/vicious_daily.luau"
modules["@s/plus/vicious_daily"] = loadModule(dailyPath)
modules["@s/features/vicious"] = loadModule("src/features/vicious.luau")
modules["@s/plus/bee_escape"] = loadModule("src/plus/bee_escape.luau")
loadModule("src/plus/tasks/main/vicious.luau")
assert(not enabled)
config.vicious = true
refresh()
assert(enabled and run({}) == true)
world.Particles = node("Particles")
world.Particles.WTs = node("WTs")
local thorn = node("WaitingThorn", 10)
world.Particles.WTs.WaitingThorn = thorn
assert(run({}) == "farm" and state.FieldName == "A")
state.Root.Position = thorn.Position
assert(run({}) == false and moved == thorn.Position)
now += 31
assert(run({}) == true)
items.Vicious = { Instance = node("Vicious Bee"), Root = node("root", 10), Lvl = 8, Gifted = false, Field = "A" }
assert(run({}) == "farm")
config.vicious_min = 9
assert(run({}) == true)
config.vicious_min, config.vicious_gifted = 8, true
assert(run({}) == true)
items.Vicious.Gifted = true
assert(run({}) == "farm")
config.vicious_daily = true
event({ Action = "Kill", MonsterType = "Gifted Vicious Bee" })
local loot = {}
assert(run(loot) == "farm" and loot.NoFarm)
now += 7
assert(run({}) == true)
config.vicious_ignore = true
assert(run({}) == "farm")
assert(loadModule(dailyPath).Claimed())
now += 86400
assert(not loadModule(dailyPath).Claimed())
config.vicious_ignore = false
assert(run({}) == "farm")
-- the game tells when the daily Stingers were given, and that counts more than what this device saw
cache.SystemTimes.DailyVStingers = now - 3600
assert(run({}) == true, "the daily Stingers were given an hour ago")
cache.SystemTimes.DailyVStingers = now - 90000
assert(run({}) == "farm", "the day is over")
-- not in a field with a boss that is ready
blocked = "A"
assert(run({}) == true, "a field with a boss")
blocked = nil
config.vicious = false
refresh()
assert(not enabled)
print("Vicious Bee tests passed")

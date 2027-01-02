-- Run from the repo root with lune run tests/boot.luau
-- Starts the whole script in a made up game, turns every option on and runs every task, button and
-- background loop for a while. It can't show that something works in Roblox, but it finds parts that do
-- not load, wrong names and code that breaks on the first run.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

local ROOT = "src/"
local MODE = process.args[1]

if not MODE then
	-- every part starts from a fresh game
	local failed = false
	for _, mode in { "tasks", "farm", "options", "background", "leftovers", "bundle", "weak" } do
		local result = process.exec("lune", { "run", "tests/boot.luau", mode })
		for line in result.stdout:gmatch("[^\n]+") do
			print(line)
		end
		failed = failed or not result.ok
	end
	assert(not failed, "the script does not run")
	print("Boot tests passed")
	process.exit(0)
end

local clock = 100
--- Set once the made up world runs: then waiting takes real time of that world, see tests/world.luau
local world_runs = false
local function load_text()
	return function() end
end
local names: { [any]: string } = setmetatable({}, { __mode = "k" }) :: any
local vector3, vector2 = roblox.Vector3.new, roblox.Vector2.new

-- Instances: every child and property exists. Only what the script calculates with has a real value.
local make
local SIGNALS = {}
for name in
	([[ChildAdded ChildRemoved Changed Activated OnClientEvent Heartbeat PreRender PreSimulation RenderStepped
	Destroying Died CharacterAdded InputBegan Idled Completed DragStart DragContinue DragEnd PlayerAdded
	DescendantAdded MouseButton1Click JumpRequest ErrorMessageChanged PlayerRemoving FocusLost]]):gmatch("%a+")
do
	SIGNALS[name] = true
end

--- What the script connected, by the path of the event
local connected = {}
local function signal(name, owner)
	return setmetatable({}, {
		__index = function(_, key)
			return function(_, fn)
				if key == "Connect" and owner then
					local path = (`{owner}.{name}`):gsub("%.OnClientEvent$", "")
					local list = connected[path] or {}
					connected[path] = list
					table.insert(list, fn)
					return {
						Disconnect = function()
							local index = table.find(list, fn)
							if index then
								table.remove(list, index)
							end
						end,
					}
				elseif key == "Wait" then
					if world_runs then
						return coroutine.yield(if name == "CharacterAdded" then "respawn" else "frame")
					end
					clock += 0.05
					if coroutine.isyieldable() then
						coroutine.yield()
					end
					return 0.05
				end
				return { Disconnect = function() end }
			end
		end,
	})
end

local function constant(value)
	return function()
		return value
	end
end

local VALUES = {
	Position = vector3(5, 3, 5),
	AssemblyLinearVelocity = vector3(5, 3, 5),
	Health = 100,
	WalkSpeed = 24,
	JumpPower = 50,
	Gravity = 196,
	ClockTime = 12,
	ZIndex = 1,
	LayoutOrder = 1,
	TextSize = 1,
	Text = "Tester",
	Name = "Tester",
	DisplayName = "Tester",
	UserId = 7,
	PlaceVersion = 1,
	Visible = true,
	Enabled = true,
	PlayerFrozen = false,
	Jump = false,
	IsLoaded = constant(true),
	IsA = constant(true),
	GetFullName = constant("x"),
	Raycast = constant(nil),
	GetAttribute = constant(nil),
	GetFocusedTextBox = constant(nil),
	JSONEncode = function(_, value)
		return require("@lune/serde").encode("json", value)
	end,
	JSONDecode = function(_, text)
		return require("@lune/serde").decode("json", text)
	end,
	GetTextSize = constant(vector2(50, 20)),
	GetMouseLocation = constant(vector2(1, 1)),
}
local SCREEN = {
	"AbsoluteSize",
	"AbsolutePosition",
	"AbsoluteWindowSize",
	"AbsoluteCanvasSize",
	"AbsoluteContentSize",
	"CanvasPosition",
}
for _, key in SCREEN do
	VALUES[key] = vector2(900, 500)
end
local EMPTY_LISTS = { GetChildren = true, GetDescendants = true, GetPlayers = true, GetTags = true }

--- What the script wrote, by path
local files = {}

--- What functions of the game answer, by their name
local ANSWERS = {
	CountBees = 40,
	HasEventBee = true,
	CheckReqs = true,
	GetTotalPlaytime = 5000,
	CheckIfRoboBearChallengeIsActive = false,
	GetSpawnerCooldown = 300,
	GetCollectorCooldown = 0.5,
}

--- Place and size of a label or a button that nobody set
local no_size
local function is_gui(name)
	return name:find("Text%a+$") ~= nil or name:find("%.Header%.%a+$") ~= nil
end

local meta = {}
function meta:__index(key)
	if type(key) == "string" then
		if key:sub(1, 2) == "__" then
			return nil
		elseif SIGNALS[key] then
			rawset(self, key, signal(key, names[self]))
			return rawget(self, key)
		elseif (key == "Position" or key == "Size") and is_gui(names[self]) then
			return no_size
		elseif VALUES[key] ~= nil then
			return VALUES[key]
		elseif key == "Size" and not names[self]:find("gui", 1, true) then
			return vector3(80, 2, 80)
		elseif key == "GetServerTimeNow" then
			return function()
				return clock
			end
		elseif EMPTY_LISTS[key] then
			return function()
				return {}
			end
		end
	end
	local child = make(`{names[self]}.{tostring(key)}`)
	rawset(self, key, child)
	return child
end
function meta:__call(...)
	local name = names[self]
	local owner, key = ...
	if name:match("%.FindFirst%a+$") or name:match("%.WaitForChild$") or name:match("%.GetService$") then
		return owner[key]
	end
	local answer = ANSWERS[name:match("([%w_]+)$") or ""]
	if answer ~= nil then
		return answer
	end
	return make(name .. "()")
end
function meta:__tostring()
	return `<{names[self]}>`
end
function meta.__concat(a, b)
	return tostring(a) .. tostring(b)
end
function meta.__len()
	return 0
end
function meta.__iter()
	return function()
		return nil
	end
end
for _, operator in { "__add", "__sub", "__mul", "__div", "__unm", "__mod", "__pow", "__idiv" } do
	meta[operator] = function()
		return 1
	end
end
function meta.__lt()
	return false
end
function meta.__le()
	return true
end
function make(name)
	local instance = setmetatable({}, meta)
	names[instance] = name
	return instance
end

local function valued(name, value)
	local instance = make(name)
	rawset(instance, "Value", value)
	return instance
end

-- The game
local game = make("game")
local world = game.Workspace
rawset(game, "workspace", world)
rawset(world, "ServerTime", valued("ServerTime", 50))
-- the picture of an item, so that tests/world.luau can drop one
rawset(game.ReplicatedStorage.EggTypes, "GetChildren", function()
	local picture = make("Decal")
	rawset(picture, "Texture", "rbxassetid://900001")
	return { picture }
end)
rawset(game.ReplicatedFirst, "IsBeesmas", valued("IsBeesmas", true))
local player = game.Players.LocalPlayer
local stats = { Capacity = valued("Capacity", 1e6), Honey = valued("Honey", 1e6), Pollen = valued("Pollen", 10) }
function stats:FindFirstChild(name)
	return self[name]
end
rawset(player, "CoreStats", stats)
rawset(player, "SpawnPos", valued("SpawnPos", roblox.CFrame.new(0, 5, 0)))

local FIELDS = { "Rose Field", "Pepper Patch", "Clover Field", "Pine Tree Forest", "Stump Field", "Mountain Top Field" }
if process.env.WORLD_FIGHT then
	--these fights are in other fields too
	for _, name in { "Mushroom Field", "Strawberry Field", "Sunflower Field", "Ant Field", "Coconut Field" } do
		table.insert(FIELDS, name)
	end
end
rawset(world.FlowerZones, "GetChildren", function()
	local zones = {}
	for _, name in FIELDS do
		rawset(world.FlowerZones[name], "Name", name)
		table.insert(zones, world.FlowerZones[name])
	end
	return zones
end)

-- cooldowns of toys are numbers
local toys = make("Toys")
rawset(world, "Toys", toys)
setmetatable(toys, {
	__index = function(self, name)
		if name == "FindFirstChild" then
			return function(_, key)
				return self[key]
			end
		elseif type(name) == "string" and name:match("^%u") and not SIGNALS[name] then
			local toy = make(`toy {name}`)
			for _, key in { "Cooldown", "PlaytimeCooldown", "CostAmount" } do
				rawset(toy, key, valued(key, 60))
			end
			rawset(self, name, toy)
			return toy
		end
		return meta.__index(self, name)
	end,
})

local hive = {}
for x = 1, 5 do
	hive[`x{x}`] = {}
	for y = 1, 6 do
		hive[`x{x}`][`y{y}`] = { Type = "Bomber", Lvl = 5, Traits = {}, Mutas = {} }
	end
end
local cache = {
	Eggs = { ["Slot-Swapper"] = 2, Treat = 50, Cog = 5 },
	Honeycomb = hive,
	UnlockedCells = 30,
	Quests = { Active = {}, Completed = {}, PoolTimers = {}, PoolLastQuests = {} },
	Totals = { EggUses = {}, Bundles = {}, ToyUses = {} },
	Collectors = { "Scythe" },
	Accessories = { "Fire Mask" },
	Stickers = {
		Book = {},
		Inbox = {},
		BookSize = 1,
		SpreadID = 1,
		SpreadEpoch = 0,
		Stack = { IDs = {}, LastAddTime = 0, LastActivateTime = 0 },
	},
	WindShrine = { Donations = {} },
	EquippedCollector = "Scythe",
	EquippedSprinkler = "Basic Sprinkler",
	EquippedParachute = "Glider",
}
for _, key in
	{
		"MonsterTimes",
		"PlayerActiveTimes",
		"SystemTimes",
		"ToyTimes",
		"ToyPlaytimes",
		"Groups",
		"Settings",
		"Abilities",
		"Badges",
	}
do
	cache[key] = {}
end

local buff_tiles = {}
--- Planters that stand somewhere, and the kinds there are. tests/world.luau lets them grow
local planters = {}
local planter_types = { Plastic = { DisplayName = "Plastic Planter", MaxGrowth = 7200 } }
local function get_upvalue(fn)
	local name = names[fn] or ""
	if type(fn) == "function" then
		--the check of the executor returns what it asks for
		return fn()
	elseif name:find("ClientStatCache", 1, true) then
		return cache
	elseif name:find("BuffTile", 1, true) then
		return { TilesByTag = buff_tiles }
	elseif name:find("EggTypes", 1, true) then
		return setmetatable({ Treat = { DisplayName = "Treat", TreatValue = 1 } }, {
			__index = function(_, key)
				return { DisplayName = key }
			end,
		})
	elseif name:find("PlanterTypes", 1, true) then
		return planter_types
	elseif name:find("LocalPlanters", 1, true) then
		return planters
	elseif name:find("Quests", 1, true) then
		return { Example = {} }
	end
	return {}
end

local function secure_call(fn, _, ...)
	local name = names[fn] and names[fn]:match("([%w_]+)$")
	if not name then
		return fn(...)
	elseif ANSWERS[name] ~= nil then
		return ANSWERS[name]
	elseif name == "GetProgression" then
		return {}
	elseif name == "GetBeeFile" then
		return hive.x1.y1
	end
	return nil
end

-- The executor
local background = {}
local hooks = {}
local env
local loaded = { ["remotes/secure_call"] = { secure_call }, ["utils/leopard-syn"] = { { Serialize = constant("") } } }

--- Read before anything starts: reading waits for the disk, and on a busy computer that used up the steps the
--- script has for starting
local sources: { [string]: string } = {}
local function read_sources(folder)
	for _, entry in fs.readDir(folder) do
		if fs.isDir(folder .. entry) then
			read_sources(`{folder}{entry}/`)
		elseif entry:match("%.luau$") then
			sources[folder .. entry] = fs.readFile(folder .. entry)
		end
	end
end
read_sources(ROOT)

local function import(name)
	if type(name) ~= "string" then
		return name
	end
	local path = name:sub(4)
	if path == "types" then
		return {}
	elseif not loaded[path] then
		local file = `{ROOT}{path}.luau`
		if not sources[file] then
			file = `{ROOT}{path}/init.luau`
		end
		local module = luau.load(sources[file], { debugName = path, environment = env, injectGlobals = true })
		loaded[path] = { module() }
	end
	return loaded[path][1]
end

local function maker(name)
	return function()
		return make(name)
	end
end
local function class(name)
	return {
		new = maker(name),
		fromRGB = maker(name),
		fromHex = maker(name),
		fromOffset = maker(name),
		fromScale = maker(name),
		fromEnum = maker(name),
	}
end
local function nothing() end

env = {
	game = game,
	workspace = world,
	require = import,
	Instance = {
		new = function(name)
			local instance = make(`gui.{name}`)
			rawset(instance, "Clone", function(self)
				return self
			end)
			return instance
		end,
	},
	Enum = make("Enum"),
	Vector3 = roblox.Vector3,
	Vector2 = roblox.Vector2,
	CFrame = roblox.CFrame,
	DateTime = {
		now = function()
			return { ToIsoDate = constant("") }
		end,
	},
	task = {
		spawn = function(fn)
			table.insert(background, if type(fn) == "thread" then fn else coroutine.create(fn))
			return fn
		end,
		wait = function(seconds)
			if world_runs then
				return coroutine.yield(seconds or 0)
			end
			clock += seconds or 0.03
			coroutine.yield()
			return seconds or 0.03
		end,
		defer = nothing,
		cancel = nothing,
		delay = function()
			return {}
		end,
	},
	os = {
		clock = function()
			clock += if world_runs then 1e-7 else 0.001
			return clock
		end,
		time = function()
			return 1000 + clock // 1
		end,
		date = constant("10:00:00"),
	},
	debug = setmetatable({
		getupvalue = get_upvalue,
		getupvalues = function()
			return {}
		end,
		setupvalue = nothing,
		info = constant("Luau"),
		traceback = debug.traceback,
	}, { __index = debug }),
	typeof = function(value)
		if names[value] then
			return "Instance"
		elseif type(value) == "userdata" then
			return if tostring(value):find(", ", 1, true) then "Vector3" else "userdata"
		end
		return type(value)
	end,
	_G = {},
	tick = function()
		return clock
	end,
	warn = nothing,
	getconnections = function(event)
		--a button of tests/world.luau that does something
		local clicked = type(event) == "table" and rawget(event, "Clicked")
		return { { Function = clicked or nothing, Disable = nothing, Enable = nothing } }
	end,
	hookfunction = function(_, hook)
		table.insert(hooks, hook)
		return nothing
	end,
	newcclosure = function(fn)
		return fn
	end,
	cloneref = function(instance)
		return instance
	end,
	getthreadidentity = constant(2),
	isfunctionhooked = constant(false),
	isfile = function(path)
		return files[path] ~= nil
	end,
	isfolder = constant(true),
	readfile = function(path)
		return files[path] or error("no such file")
	end,
	writefile = function(path, text)
		files[path] = text
	end,
	delfile = function(path)
		files[path] = nil
	end,
	listfiles = function()
		local list = {}
		for path in files do
			table.insert(list, path)
		end
		table.sort(list)
		return list
	end,
	identifyexecutor = constant("Test"),
	getcustomasset = constant(""),
	loadstring = function(...)
		return load_text(...)
	end,
	request = constant({}),
	settings = maker("settings"),
	gethui = maker("hui"),
	getrenv = constant({}),
	getsenv = constant({}),
	getgenv = constant({}),
	getfenv = constant({}),
	WebSocket = { connect = maker("socket") },
}
for _, name in
	{
		"restorefunction",
		"setthreadidentity",
		"setfenv",
		"makefolder",
		"setclipboard",
		"firesignal",
		"queue_on_teleport",
	}
do
	env[name] = nothing
end
for name in
	([[Color3 UDim2 UDim TweenInfo NumberRange NumberSequence ColorSequence NumberSequenceKeypoint ColorSequenceKeypoint
	RaycastParams Rect Font BrickColor]]):gmatch("%w+")
do
	env[name] = class(name)
end
-- Sizes are made like in the game: the menu reads them back to find out how much room is left
do
	local meta = {}
	local function udim(scale, offset)
		return { Scale = scale or 0, Offset = offset or 0 }
	end
	local function udim2(x, y)
		return setmetatable({ X = x, Y = y, Width = x, Height = y }, meta)
	end
	local function add(a, b, sign)
		return udim2(
			udim(a.X.Scale + sign * b.X.Scale, a.X.Offset + sign * b.X.Offset),
			udim(a.Y.Scale + sign * b.Y.Scale, a.Y.Offset + sign * b.Y.Offset)
		)
	end
	meta.__add = function(a, b)
		return add(a, b, 1)
	end
	meta.__sub = function(a, b)
		return add(a, b, -1)
	end
	no_size = udim2(udim(), udim())
	env.UDim = { new = udim }
	env.UDim2 = {
		new = function(a, b, c, d)
			if type(a) == "table" then
				return udim2(a, b)
			end
			return udim2(udim(a, b), udim(c, d))
		end,
		fromOffset = function(x, y)
			return udim2(udim(0, x), udim(0, y))
		end,
		fromScale = function(x, y)
			return udim2(udim(x, 0), udim(y, 0))
		end,
	}
end

-- Running it
local problems: { [string]: boolean } = {}
local count = 0
local function report(what, message)
	local text = tostring(message)
	local first = text:gsub("\n.*", "")
	if not problems[first] then
		problems[first] = true
		print(`  {what}: {text:sub(1, 500)}`)
	end
end
local function run(what, fn, steps)
	count += 1
	local thread = coroutine.create(function()
		local ok, result = xpcall(fn, function(message)
			return `{message}\n{debug.traceback()}`
		end)
		if not ok then
			report(what, result)
		end
		return result
	end)
	for _ = 1, steps do
		local ok, result = coroutine.resume(thread)
		if not ok then
			report(what, result)
		end
		if coroutine.status(thread) == "dead" then
			return true, result
		end
	end
	return false
end

if MODE == "bundle" or MODE == "weak" then
	-- The file people download, as one piece. "weak" is an executor that has almost none of the usual functions.
	if MODE == "weak" then
		for name in
			([[getconnections hookfunction restorefunction isfunctionhooked newcclosure cloneref getthreadidentity
			setthreadidentity setclipboard firesignal queue_on_teleport gethui getrenv getsenv getfenv setfenv request
			WebSocket isfile isfolder readfile writefile makefolder listfiles identifyexecutor loadstring]]):gmatch(
				"%w+"
			)
		do
			env[name] = nil
		end
	end
	local warnings = {}
	env.warn = function(...)
		table.insert(warnings, table.concat({ ... }, " "))
	end
	local script =
		luau.load(fs.readFile("script.lua"), { debugName = "script", environment = env, injectGlobals = true })
	if not run(MODE, script, 90000) then
		report(MODE, "the script never finished starting")
	end
	for _, text in warnings do
		report(MODE, text)
	end
	if env._G.loading ~= nil or not env._G.atlas then
		report(MODE, "there is no window")
	end
	-- the background loops of the started script, the farm loop is one of them
	for _, thread in background do
		for _ = 1, 40 do
			if coroutine.status(thread) ~= "suspended" then
				break
			end
			count += 1
			local ok, message = coroutine.resume(thread)
			if not ok then
				report(MODE, message)
			end
		end
	end
	assert(count > 200, "nothing runs in the background")
	print(`{MODE}: {count} runs`)
	process.exit(if next(problems) then 1 else 0)
end

-- an option has one callback: a second module that asks for it silently takes it from the first
local Wiring = import("@s/core/config")
local callbacks = {}
do
	local on_change = Wiring.OnChange
	Wiring.OnChange = function(id, fn)
		local from = debug.info(2, "s")
		callbacks[id] = callbacks[id] or {}
		callbacks[id][from] = true
		return on_change(id, fn)
	end
end

if MODE == "world" then
	--read once at the start, like all settings of the game
	rawset(game.ReplicatedStorage.Config.TargetPracticeBeamDur, "Value", tonumber(process.env.WORLD_TARGETS) or 4)
	local lob_path = luau.load(fs.readFile("tests/lobs.luau"), { debugName = "lob_path" })()
	lob_path.IsA = constant(true)
	rawset(game.ReplicatedStorage, "LobPath", lob_path)
	--things that happen later, or are called off before
	env.task.delay = function(seconds, fn)
		local thread = coroutine.create(function()
			coroutine.yield(seconds)
			fn()
		end)
		table.insert(background, thread)
		return thread
	end
	env.task.cancel = function(thread)
		if type(thread) == "thread" and coroutine.status(thread) == "suspended" then
			coroutine.close(thread)
		end
	end
end
local Errors = import("@s/plus/errors")
assert(
	run("start", function()
		return import("@s/plus/boot")
	end, 90000),
	"the script never finished starting"
)

local Config, Manager, State = import("@s/core/config"), import("@s/core/manager"), import("@s/state")
assert(#Manager.Queue > 20, `{#Manager.Queue} tasks, the script did not start: {Errors.Text()}`)
local Items = import("@s/listeners/state").Items
import("@s/movement/field").Set("Rose Field", true, true)

if MODE == "world" then
	-- an hour of farming on the real map, see there
	local play = luau.load(fs.readFile("tests/world.luau"), { debugName = "world" })()
	local fine = play({
		import = import,
		make = make,
		valued = valued,
		constant = constant,
		roblox = roblox,
		lob_path = game.ReplicatedStorage.LobPath,
		world = world,
		player = player,
		stats = stats,
		cache = cache,
		tiles = buff_tiles,
		planters = planters,
		planter_types = planter_types,
		background = background,
		hooks = hooks,
		env = env,
		report = report,
		minutes = tonumber(process.args[2]) or 20,
		seed = tonumber(process.args[3]) or 1,
		everything = process.args[4] == "all",
		chaos = process.args[4] == "chaos",
		anomaly = process.args[4] == "anomaly",
		busy = process.args[4] == "busy",
		rbc = process.args[4] == "rbc",
		--- Sends an event of the game to everything in the script that listens to it
		fire = function(name, ...)
			local heard = 0
			for path, list in connected do
				if path:match("([%w_]+)$") == name then
					for _, fn in table.clone(list) do
						fn(...)
						heard += 1
					end
				end
			end
			assert(heard > 0, `nothing listens to {name}`)
		end,
		stay = tonumber(process.args[5]),
		follow = process.args[6] == "follow",
		level = if process.args[4] == "max" then "Max" elseif process.args[4] == "medium" then "Medium" else "Easy",
		micros = tonumber(process.args[5]) or 0,
		start = function()
			world_runs = true
		end,
		now = function()
			return clock
		end,
		pass = function(seconds)
			clock += seconds
		end,
	})
	process.exit(if fine and not next(problems) then 0 else 1)
elseif MODE == "tasks" then
	for id, from in callbacks do
		local modules = {}
		for name in from do
			table.insert(modules, name)
		end
		if #modules > 1 then
			report("wiring", `{id} has a callback in {table.concat(modules, " and ")}, only the last one runs`)
		end
	end
	--Atlas did not publish this one, and its option is not in the menu
	local known = { combo_field = true }
	for _, list in { Manager.Queue, Manager.Fallback } do
		for _, entry in list do
			known[entry.Name] = true
		end
	end
	for name in Manager.EnabledTasks do
		if not known[name] then
			report("wiring", `{name} is turned on but there is no such task`)
		end
	end
	-- names in the code: Cancel("x"), CancelTask1("x"), EnabledTasks.x and Task1.Name == "x"
	local function scan(folder)
		for _, entry in fs.readDir(folder) do
			local path = `{folder}/{entry}`
			if fs.isDir(path) then
				scan(path)
			elseif entry:match("%.luau$") and not entry:find("types", 1, true) then
				local code = fs.readFile(path):gsub("%-%-[^\n]*", "")
				for _, pattern in
					{
						'Manager%.Cancel%(%s*"([%w_]+)"',
						'CancelTask[12]%(%s*"([%w_]+)"',
						"EnabledTasks%.([%w_]+)",
						't[12]%.Name == "([%w_]+)"',
					}
				do
					for name in code:gmatch(pattern) do
						if not known[name] then
							report("wiring", `{path} names the task {name}, which does not exist`)
						end
					end
				end
			end
		end
	end
	scan("src")
end

local function all_on()
	for id, default in Config.Defaults do
		if type(default) == "boolean" then
			Config.State[id] = true
		end
	end
end
local function find_task(name)
	for _, entry in Manager.Queue do
		if entry.Name == name then
			return entry
		end
	end
	error(`no task {name}`)
end

if MODE == "tasks" then
	all_on()
	for _, entry in Manager.Queue do
		table.clear(State.Context)
		State.Task1 = entry
		run(entry.Name, function()
			return entry.FN(State.Context)
		end, 400)
	end
elseif MODE == "farm" then
	all_on()
	local center = State.FieldPosition
	for round = 1, 3 do
		if round > 1 then
			for name, combo in { ["Scorching Star Aura"] = 5, Precision = round * 4 - 2, ["Rose Field Boost"] = 3 } do
				local started = clock - (if round == 2 then 1 else 45)
				buff_tiles[name] = { TimerStart = started, TimerDur = 60, Combo = combo, Obj = make("tile") }
			end
		end
		for _, entry in Manager.Fallback do
			-- something of everything lies around
			for i = 1, 3 do
				local pos = center + vector3(i * 5, 0, 3)
				Items.Precise[i] = { Field = "Rose Field", Position = pos, End = clock + 50, Mark = i == 3 }
				Items.PreciseGroup[i] = 9
				Items.Flame[pos] = { Active = true, Position = pos, End = clock + 99, Field = "Rose Field" }
				local bucket = Items.Field["Rose Field"]
				for _, kind in { "Token", "TreatToken", "PriorityToken", "TokenLink", "ItemToken", "Sticker" } do
					bucket[kind][kind .. i] = pos
					Items.TokensIdMap[kind .. i] = { End = clock + 60, Bucket1 = bucket[kind] }
				end
				bucket.BuffToken[`b{i}`] = { Pos = pos, Name = "Focus" }
			end
			Items.Mark[1] = { Position = center, Radius = 12, Field = "Rose Field" }
			Items.PreciseMark[1] = true
			Items.XFlame, Items.Scorching = 20, 5

			table.clear(State.Context)
			State.Task2 = entry
			run(entry.Name, function()
				return entry.FN(State.Context)
			end, 300)
		end
	end
elseif MODE == "options" then
	local ids = {}
	for id in Config.Defaults do
		table.insert(ids, id)
	end
	table.sort(ids)
	for _, turned in { true, false } do
		for _, id in ids do
			local default = Config.Defaults[id]
			if type(default) == "boolean" then
				run(`option {id}`, function()
					local value = default ~= turned
					Config.State[id] = value
					Config.RunAction(id, value, not value)
				end, 60)
			end
		end
	end
	for _, file in fs.readDir(`{ROOT}ui_schema`) do
		for id in fs.readFile(`{ROOT}ui_schema/{file}`):gmatch('UI%.Button%([^,]+, "([%w_]+)"') do
			run(`button {id}`, function()
				Config.RunAction(id)
			end, 60)
		end
	end
elseif MODE == "background" then
	all_on()
	State.Window = { Visible = true }
	for _, tab in { "Home", "Farming", "Hive", "Combat", "Planters", "RBC", "Beesmas", "Settings" } do
		State.SelectedTab = { Name = tab, Index = 1 }
		for i, thread in background do
			for _ = 1, 12 do
				if coroutine.status(thread) ~= "suspended" then
					break
				end
				count += 1
				local ok, message = coroutine.resume(thread)
				if not ok then
					report(`background {i}`, message)
				end
			end
		end
	end
	-- the journal has to pass on what it sees
	local farm_check = import("@s/plus/farm_check")
	run("farming check", function()
		assert(farm_check.Wait() < 300, "the Farming Check measured nothing")
		assert(#farm_check.Text() > 50)
		farm_check.Reset()
		assert(farm_check.Wait() == 300, "Measure Again did not start again")
	end, 10)
end

if MODE == "leftovers" then
	local FieldApi = import("@s/movement/field")
	-- things that only run when the game asks for them
	all_on()
	local Quests = import("@s/features/quests")
	local sent = {}
	local real_event = import("@s/remotes").Event
	import("@s/remotes").Event = setmetatable({}, {
		__index = function(_, name)
			return function(...)
				table.insert(sent, `{name} {table.concat({ ... }, " ", 1, if type((...)) == "string" then 1 else 0)}`)
				if name == "ConstructHiveCellFromEgg" then
					return 1, true, hive, {}, {}
				elseif name == "GetBondToLevel" then
					return 500, 1
				elseif name == "BlenderCommand" then
					return { Recipe = "Gumdrops", Count = 1, StartTime = 0 }
				end
				return real_event[name](...)
			end
		end,
	})
	local function stand(pos)
		rawset(State.Root, "Position", pos)
	end
	local function was_sent(what)
		local found = table.find(sent, what)
		if not found then
			report(what, `was not sent, only: {table.concat(sent, ", ")}`)
		end
		table.clear(sent)
	end
	local function run_task(name)
		table.clear(State.Context)
		clock += 5000
		State.Bees = 40
		State.Task1 = find_task(name)
		return select(
			2,
			run(name, function()
				return find_task(name).FN(State.Context)
			end, 6000)
		)
	end

	local read_quests = Quests.Refresh
	Quests.Refresh = nothing
	hive.x1.y1.Lvl, hive.x1.y1.Mutas = 3, {}
	cache.Eggs.RoyalJelly, cache.Eggs.Treat, cache.Eggs.AntPass = 5, 5000, 1
	Config.State.quest_treats_keep, Config.State.quest_rj_keep, Config.State.quest_craft_keep = 0, 0, 0
	Config.State.quest_rj_bee_bl = {}
	Quests.State.Priority = { { Type = "RJ", Left = 1, Item = "RoyalJelly" } }
	run_task("quest_items")
	was_sent("ConstructHiveCellFromEgg ")
	cache.Settings.RollToGifted = true
	run_task("quest_items")
	if table.find(sent, "ConstructHiveCellFromEgg ") then
		report("quest_items", "a Royal Jelly was used although Auto-Jelly is on")
	end
	cache.Settings.RollToGifted = nil
	Quests.State.Priority = { { Type = "Level", Left = 1, Level = 6 } }
	run_task("quest_items")
	was_sent("ConstructHiveCellFromEgg ")

	-- Hide Decorations leaves the steps to Stick Bug alone
	do
		local games = world.Decorations:FindFirstChild("JumpGames")
		local gone, folder_gone = {}, false
		local children = {}
		for _, name in { "Mushroom", "RockClimbBamboo" } do
			local child = make(name)
			rawset(child, "Name", name)
			rawset(child, "Destroy", function()
				gone[name] = true
			end)
			table.insert(children, child)
		end
		rawset(games, "GetChildren", function()
			return children
		end)
		rawset(games, "Destroy", function()
			folder_gone = true
		end)
		local was = Config.State.hide_decorations
		Config.Set("hide_decorations", false)
		Config.Set("hide_decorations", true)
		if folder_gone or gone.Mushroom or not gone.RockClimbBamboo then
			report("hide_decorations", "the steps on the mushroom are not handled right")
		end
		Config.Set("hide_decorations", was)
	end

	-- Gumdrops for a quest: only in the field that is farmed, and not while the player is just passing
	do
		local FieldApi = import("@s/movement/field")
		local field_was, stood = State.FieldName, State.Root.Position
		local zones_before = table.clone(FieldApi.FieldSearch)
		table.clear(FieldApi.FieldSearch)
		local places = { ["Rose Field"] = 1000, ["Pepper Patch"] = 2000, [""] = 5000 }
		for _, name in { "Rose Field", "Pepper Patch" } do
			local x = places[name]
			table.insert(
				FieldApi.FieldSearch,
				{ name = name, min = vector3(x - 40, -50, -40), max = vector3(x + 40, 50, 40), height = 3 }
			)
		end
		local eggs_was = import("@s/remotes").EggTypes.Gumdrops
		import("@s/remotes").EggTypes.Gumdrops = { DisplayName = "Gumdrops", Usable = true, UseCooldown = 2 }
		cache.Eggs.Gumdrops = 50
		Quests.State.Priority = { { Type = "Items", Item = "Gumdrops", Left = 20 } }
		State.FieldName = "Pepper Patch"
		local function drops()
			local count = 0
			for _, what in sent do
				count += if what:find("^PlayerActivesCommand") then 1 else 0
			end
			table.clear(sent)
			return count
		end
		table.clear(sent)
		for _, place in { "", "Rose Field", "Rose Field", "Pepper Patch" } do
			stand(vector3(places[place], 3, 0))
			run_task("quest_items")
			if drops() > 0 then
				report("quest_items", `a Gumdrop was used {if place == "" then "outside of a field" else `in {place}`}`)
			end
		end
		run_task("quest_items")
		if drops() ~= 1 then
			report("quest_items", "no Gumdrop was used in the field")
		end
		State.Boosting = "Easy"
		run_task("quest_items")
		if drops() > 0 then
			report("quest_items", "a Gumdrop was used for a quest in a boost")
		end
		State.Boosting = nil
		State.FieldName = field_was
		stand(stood)
		table.clear(FieldApi.FieldSearch)
		table.move(zones_before, 1, #zones_before, 1, FieldApi.FieldSearch)
		import("@s/remotes").EggTypes.Gumdrops = eggs_was
	end

	Quests.State.Priority = { { Type = "Ant" } }
	run_task("ant_challenge")
	buff_tiles["Ant Challenge"] = { TimerStart = clock, TimerDur = 300, Obj = make("tile") }
	--every field is at the same place here, so forget the others
	local search = import("@s/movement/field").FieldSearch
	local others = table.clone(search)
	table.clear(search)
	Items.AntFire[make("flower")] = true
	local result = run_task("ant_challenge")
	if result ~= "farm" then
		report("ants", `the challenge runs but the task returned {result}`)
	end
	buff_tiles["Ant Challenge"] = nil
	table.clear(search)
	table.move(others, 1, #others, 1, search)

	local robot = make("Party Cogmower")
	rawset(robot, "Name", "Party Cogmower")
	rawset(robot, "PrimaryPart", make("robot part"))
	rawset(robot.PrimaryPart, "Position", State.FieldPosition)
	rawset(world, "GetChildren", function()
		return { robot }
	end)
	FieldApi.Set("Rose Field", true, true)
	result = run_task("roboparty")
	if result ~= "farm" then
		report("roboparty", `a party runs but the task returned {result}`)
	end

	-- a slime in a field is fought there, one in a blocked field is not
	local slime = make("Slime (Lvl 5)")
	rawset(slime, "Name", "Slime (Lvl 5)")
	rawset(slime, "Parent", world)
	local slime_root = make("HumanoidRootPart")
	rawset(slime_root, "Position", State.FieldPosition)
	rawset(slime, "HumanoidRootPart", slime_root)
	Items.Mob[slime] = true
	Config.State.gummy_beacon, Config.State.gummy_beacon_activate = true, false
	Config.State.gummy_beacon_fields_bl = {}
	result = run_task("gummy")
	if result ~= "farm" then
		report("gummy", `a slime is in the field but the task returned {result}`)
	end
	local blocked = {}
	for field in import("@s/movement/field").FieldNames do
		blocked[field] = true
	end
	Config.State.gummy_beacon_fields_bl = blocked
	result = run_task("gummy")
	if result ~= true then
		report("gummy", `every field is blocked but the task returned {result}`)
	end
	Items.Mob[slime] = nil

	-- treats: only bought when allowed, and never for more than a small part of the honey
	local honey = import("@s/services").LocalPlayer.CoreStats.Honey
	local had = honey.Value
	-- nobody walks here, so the shop is next to the hive
	local shop = import("@s/movement/shops").TreatShop
	local spawn = import("@s/services").LocalPlayer.SpawnPos
	local spawn_was, root_was = spawn.Value, State.Root.Position
	rawset(spawn, "Value", roblox.CFrame.new(shop.X, shop.Y, shop.Z))
	rawset(State.Root, "Position", shop)
	cache.Eggs.Treat = 0
	hive.x1.y1.Lvl = 3
	Quests.State.Priority = { { Type = "Level", Left = 1, Level = 6 } }
	Config.State.quest_treats, Config.State.quest_treats_most = true, 1000
	rawset(honey, "Value", 100000)
	table.clear(sent)
	run_task("quest_items")
	if table.find(sent, "ItemPackageEvent Purchase") then
		report("quest_items", "bought treats without enough honey")
	end
	rawset(honey, "Value", 1e12)
	run_task("quest_items")
	was_sent("ItemPackageEvent Purchase")
	rawset(honey, "Value", 1e12)
	Config.State.quest_treats = false
	run_task("quest_items")
	if table.find(sent, "ItemPackageEvent Purchase") then
		report("quest_items", "bought treats although it is off")
	end
	rawset(honey, "Value", had)
	rawset(spawn, "Value", spawn_was)
	rawset(State.Root, "Position", root_was)

	-- Dapper Bear: bought once, not again after the answer
	local shops = import("@s/movement/shops")
	local dapper = import("@s/plus/dapper")
	local real_offers = dapper.Offers
	dapper.Offers = function()
		local cost = { { Category = "Eggs", Type = "Ticket", Amount = 10 } }
		return { { Bundle = "Dapper Bundle 1", Beequip = "Thimble", Cost = cost, Key = "one" } }
	end
	local root_before = State.Root.Position
	rawset(State.Root, "Position", shops.DapperBeequipShop)
	cache.Eggs.Ticket = 100
	Config.State.dapper, Config.State.dapper_keep_tickets = true, 95
	Config.State.dapper_beequips = { Thimble = true }
	table.clear(sent)
	run_task("dapper_shop")
	if #sent > 0 then
		report("dapper", "spent tickets that should be kept")
	end
	Config.State.dapper_keep_tickets = 0
	run_task("dapper_shop")
	was_sent("ItemPackageEvent Purchase")
	run_task("dapper_shop")
	if #sent > 0 then
		report("dapper", "bought the same offer twice")
	end
	dapper.Offers = real_offers
	rawset(State.Root, "Position", root_before)

	-- a hidden sticker next to the player is clicked, one that stays is left alone
	local sticker = make("HiddenStickerPart")
	rawset(sticker, "Position", root_before)
	rawset(sticker, "Parent", world)
	local detector = make("ClickDetector")
	rawset(detector, "MaxActivationDistance", 50)
	rawset(sticker, "FindFirstChildOfClass", function()
		return detector
	end)
	local folder = make("HiddenStickers")
	rawset(folder, "GetChildren", function()
		return { sticker }
	end)
	local find_was = rawget(world, "FindFirstChild")
	rawset(world, "FindFirstChild", function(_, name)
		return if name == "HiddenStickers" then folder else make(name)
	end)
	rawset(world, "HiddenStickers", folder)
	Config.State.hidden_stickers = true
	result = run_task("hidden_stickers")
	if result ~= false then
		report("hidden_stickers", `a sticker is right here but the task returned {result}`)
	end
	run("hidden_stickers", function()
		result = find_task("hidden_stickers").FN(State.Context)
	end, 300)
	if result ~= true then
		report("hidden_stickers", "a sticker that can't be collected is tried again at once")
	end
	rawset(world, "FindFirstChild", find_was)

	-- the Sticker Stack in RBC: from the chosen round on, and only at the start of a round
	local RBC = import("@s/plus/rbc")
	local stack = import("@s/plus/sticker_stack")
	local real_next, real_active, real_running, real_done = stack.Next, RBC.Active, RBC.Running, RBC.QuestDone
	stack.Next = function()
		return "Tickets", "25 Tickets"
	end
	local challenge = { Round = 5, RoundState = "Running", ActiveQuest = { Tasks = { { Type = "Collect Pollen" } } } }
	RBC.Active = function()
		return challenge
	end
	RBC.Running = function()
		return true
	end
	RBC.QuestDone = function()
		return false
	end
	local prompt = import("@s/services").LocalPlayer.PlayerGui.ScreenGui:FindFirstChild("RoboBearPrompt")
	rawset(prompt, "Visible", false)
	local stack_root = State.Root.Position
	rawset(State.Root, "Position", world.Toys["Sticker Stack"].Platform.Position)
	for _, id in { "rbc_boosters", "rbc_mask", "rbc_tool", "rbc_gold_cog", "rbc_quit_at_round", "rbc_disable_at_round" } do
		Config.State[id], Config.Values[id] = false, false
	end
	Config.State.rbc_stacker, Config.State.rbc_stacker_round = true, 10
	for _, case in { { 5, 0, false }, { 12, 400, false }, { 12, 0, true } } do
		challenge.Round = case[1]
		RBC.State.Phase, RBC.State.Answer, RBC.State.Starting = nil, nil, nil
		table.clear(sent)
		RBC.State.RoundStartedAt = clock + 5000 - case[2]
		run_task("rbc")
		local activated = table.find(sent, "StickerStackActivate Tickets") ~= nil
		if activated ~= case[3] then
			report("rbc stacker", `round {case[1]}, {case[2]} seconds in: {activated}, {table.concat(sent, ", ")}`)
		end
	end
	--a round that is played tells the materials which one it is, and turns them on
	local unlocked = import("@s/movement/field").FieldNames
	local rose_before = unlocked["Rose Field"]
	unlocked["Rose Field"] = true
	challenge.ActiveQuest.Tasks[1].Zone = "Rose Field"
	Config.State.rbc_stacker, Config.State.materials = false, false
	Config.State.rbc_materials, Config.State.rbc_materials_min = true, 10
	for _, case in { { 5, false }, { 12, true } } do
		challenge.Round = case[1]
		RBC.State.Phase, RBC.State.Answer, RBC.State.Starting = nil, nil, nil
		RBC.State.RoundStartedAt = clock + 5000
		Manager.EnabledTasks.materials = nil
		run_task("rbc")
		local enabled = Manager.EnabledTasks.materials == true
		if enabled ~= case[2] or State.Context.RoundRBC ~= case[1] then
			report("rbc materials", `round {case[1]}: {enabled}, the round is {State.Context.RoundRBC}`)
		end
	end
	Config.State.materials = true
	unlocked["Rose Field"] = rose_before
	stack.Next, RBC.Active, RBC.Running, RBC.QuestDone = real_next, real_active, real_running, real_done
	rawset(State.Root, "Position", stack_root)

	-- a config never turns the anti lag options on by itself
	local import_config = import("@s/features/config/files").ImportJSON
	local decoded = {}
	local http = import("@s/services").HttpService
	rawset(http, "JSONDecode", function()
		return decoded
	end)
	for _, keep in { false, true } do
		Config.State.hide_flowers, Config.State.hide_textures, Config.State.errands_stay = false, false, 0
		decoded = { hide_flowers = true, hide_textures = true, errands_stay = 5, antilag_keep = keep }
		run("import", function()
			assert(import_config("{}", "default"))
		end, 60)
		if
			Config.State.hide_flowers ~= keep
			or Config.State.hide_textures ~= keep
			or Config.State.errands_stay ~= 5
		then
			report("import", `with antilag_keep = {keep} flowers are {Config.State.hide_flowers}`)
		end
	end
	Config.State.hide_flowers, Config.State.hide_textures, Config.State.antilag_keep = false, false, false
	rawset(http, "JSONDecode", nil)

	-- Red 21: every option exists, has the right kind and range, and none spends items or changes the looks
	local preset = import("@s/plus/preset_config")
	local looks = import("@s/plus/constants/session_options")
	local red
	local all_presets = {}
	run("preset", function()
		red = preset.Options()
		for _, name in preset.Names do
			all_presets[name] = preset.Options(name)
			assert(all_presets[name].field == red.field and all_presets[name].precise, name)
		end
	end, 60)
	do
		local boost, rbc = all_presets["Red Boost"] or {}, all_presets["Red RBC"] or {}
		if boost.quest_enabled ~= false or boost.rbc_enabled ~= false or boost.toys_enabled ~= true then
			report("preset", "Red Boost leaves the field for more than toys")
		end
		if rbc.rbc_enabled ~= true or rbc.rbc_daily ~= 0 or rbc.ant ~= false or rbc.rbc_buy_pass ~= false then
			report("preset", "Red RBC does not do only challenges")
		end
		if boost.convert_ticket_boost ~= true or not boost.convert_allowed_instants["Ticket Converters"] then
			report("preset", "Red Boost does not convert on the spot")
		end
	end
	local every_option = {}
	for name, options in all_presets do
		for id, value in options do
			table.insert(every_option, { id, value, name })
		end
	end
	for _, entry in every_option do
		local id, value = entry[1], entry[2]
		local default = Config.Defaults[id]
		if default == nil or type(default) ~= type(value) then
			report("preset", `{id} is {type(value)}, the option is {type(default)}`)
		end
		local slider = Config.Sliders[id]
		if slider and (value < slider.Min or value > slider.Max) then
			report("preset", `{id} = {value} is not between {slider.Min} and {slider.Max}`)
		end
		if looks[id] and value then
			report("preset", `{id} changes how the game looks`)
		end
	end
	-- nothing that uses items up stays on, also not from the config that was used before
	do
		local spending = import("@s/plus/constants/spending")
		local core = import("@s/plus/preset_core")
		local everything = {}
		for id, default in Config.Defaults do
			everything[id] = if type(default) == "boolean" then true else default
		end
		everything.quest_goo_method, everything.rbc_goo_method = "Gumdrops", "Gumdrops"
		everything.rbc_buy_drives = { Red = true }
		--quests may use items in Red 21, but never the last ones of a kind and nothing rare
		local for_quests = { quest_items = true, quest_goo_method = "Gumdrops" }
		if red.quest_items_keep < 25 or red.quest_items_rare then
			report("spending", "quests use up everything in Red 21")
		end
		for name, options in all_presets do
			local values = core.Merge(everything, Config.Defaults, options, looks)
			for id, off in spending do
				local value = values[id]
				if name == "Red 21" and for_quests[id] == value then
					continue
				end
				if if type(off) == "table" then next(value) ~= nil else value ~= off then
					report("spending", `{id} stays on in {name}`)
				end
			end
			local tickets = values.convert_allowed_instants["Ticket Converters"]
			if not values.convert_micro_boost or tickets and not values.convert_ticket_boost then
				report("spending", `{name} converts with items outside of boosts`)
			end
			for id in looks do
				if values[id] then
					report("preset", `{name} turns {id} on`)
				end
			end
		end
		local merged = core.Merge(everything, Config.Defaults, red or {}, looks)
		for id, off in spending do
			local value = merged[id]
			if Config.Defaults[id] == nil then
				report("spending", `{id} is no option`)
			elseif for_quests[id] == value then
				continue
			elseif if type(off) == "table" then next(value) ~= nil else value ~= off then
				report("spending", `{id} stays on`)
			end
		end
		for _, id in { "hide_flowers", "hide_textures", "antilag_keep" } do
			if red and red[id] or looks[id] and merged[id] then
				report("preset", `{id} is turned on`)
			end
		end
		local ways = merged.convert_allowed_instants
		if not merged.convert_micro_boost or not ways["Micro Converter"] or ways["Ticket Converters"] then
			report("spending", "Micro-Converters are not only for boosts")
		end
	end
	if not red or not red.planters_enabled or not red.precise or red.precise_mark_stand then
		report("preset", "it is not the red one")
	end
	run("preset file", function()
		for _, name in preset.Names do
			assert(preset.Create(name))
		end
	end, 60)
	-- the Meta Hive page tells something in every state, and its texts are in the labels
	do
		local said = {}
		local before = {}
		for _, id in
			{ "goal_have", "goal_about", "goal_step1", "goal_change1", "goal_beequip1", "layout_text1", "layout_map" }
		do
			local events = Config.GetEvents(id)
			before[id] = events.Update
			events.Update = function(value)
				said[id] = value
			end
		end
		for _, goal in
			{ "Automatic", "Red Meta", "Red Combos", "Red Endgame", "Red Robo Bear", "Blue Meta", "White Meta" }
		do
			table.clear(said)
			Config.State.hive_goal, Config.Values.hive_goal = goal, goal
			run("hive_goal", function()
				Config.RunAction("hive_goal", goal)
			end, 60)
			for _, id in { "goal_have", "goal_about", "goal_step1", "goal_change1", "goal_beequip1" } do
				if type(said[id]) ~= "string" or said[id] == "" then
					report("meta hive", `{goal}: {id} is empty`)
				end
			end
			if goal ~= "Automatic" and not (said.goal_have or ""):find(`^{goal}: you have %d+ of %d+ bees`) then
				report("meta hive", `{goal}: {said.goal_have}`)
			end
			for _, from in { "My Bees", "The Goal Hive" } do
				Config.State.layout_from = from
				run("layout_find", function()
					Config.RunAction("layout_find")
				end, 600)
				if
					type(said.layout_text1) ~= "string"
					or said.layout_text1 == "Looking..."
					or type(said.layout_map) ~= "table"
				then
					report("meta hive", `{goal}, {from}: {tostring(said.layout_text1)}`)
				end
			end
		end
		for id, update in before do
			Config.GetEvents(id).Update = update
		end
		for _, id in { "hive_goal", "layout_from" } do
			Config.Set(id, Config.Defaults[id], true)
		end
	end

	-- the buttons that load them: every option arrives, whatever the files look like
	do
		local autoload = import("@s/features/config/autoload")
		local function press(id, name, what)
			local said = {}
			local notify = State.Notify
			State.Notify = function(title, text)
				table.insert(said, `{title}: {text}`)
			end
			run(id, function()
				Config.RunAction(id, true)
			end, 600)
			State.Notify = notify
			local wrong = {}
			for option, wanted in all_presets[name] do
				local now = Config.Values[option]
				local same = now == wanted
				if type(wanted) == "table" and type(now) == "table" then
					same = true
					for key, value in wanted do
						same = same and (now[key] == true) == (value == true)
					end
				end
				if not same then
					table.insert(wrong, `{option} is {tostring(now)}, not {tostring(wanted)}`)
				end
			end
			if State.ActiveConfig ~= name or State.SelectedConfig ~= name or #wrong > 0 then
				report(
					"load config",
					`{name} {what}: {State.ActiveConfig} is loaded, {table.concat(wrong, "; ", 1, math.min(#wrong, 3))}`
				)
			end
			if not said[1] or not said[1]:find(`^{name}: `) or said[1]:find("did not change", 1, true) then
				report("load config", `{name} {what} says: {table.concat(said, " / ")}`)
			end
			return said[1] or ""
		end
		local buttons = {
			{ "preset_farm_load", "Red Farm" },
			{ "preset_red_load", "Red 21" },
			{ "preset_boost_load", "Red Boost" },
			{ "preset_rbc_load", "Red RBC" },
		}
		for _, button in buttons do
			files[`atlas/{button[2]}.json`] = nil
			press(button[1], button[2], "for the first time")
			press(button[1], button[2], "again")
		end
		--a file of that name that the player made, one that was cut off, and one of an older version
		files["atlas/Red Farm.json"] = "{}"
		press("preset_farm_load", "Red Farm", "over an empty file")
		files["atlas/Red Farm.json"] = '{"field": "Rose Fi'
		press("preset_farm_load", "Red Farm", "over a broken file")
		files["atlas/Red 21.json"] = '{"field": "Rose Field", "errands_stay": 7}'
		files["atlas/_preset_red_21.txt"] = "3"
		local text = press("preset_red_load", "Red 21", "over an old one")
		if
			not text:find("Red 21 before", 1, true) or not files["atlas/Red 21 before.json"]:find("Rose Field", 1, true)
		then
			report("load config", `the old file is gone: {text}`)
		end
		--a file that is not there yet right after it was written
		local read = env.readfile
		files["atlas/Red Farm.json"] = nil
		env.readfile = function(path)
			return if path == "atlas/Red Farm.json" then error("not there yet") else read(path)
		end
		press("preset_farm_load", "Red Farm", "with a slow executor")
		env.readfile = read
		--Red Farm starts by itself from now on, Red RBC does not
		press("preset_farm_load", "Red Farm", "to stay")
		press("preset_rbc_load", "Red RBC", "for a while")
		if
			not files["atlas/_autoload.json"]:find("Red Farm", 1, true)
			or files["atlas/_autoload.json"]:find("Red RBC", 1, true)
		then
			report("load config", `the next start uses {files["atlas/_autoload.json"]}`)
		end
		files["atlas/_autoload.json"] = nil
		assert(autoload)
		for id, default in Config.Defaults do
			Config.Set(id, default, true)
		end
		State.ActiveConfig, State.SelectedConfig = "default", "default"
	end

	-- only toys that cost nothing are turned on, whatever the game asks for them
	do
		local prices = { ["Wealth Clock"] = 0, ["Treat Dispenser"] = 0, ["Memory Match"] = 1 }
		for name, price in prices do
			rawset(world.Toys[name].CostAmount, "Value", price)
		end
		local options
		run("preset toys", function()
			options = preset.Options()
		end, 60)
		if
			not options.wealth_clock
			or not options.dispenser_treat
			or options.memorymatch_basic
			or options.dispenser_glue
		then
			report("preset toys", "it does not look at the price")
		end
		if not options.toys_enabled or not options.rbc_enabled or options.rbc_daily ~= 1 or not options.ant then
			report("preset toys", "toys, RBC or the Ant Challenge are off")
		end
		for name in prices do
			rawset(world.Toys[name].CostAmount, "Value", 60)
		end
	end

	-- limits: one Ant Challenge for every trip, and Robo Bear Challenges per day
	do
		local Errands = import("@s/plus/errands")
		local Daily = import("@s/plus/daily")
		local ants, rbc = find_task("ant_challenge"), find_task("rbc")
		local presses, moved_to = 0, {}
		local remotes, movement = import("@s/remotes"), import("@s/movement")
		local button_was, quests_was = remotes.Button, cache.Quests.Completed
		remotes.Button = function(_, text)
			presses += if text then 0 else 1
			return nil
		end
		local console_status = State.Console.Status
		State.Console.Status = function(_, ...)
			table.insert(moved_to, table.concat({ ... }, " "))
		end
		local state_was = table.clone(Config.State)
		Config.State.ant, Config.State.errands_stay, Config.State.errands_quests = true, 15, 5
		cache.Eggs.AntPass, cache.Eggs.RoboPass = 5, 5
		State.Bees = 45
		local function visit(task, seconds, stay)
			clock += seconds
			table.clear(moved_to)
			table.clear(State.Context)
			State.Context.Stay = stay
			State.Task1 = task
			local ended, result = run(task.Name, function()
				return task.FN(State.Context)
			end, 3000)
			return ended and result, #moved_to > 0
		end
		Errands.Go()
		local _, first = visit(ants, 1000)
		local _, second = visit(ants, 1000)
		Errands.Passed()
		Errands.Home()
		local _, home = visit(ants, 1000)
		Errands.Go()
		local _, next_trip = visit(ants, 1000)
		if not first or second or home or not next_trip then
			report("ant limit", `first {first}, again {second}, at home {home}, next trip {next_trip}`)
		end

		cache.Quests.Completed = { "Robo1" }
		local rbc_api = import("@s/plus/rbc")
		rbc_api.Reset()
		local prompt_gui = import("@s/services").LocalPlayer.PlayerGui.ScreenGui
		rawset(prompt_gui:FindFirstChild("RoboBearPrompt"), "Visible", false)
		rawset(prompt_gui:FindFirstChild("RewardsPopUp"), "Visible", false)
		Config.State.rbc_enabled, Config.State.rbc_buy_pass = true, false
		local count = 0
		Config.State.rbc_daily = 1
		local _, waits = visit(rbc, 1000, true)
		local _, starts = visit(rbc, 1000)
		if waits or not starts then
			report("rbc limit", `while staying {waits}, on a trip {starts}`)
		end
		-- a challenge that began counts, the next one of the day is not started
		local active_was, running_was = rbc_api.Active, rbc_api.Running
		rbc_api.Reset()
		rbc_api.Active = constant({ Round = 1, RoundState = "Complete" })
		rbc_api.Running = constant(false)
		visit(rbc, 1000)
		visit(rbc, 1000)
		rbc_api.Active = constant(nil)
		rbc_api.Reset()
		local _, again = visit(rbc, 1000)
		Config.State.rbc_daily = 2
		local _, more = visit(rbc, 1000)
		if again or not more then
			report("rbc limit", `after one of one {again}, after one of two {more}`)
		end
		-- a menu nobody answers stops the farming for a moment, not for good
		rawset(prompt_gui:FindFirstChild("RoboBearPrompt"), "Visible", true)
		local at_first = visit(rbc, 1)
		local later = visit(rbc, 60)
		if at_first ~= false or later ~= true then
			report("rbc menu", `at first {at_first}, a minute later {later}`)
		end
		rawset(prompt_gui:FindFirstChild("RoboBearPrompt"), "Visible", false)
		rbc_api.Active, rbc_api.Running = active_was, running_was
		rbc_api.Reset()

		local counter = Daily("test")
		counter.Record()
		counter.Record()
		count = counter.Count()
		local now_was = clock
		clock += 86400
		if count ~= 2 or counter.Count() ~= 0 then
			report("daily", `{count} today, {counter.Count()} tomorrow`)
		end
		clock = now_was
		table.clear(Config.State)
		for id, value in state_was do
			Config.State[id] = value
		end
		remotes.Button, cache.Quests.Completed = button_was, quests_was
		State.Console.Status = console_status
		cache.Eggs.AntPass, cache.Eggs.RoboPass = nil, nil
		table.clear(State.Context)
	end

	-- Boost Mode: a whole boost against a made up server that uses items up and starts their buffs
	local Mode, BoostCore = import("@s/plus/boost_mode"), import("@s/plus/boost_core")
	local Field = import("@s/movement/field")
	local pepper
	for _, zone in Field.FieldSearch do
		pepper = if zone.name == "Pepper Patch" then zone else pepper
	end
	local all_zones = table.clone(Field.FieldSearch)
	table.clear(Field.FieldSearch)
	table.insert(Field.FieldSearch, pepper)
	local tiles_before, event_before = table.clone(buff_tiles), import("@s/remotes").Event
	local order, broken, refused, notes, lucky = {}, nil, 0, {}, 3
	local notify_before = State.Notify
	State.Notify = function(title, text)
		table.insert(notes, `{title}: {text}`)
	end
	local function boost_tile(name, seconds, stacks)
		buff_tiles[name] = { TimerStart = clock, TimerDur = seconds, Combo = stacks, Obj = make("tile") }
	end
	import("@s/remotes").Event = setmetatable({}, {
		__index = function(_, name)
			return function(data)
				if name == "PlayerActivesCommand" and data.Name == broken then
					refused += 1
					return
				elseif name ~= "PlayerActivesCommand" then
					return
				end
				local item = data.Name
				local egg = Mode.Items[item]
				if not egg then
					return
				end
				table.insert(order, item)
				cache.Eggs[egg] -= 1
				cache.PlayerActiveTimes[item] = clock
				local tile = buff_tiles["Pepper Patch Boost"]
				local stacks = if tile and tile.TimerStart + 900 > clock then tile.Combo else 0
				if item == "Glitter" then
					boost_tile("Pepper Patch Boost", 900, math.min(stacks + 1, 4))
				elseif BoostCore.Dice[item] then
					lucky -= 1
					if lucky == 0 then
						boost_tile("Pepper Patch Boost", 900, math.min(stacks + BoostCore.Dice[item].Stacks, 4))
					end
				elseif BoostCore.Seconds[item] then
					boost_tile(item, BoostCore.Seconds[item])
				end
			end
		end,
	})
	local function boost(level, count, dice_until_hit)
		table.clear(order)
		table.clear(notes)
		table.clear(buff_tiles)
		table.clear(cache.PlayerActiveTimes)
		boost_tile("Precision", 1e6, 10)
		lucky = dice_until_hit
		for _, egg in Mode.Items do
			cache.Eggs[egg] = count
		end
		Config.State.field, Config.State.autofarm, Config.State.boost_length = "Pepper Patch", true, 15
		Config.State.boost_dice_most = 5
		Config.State.boost_dice = { ["Field Dice"] = true, ["Smooth Dice"] = true, ["Loaded Dice"] = true }
		Field.Set("Pepper Patch", true, true)
		State.SprinklersField = "Pepper Patch"
		clock += 5000
		local ok, text = Mode.Start(level)
		return ok, text
	end
	local function boost_to_the_end()
		for _ = 1, 4000 do
			if not Mode.Current() then
				return
			end
			clock += 0.5
			-- the last items work until the end, so nothing may expire on its own here
			for name, tile in table.clone(buff_tiles) do
				if tile.TimerStart + tile.TimerDur < clock then
					buff_tiles[name] = nil
				end
			end
			local seconds = clock % 110
			if seconds >= 65 and not buff_tiles["Scorching Star Aura"] then
				boost_tile("Scorching Star Aura", 45, 50)
			end
			run("boost_mode step", Mode.Step, 5)
			run("boost_mode lines", function()
				for _, line in Mode.Lines("Max") do
					assert(type(line) == "string")
				end
			end, 5)
			if clock % 40 < 0.6 then
				State.Task1 = find_task("boost_mode")
				run("boost_mode", function()
					local result = find_task("boost_mode").FN(State.Context)
					assert(result == "farm" or result == false or not Mode.Current(), "the boost lets other tasks run")
				end, 6000)
			end
		end
		report("boost_mode", "the boost never ends")
	end
	local function counts()
		local result = {}
		for _, item in order do
			result[item] = (result[item] or 0) + 1
		end
		return result
	end

	local before_boost = table.clone(Config.State)
	cache.Abilities["Star Saw"] = {}
	run("boost question", function()
		assert(#Mode.Question("Max") > 20)
	end, 5)
	local ok, text = boost("Max", 60, 3)
	if not ok or not State.Boosting or not State.ConvertNow then
		report("boost_mode", `did not start: {text}`)
	end
	boost_to_the_end()
	local used = counts()
	--the Star Saw starts with the boost, it does not wait for the drink
	local first = if order[5] == "Stinger" then order[6] else order[5]
	if order[1] ~= "Glitter" or order[2] ~= "Loaded Dice" or first ~= "Super Smoothie" then
		report("boost_mode", `wrong order: {table.concat(order, ", ", 1, math.min(#order, 8))}`)
	end
	if
		used["Super Smoothie"] ~= 1
		or used["Loaded Dice"] ~= 3
		or used.Glitter ~= 1
		or used["Purple Potion"]
		or used.Oil
	then
		report("boost_mode", `used {used["Super Smoothie"]} drinks and {used["Loaded Dice"]} dice`)
	end
	--60 are there and 50 are kept
	if used.Stinger ~= 10 then
		report("boost_mode", `used {used.Stinger} stingers although 50 of 60 are kept`)
	end
	if State.Boosting or State.ConvertNow or Manager.EnabledTasks.boost_mode then
		report("boost_mode", "something is left on after the boost")
	end
	if not (notes[#notes] or ""):find("Max boost is over", 1, true) then
		report("boost_mode", `no report at the end: {table.concat(notes, " | ")}`)
	end
	for id in import("@s/plus/constants/session_options") do
		if Config.State[id] ~= before_boost[id] then
			report("boost_mode", `the boost changed {id}`)
		end
	end

	-- no luck with the dice: it stops at the limit and drinks anyway
	boost("Medium", 60, 1000)
	boost_to_the_end()
	used = counts()
	if (used["Smooth Dice"] or 0) + (used["Field Dice"] or 0) ~= 5 or used["Purple Potion"] ~= 1 or used.Glue then
		report("boost_mode", `Medium without luck: {table.concat(order, ", ")}`)
	end

	-- a drink the game refuses is tried three times
	broken = "Red Extract"
	boost("Easy", 60, 1)
	boost_to_the_end()
	if counts()["Red Extract"] or counts().Glitter or not (notes[#notes] or ""):find("Easy boost is over", 1, true) then
		report("boost_mode", `Easy with a drink that does not work: {table.concat(notes, " | ")}`)
	end
	if refused ~= 3 then
		report("boost_mode", `a drink that does not work was tried {refused} times`)
	end
	broken = nil

	-- the drink is missing, or all of it is kept
	cache.Eggs.SuperSmoothie, cache.Eggs.PurplePotion = 2, 1
	Config.Values.boost_keep_supersmoothie = 2
	ok, text = Mode.Start("Max")
	if ok or not text:find("Medium works", 1, true) then
		report("boost_mode", `Max without a drink says {text}`)
	end
	Config.Values.boost_keep_supersmoothie = 0

	-- stop works at once
	boost("Max", 60, 1)
	run("boost_mode step", Mode.Step, 5)
	Mode.Stop()
	if Mode.Current() or State.Boosting or State.ConvertNow then
		report("boost_mode", "Stop did not stop it")
	end
	if find_task("boost_mode").FN(State.Context) ~= true then
		report("boost_mode", "the task holds the field without a boost")
	end
	State.Notify = notify_before
	import("@s/remotes").Event = event_before
	table.clear(buff_tiles)
	for name, tile in tiles_before do
		buff_tiles[name] = tile
	end
	table.clear(Field.FieldSearch)
	table.move(all_zones, 1, #all_zones, 1, Field.FieldSearch)
	Field.Set("Rose Field", true, true)
	table.clear(sent)

	-- Stick Bug: joins a challenge, stays out of his reach, follows him, breaks a totem, and starts the free one
	local Stick = import("@s/plus/stick_bug")
	do
		local FieldApi = import("@s/movement/field")
		local lines, console_event = {}, State.Console.Event
		State.Console.Event = function(kind, text)
			table.insert(lines, `{kind}: {text}`)
		end
		local function heard(what)
			for _, line in lines do
				if line:find(what, 1, true) then
					return true
				end
			end
			return false
		end
		local place_of = {}
		local zones_before = table.clone(FieldApi.FieldSearch)
		table.clear(FieldApi.FieldSearch)
		for i, name in { "Rose Field", "Clover Field", "Pepper Patch" } do
			local x = i * 1000
			place_of[name] = vector3(x, 3, 0)
			table.insert(
				FieldApi.FieldSearch,
				{ name = name, min = vector3(x - 40, -50, -40), max = vector3(x + 40, 50, 40), height = 3 }
			)
		end
		local stood = State.Root.Position
		local function stand(pos)
			rawset(State.Root, "Position", pos)
		end
		local function stick_monster(name, pos)
			local model, root = make(name), make(`{name} root`)
			rawset(model, "Name", name)
			rawset(model, "Parent", world)
			rawset(root, "Position", pos)
			rawset(root, "Parent", model)
			rawset(model, "HumanoidRootPart", root)
			Items.StickBug[model] = true
			return model, root
		end
		local moved = 0
		local move_before = rawget(State.Humanoid, "Move")
		rawset(State.Humanoid, "Move", function()
			moved += 1
		end)

		Config.State.stick_bug, Config.State.stick_start, Config.State.stick_deaths = true, false, 2
		Config.State.stick_totems, Config.State.stick_convert = true, false
		--without the dodging it runs from him, as it was before
		Config.State.dodge_attacks = false
		for _, id in { "rbc_enabled" } do
			Config.State[id] = false
		end
		if run_task("stick_bug") ~= true then
			report("stick_bug", "it does something without a challenge")
		end
		local function challenge_step()
			table.clear(State.Context)
			clock += 1
			State.Task1 = find_task("stick_bug")
			return select(
				2,
				run("stick_bug", function()
					return find_task("stick_bug").FN(State.Context)
				end, 6000)
			)
		end
		Stick.OnEvent({ Action = "Start", TimeLeft = 600, Score = 0, Target = "Clover Field" })
		stand(place_of["Clover Field"])
		local result = challenge_step()
		if
			result ~= "farm"
			or State.FieldName ~= "Clover Field"
			or not State.Context.SkipConvert
			or not heard("Joining")
		then
			report("stick_bug", `joining gave {result} in {State.FieldName}`)
		end
		local bug, bug_root = stick_monster("Stick Bug (Lvl 3)", place_of["Clover Field"] + vector3(8, 0, 0))
		result = challenge_step()
		if result ~= false or moved == 0 then
			report("stick_bug", "it stays in his reach")
		end
		rawset(bug_root, "Position", place_of["Clover Field"] + vector3(35, 0, 0))
		result = challenge_step()
		if result ~= "farm" or not State.Context.Avoid or State.Context.Avoid[bug_root] ~= 21 then
			report("stick_bug", "the farming does not know where he is")
		end
		-- with it, it looks around and goes on farming
		Config.State.dodge_attacks = true
		rawset(bug_root, "Position", place_of["Clover Field"] + vector3(8, 0, 0))
		moved = 0
		result = challenge_step()
		if result ~= "farm" or not State.Context.Dodge or State.Context.Avoid or moved > 0 then
			report("stick_bug", "it does not dodge him")
		end
		-- he hops on
		State.Task1 = find_task("stick_bug")
		Stick.OnEvent({ Action = "UpdateTarget", Target = "Rose Field", Level = 6 })
		if not State.Context.Cancelled then
			report("stick_bug", "the way to the old field goes on")
		end
		rawset(bug_root, "Position", place_of["Rose Field"])
		challenge_step()
		if State.FieldName ~= "Rose Field" then
			report("stick_bug", `he is in Rose Field, the player goes to {State.FieldName}`)
		end
		-- a totem next door
		local totem = make("Defense Totem")
		rawset(totem, "Name", "Defense Totem")
		rawset(totem, "Position", place_of["Clover Field"])
		local world_children = rawget(world, "GetChildren")
		rawset(world, "GetChildren", function()
			return { totem }
		end)
		clock += 5
		stand(place_of["Clover Field"] + vector3(5, 0, 5))
		challenge_step()
		if
			State.FieldName ~= "Clover Field"
			or State.Context.Range ~= 22
			or not heard("Defense Totem in Clover Field")
		then
			report("stick_bug", `a totem is next to it but it goes to {State.FieldName}`)
		end
		clock += 50
		challenge_step()
		if State.FieldName ~= "Rose Field" then
			report("stick_bug", "it never gives up on a totem")
		end
		rawset(world, "GetChildren", world_children)
		-- two deaths are enough
		for _ = 1, 2 do
			State.Character = make("Character")
			result = challenge_step()
		end
		if result ~= true or not heard("Died 2 times") then
			report("stick_bug", `after two deaths it gives {result}`)
		end
		Items.StickBug[bug] = nil
		Stick.OnEvent({ Action = "UpdateScore", Score = 1234567 })
		Stick.OnEvent({ Action = "Close" })
		challenge_step()
		if not heard("Stick Bug Challenge over: level 6, score 1.23M") then
			report("stick_bug", `no report: {table.concat(lines, " | ")}`)
		end

		-- the free entry: not before it is ready, not without a way up, and then the right answer
		local presses = 0
		local npc_button = import("@s/remotes").Button
		import("@s/remotes").Button = function(kind)
			presses += if kind == "NPCs" then 1 else 0
		end
		local npc = world.NPCs["Stick Bug"]
		rawset(npc, "Available", valued("Available", true))
		rawset(npc.Platform, "Position", vector3(5, 10, 5))
		rawset(npc.Platform, "Size", vector3(6, 1, 6))
		stand(vector3(5, 3, 5))
		Config.State.stick_bug, Config.State.stick_start = false, true
		cache.SystemTimes.StickBugFreeEntry = clock + 5000
		run_task("stick_start")
		if presses > 0 or heard("Could not get up") then
			report("stick_bug", "it goes for the free entry before it is ready")
		end
		cache.SystemTimes.StickBugFreeEntry = nil
		clock += 5000
		table.clear(State.Context)
		State.Context.Stay = true
		State.Task1 = find_task("stick_start")
		run("stick_start", function()
			return find_task("stick_start").FN(State.Context)
		end, 400)
		if presses > 0 or heard("Could not get up") then
			report("stick_bug", "the free entry interrupts the farming")
		end
		run_task("stick_start")
		if presses > 0 or not heard("Could not get up") then
			report("stick_bug", "it talks to him from the ground")
		end
		stand(vector3(5, 12, 5))
		clock += 5000
		run_task("stick_start")
		if presses ~= 1 then
			report("stick_bug", `it pressed the button of the NPC {presses} times`)
		end
		import("@s/remotes").Button = npc_button
		State.Console.Event = console_event
		rawset(State.Humanoid, "Move", move_before)
		stand(stood)
		table.clear(FieldApi.FieldSearch)
		table.move(zones_before, 1, #zones_before, 1, FieldApi.FieldSearch)
		FieldApi.Set("Rose Field", true, true)
		table.clear(sent)
	end

	-- quests that count lobs, falling lights, tokens and anomalies: collected although the switches are off
	do
		local Wants, Quests = import("@s/plus/quest_wants"), import("@s/features/quests")
		local remotes = import("@s/plus/remotes")
		local data_was, progress_was, active_was = remotes.QuestData, remotes.QuestProgress, cache.Quests.Active
		local state_was = table.clone(Config.State)
		for _, id in
			{ "quest_enabled", "quest_xmas", "quest_all_npcs", "quest_anywhere", "anomaly_farm", "quest_pollen" }
		do
			Config.State[id] = true
		end
		for _, id in { "lobs", "showers", "honey_tokens", "coconuts" } do
			Config.State[id] = false
		end
		local function quest(tasks)
			for _, entry in tasks do
				entry.Description = entry.Description or entry.Type
			end
			rawset(remotes, "QuestData", { Q = { Name = "Q", NPC = "Stick Bug", Theme = "Xmas", Tasks = tasks } })
			rawset(remotes, "QuestProgress", function()
				local result = {}
				for i in tasks do
					result[i] = { 0, 0, 100 }
				end
				return result
			end)
			cache.Quests.Active = { { Name = "Q" } }
			clock += 5
			run("quest wants", function()
				Quests.Reset()
				read_quests()
			end, 60)
		end
		quest({
			{ Type = "Collect Tokens", Tags = { "Red Bomb Lob", "Red Bomb+ Lob" } },
			{ Type = "Collect Tokens", Tag = "Honey" },
			{ Type = "Catch Falling Beesmas Lights" },
			{ Type = "Have Total", Tag = { "RuneAnomalies", "SunflowerBeamsLevelUps" } },
			{ Type = "Collect Tokens", Tag = "In Rose Field", Amount = 100 },
			{ Type = "Earn Badges" },
		})
		local now = Wants.Now
		if not Wants.Lob("Red Bomb+") or Wants.Lob("Inspire") or not now.Honey or not now.Showers then
			report("quest wants", "lobs, honey tokens or lights are left out")
		end
		if not now.Anomalies["Sunflower Field"] or now.Anomalies["Rose Field"] then
			report("quest wants", "the anomaly of the quest is not farmed")
		end
		if #Quests.State.Left ~= 1 or #Quests.State.List ~= 1 or Quests.State.List[1].Field ~= "Rose Field" then
			report("quest wants", `{#Quests.State.Left} are left for the player, {#Quests.State.List} are farmed`)
		end
		quest({ { Type = "Collect Tokens", Tag = "Lob" }, { Type = "Collect Tokens", Tag = "Rage" } })
		if not Wants.Lob("Inspire") or now.Honey or not Items.TaskPrioTokens.Rage then
			report("quest wants", "the wants of the last quest stay, or the new ones are missing")
		end
		for id, value in state_was do
			Config.State[id] = value
		end
		rawset(remotes, "QuestData", data_was)
		rawset(remotes, "QuestProgress", progress_was)
		cache.Quests.Active = active_was
		clock += 5
		run("quest wants", function()
			read_quests()
			Quests.Reset()
		end, 60)
		if Wants.AnyLob() or Items.TaskPrioTokens.Rage then
			report("quest wants", "they stay when quests are off")
		end
	end

	-- With a Present in the bag everybody asks for that first. The quest is still found, and the Present is given to
	-- those who did not get one.
	do
		local remotes, base = import("@s/plus/remotes"), import("@s/remotes")
		local dialog = import("@s/features/dialog")
		local was = { base.NPCData, base.GetNextEventPhase, base.ResolveOverrideEvent, base.Button, base.StatTools }
		local state_was, eggs_was = table.clone(Config.State), cache.Eggs.Present
		local stood = State.Root.Position
		local given = {}
		local function npc(name, x)
			local model = make(name)
			rawset(model, "Name", name)
			rawset(model.Platform, "Position", vector3(stood.X + x, stood.Y, stood.Z))
			local options = {
				Type = "Options",
				StartReqs = "has one",
				Options = {
					{ Text = `Give Present to {name}.`, Requirements = name },
					{ Text = `Talk to {name}.` },
				},
			}
			return {
				Name = name,
				DisplayName = name,
				Model = model,
				Events = {},
				OverrideEvents = { options, { Type = "Single Quest", Quest = `{name}'s quest` } },
			}
		end
		local people = { ["Panda Bear"] = npc("Panda Bear", 3), ["Honey Bee"] = npc("Honey Bee", 5) }
		local stat_tools = setmetatable({
			CheckReqs = function(_, reqs)
				return reqs == "has one" and (cache.Eggs.Present or 0) > 0 or people[reqs] ~= nil and not given[reqs]
			end,
		}, { __index = base.StatTools })
		local pressed, wanted = {}, nil
		base.NPCData = people
		base.GetNextEventPhase = constant(nil)
		base.ResolveOverrideEvent = function(name, skip)
			for _, event in people[name] and people[name].OverrideEvents or {} do
				if event ~= skip and (event.Type ~= "Options" or stat_tools.CheckReqs(nil, event.StartReqs)) then
					return event, if event.Type == "Options" then "Start" else "Finish"
				end
			end
			return nil
		end
		base.StatTools = stat_tools
		base.Button = function(_, text, _, model)
			if not text then
				table.insert(pressed, model.Name)
				rawset(dialog.Gui, "Visible", true)
			end
			return nil
		end
		local want_was = dialog.Want
		dialog.Want = function(name, choose)
			wanted = { name, choose({ `Give Present to {name}.`, `Talk to {name}.`, "Return to your hive." }) }
		end
		cache.Eggs.Present = 2
		State.Bees = 50
		Config.State.quest_claim, Config.State.quest_give_stickers = { ["Honey Bee"] = true }, true
		Config.State.presents_give, Config.State.presents_keep = true, 0
		clock += 5000
		rawset(dialog.Gui, "Visible", false)
		run_task("claim_quests")
		if pressed[1] ~= "Honey Bee" then
			report("claim_quests", `with a Present in the bag it talks to {tostring(pressed[1])}`)
		end
		table.clear(pressed)
		for i = 1, 3 do
			wanted = nil
			clock += 20
			rawset(dialog.Gui, "Visible", false)
			run_task("presents")
			if wanted then
				if wanted[2] ~= 1 then
					report("presents", `it presses button {wanted[2]}`)
				end
				given[wanted[1]] = true
				cache.Eggs.Present -= 1
			end
		end
		if table.concat(pressed, ",") ~= "Panda Bear,Honey Bee" or cache.Eggs.Present ~= 0 then
			report("presents", `{table.concat(pressed, ",")} got one, {cache.Eggs.Present} are left`)
		end
		rawset(dialog.Gui, "Visible", false)
		dialog.Want = want_was
		base.NPCData, base.GetNextEventPhase, base.ResolveOverrideEvent, base.Button, base.StatTools =
			table.unpack(was, 1, 5)
		for id, value in state_was do
			Config.State[id] = value
		end
		cache.Eggs.Present = eggs_was
	end

	-- Instant Convert: a Micro-Converter in the field, then the hive when it did nothing, and the ticket machine
	do
		local convert
		for _, entry in Manager.Fallback do
			convert = if entry.Name == "convert" then entry else convert
		end
		local pollen = import("@s/services").LocalPlayer.CoreStats.Pollen
		local pollen_was, toys_api = pollen.Value, import("@s/features/toys")
		local do_toy, cooldown_of = toys_api.DoToy, toys_api.GetCooldown
		local micros, machine, works = 0, nil, true
		local event_was = import("@s/remotes").Event
		import("@s/remotes").Event = setmetatable({}, {
			__index = function(_, name)
				return function(data)
					if name == "PlayerActivesCommand" and data.Name == "Micro-Converter" then
						micros += 1
						if works then
							rawset(pollen, "Value", 0)
						end
					end
				end
			end,
		})
		toys_api.GetCooldown = constant(0)
		toys_api.DoToy = function(name)
			machine = name
			rawset(pollen, "Value", 0)
			return true
		end
		local kept = {}
		for id, value in
			{
				convert_honey = true,
				convert_balloon = false,
				convert_instant = true,
				convert_honey_at = 100,
				convert_wait = false,
				convert_field = false,
				convert_after_boost = false,
				convert_snowflake = false,
				convert_coconut_use = false,
				convert_reset = false,
				convert_micro_keep = 1,
				convert_ticket_keep = 100,
				convert_allowed_instants = { ["Micro Converter"] = true, ["Ticket Converters"] = true },
			}
		do
			kept[id] = Config.State[id]
			Config.State[id] = value
		end
		table.clear(buff_tiles)
		table.clear(cache.PlayerActiveTimes)
		local field_was = State.FieldName
		State.FieldName = FieldApi.Find(State.Root.Position)
		rawset(import("@s/services").LocalPlayer.Honeycomb.Value.Phase, "Value", "Idle")
		local function look_at_bag(amount, seconds)
			rawset(pollen, "Value", amount)
			clock += seconds
			table.clear(State.Context)
			State.Task2 = convert
			return select(
				2,
				run("instant convert", function()
					return convert.FN(State.Context)
				end, 400)
			)
		end
		local function full_bag()
			return look_at_bag(1e6, 60)
		end
		cache.Eggs["Micro-Converter"], cache.Eggs.Ticket = 3, 0
		for i = 1, 3 do
			local result = full_bag()
			if micros ~= i or result ~= true or pollen.Value ~= 0 then
				report("instant convert", `used {micros} Micro-Converters for {i} bags and gave {result}`)
			end
			look_at_bag(0, 1)
		end
		works = false
		full_bag()
		look_at_bag(1e6, 8)
		full_bag()
		if micros ~= 4 then
			report("instant convert", `one that does nothing was used {micros - 3} times`)
		end
		--100 are kept
		cache.Eggs.Ticket = 161
		local result = full_bag()
		if machine ~= "Instant Converter" or result ~= false then
			report("instant convert", `with 161 tickets it went to {machine}`)
		end
		machine = nil
		cache.Eggs.Ticket = 100
		full_bag()
		if machine then
			report("instant convert", "it spends tickets that are kept")
		end
		--only for boosts
		kept.convert_ticket_boost = Config.State.convert_ticket_boost
		Config.State.convert_ticket_boost = true
		cache.Eggs.Ticket = 161
		full_bag()
		if machine then
			report("instant convert", "it spends tickets outside of a boost")
		end
		State.Boosting, State.BoostMicros = "Medium", 0
		full_bag()
		State.Boosting, State.BoostMicros = nil, nil
		if machine ~= "Instant Converter" then
			report("instant convert", `in a boost it went to {machine}`)
		end
		for id, value in kept do
			Config.State[id] = value
		end
		State.FieldName = field_was
		toys_api.DoToy, toys_api.GetCooldown = do_toy, cooldown_of
		import("@s/remotes").Event = event_was
		rawset(pollen, "Value", pollen_was)
	end

	-- Robo Bear Challenge: its own materials, one Drive a round, and no Snowflakes, which do nothing there
	do
		local materials
		for _, entry in Manager.Fallback do
			materials = if entry.Name == "materials" then entry else materials
		end
		local event_was, state_was, eggs_was = import("@s/remotes").Event, table.clone(Config.State), cache.Eggs
		local taken = {}
		import("@s/remotes").Event = setmetatable({}, {
			__index = function(_, name)
				return function(data)
					if name == "PlayerActivesCommand" then
						table.insert(taken, data.Name)
					end
				end
			end,
		})
		for id in Config.Defaults do
			if id:find("materials", 1, true) then
				Config.State[id] = Config.Defaults[id]
			end
		end
		for _, id in
			{
				"materials",
				"materials_oil",
				"materials_oil_after_interval",
				"materials_snowflake",
				"materials_snowflake_after_interval",
				"rbc_materials_reddrive",
				"rbc_materials_glue",
				"rbc_materials_glue_after_interval",
			}
		do
			Config.State[id] = true
		end
		Config.State.rbc_materials_min = 10
		cache.Eggs = { RedDrive = 6, BlueDrive = 9, Glue = 5, Oil = 5, Snowflake = 5 }
		local function farm(round, seconds)
			clock += seconds
			table.clear(taken)
			table.clear(State.Context)
			table.clear(cache.PlayerActiveTimes)
			State.Context.RoundRBC = round
			State.Task2 = materials
			run("rbc materials", function()
				return materials.FN(State.Context)
			end, 100)
			table.sort(taken)
			return table.concat(taken, " ")
		end
		local function expect(text, answer, why)
			if answer ~= text then
				report("rbc materials", `{why}: used "{answer}" instead of "{text}"`)
			end
		end
		table.clear(buff_tiles)
		expect("Oil Snowflake", farm(nil, 900), "without a challenge")
		expect("Oil", farm(12, 900), "in a round, with the switch off")
		Config.State.rbc_materials = true
		expect("Oil", farm(9, 900), "before the first round for them")
		expect("Glue Red Drive", farm(12, 900), "in a round")
		cache.Eggs.RedDrive = 9
		expect("Glue", farm(12, 20), "one Drive a round")
		expect("Glue Red Drive", farm(13, 20), "the next round")
		expect("Glue Red Drive", farm(13, 900), "the same round of the next challenge")
		buff_tiles["Red Drive"] = { TimerStart = clock, TimerDur = 5000, Combo = 1, Obj = make("tile") }
		expect("Glue", farm(14, 20), "while it is active")
		table.clear(buff_tiles)
		cache.Eggs.RedDrive = 5
		expect("Glue", farm(15, 20), "with only those that are kept")

		-- their windows open, and close with a second click
		for _, name in { "rbc_beepriority_open", "rbc_upgrades_open", "rbc_materials_open" } do
			for click = 1, 3 do
				local ended = run(`rbc window {name}`, function()
					Config.RunAction(name)
				end, 60)
				if not ended then
					report("rbc window", `{name} did not finish at click {click}`)
				end
			end
		end

		table.clear(Config.State)
		for id, value in state_was do
			Config.State[id] = value
		end
		cache.Eggs = eggs_was
		import("@s/remotes").Event = event_was
		table.clear(State.Context)
	end

	-- turning something on starts a trip, loading a config where it is on does not
	do
		local Errands = import("@s/plus/errands")
		local before = Config.State.toys_enabled
		Config.State.errands_stay, Config.State.errands_quests = 15, 5
		for _, silent in { true, false } do
			Errands.Go()
			Errands.Passed()
			Errands.Home()
			Config.State.toys_enabled = false
			Config.Set("toys_enabled", true, silent)
			local home = Errands.Describe():find("Next trip in", 1, true) ~= nil
			if home ~= silent then
				report("errands", `silent {silent}: "{Errands.Describe()}"`)
			end
		end
		Config.State.toys_enabled = before
	end

	-- a dispenser the game does not accept: told once, and left alone for a while
	do
		local toys_api, remotes = import("@s/features/toys"), import("@s/remotes")
		local button_was, move_was = remotes.Button, import("@s/movement").Move
		local presses_done = 0
		remotes.Button = function(_, text)
			if text then
				return "Needs 5 Bee Types", nil
			end
			presses_done += 1
			return nil
		end
		import("@s/movement").Move = constant(true)
		local warnings_before = State.Console.Warn
		local warned = {}
		State.Console.Warn = function(...)
			table.insert(warned, table.concat({ ... }, " "))
		end
		local kept = {}
		for _, id in { "toys_enabled", "dispenser_treat" } do
			kept[id] = { Config.State[id], Config.Values[id] }
		end
		for id, value in Config.Defaults do
			if type(value) == "boolean" and (id:find("^dispenser_") or id:find("^memorymatch_")) then
				kept[id] = { Config.State[id], Config.Values[id] }
				Config.State[id], Config.Values[id] = id == "dispenser_treat", id == "dispenser_treat"
			end
		end
		local toy = world.Toys["Treat Dispenser"]
		run("toy", function()
			local done = toys_api.DoToy("Treat Dispenser", { Instance = toy, Position = vector3(0, 0, 0) })
			if done ~= false then
				report("toys", "a toy that did not work counts as done")
			end
		end, 400)
		if
			presses_done ~= 1
			or not (warned[1] or ""):find('Treat Dispenser does not work now: "Needs 5 Bee Types"', 1, true)
		then
			report("toys", `{presses_done} presses, {table.concat(warned, " | ")}`)
		end
		for id, value in kept do
			Config.State[id], Config.Values[id] = value[1], value[2]
		end
		remotes.Button, import("@s/movement").Move = button_was, move_was
		State.Console.Warn = warnings_before
	end

	-- Combo Maker: builds what was picked, inside the limits, and the automatic one skips combos of other colors
	local Combos = import("@s/plus/beesmas/combos")
	local combos_before = table.clone(Combos)
	local swapped, told = {}, {}
	local function combo_plan(name, swaps, missing)
		local plan = { Name = name, Swaps = {}, Slots = {}, Missing = missing or {}, LowLevel = 0 }
		for i = 1, swaps do
			plan.Swaps[i] = { FromX = i, FromY = 1, ToX = i, ToY = 2, Bee = name }
		end
		return plan
	end
	local plans = {
		combo_plan("Blue One", 1),
		combo_plan("Red One", 2),
		combo_plan("Big", 9),
		combo_plan("Lost", 1, { "Rage Bee" }),
	}
	Combos.Swappers = constant(10)
	Combos.CanFinish = constant(true)
	Combos.Score = function(name)
		return if name == "Red One" then 0.05 else 0
	end
	Combos.Summarize = function()
		return { Total = 9, Known = 4, Active = { "Old" }, Plans = plans, Suggested = plans }
	end
	Combos.Swap = function(swap)
		table.insert(swapped, swap.Bee)
		return true
	end
	State.Notify = function(_, text)
		table.insert(told, text)
	end
	Config.State.combo_auto, Config.State.combo_allowed, Config.State.combo_good_only = false, {}, true
	Config.State.combo_keep_swappers, Config.State.combo_max_swaps, Config.State.combo_runes = 2, 15, false
	stand(import("@s/services").LocalPlayer.SpawnPos.Value.Position)
	local function build(name)
		table.clear(swapped)
		table.clear(told)
		Config.Values.combo_pick = name
		Config.RunAction("combo_build")
		run_task("auto_combo")
		return table.concat(swapped, " "), told[1] or ""
	end
	local done, text = build("Red One")
	if done ~= "Red One Red One" then
		report("combo_maker", `picked Red One, swapped {done}, {text}`)
	end
	done, text = build("Best Suggestion")
	if done ~= "Red One Red One" then
		report("combo_maker", `the best one for a red hive swapped {done}, {text}`)
	end
	for name, why in { Big = "allow 8", Lost = "needs Rage Bee", Old = "active already", Gone = "does not fit" } do
		done, text = build(name)
		if done ~= "" or not text:find(why, 1, true) then
			report("combo_maker", `{name}: swapped "{done}" and said "{text}"`)
		end
	end
	if Manager.EnabledTasks.auto_combo then
		report("combo_maker", "a failed build is tried again without being asked")
	end
	-- the switch builds what helps, and with the other switch off anything
	Config.State.combo_auto, Config.State.combo_allowed = true, { ["Blue One"] = true }
	table.clear(swapped)
	run_task("auto_combo")
	if #swapped > 0 then
		report("combo_maker", "it builds a combo that does not help this hive")
	end
	Config.State.combo_good_only = false
	run_task("auto_combo")
	if table.concat(swapped, " ") ~= "Blue One" then
		report("combo_maker", `without the switch it swapped "{table.concat(swapped, " ")}"`)
	end
	Config.State.combo_auto = false

	-- the Hive Maker: what happens when the game answers in another way than now. Nothing may be used then, and the
	-- settings of the player have to come back
	do
		local AutoJelly = import("@s/plus/auto_jelly")
		local tools, remotes = game.ReplicatedStorage.AutoJellyTools, import("@s/remotes")
		local event_was, sends = remotes.Event, {}
		local stops, known, left = "Always", true, 90
		for name, fn in
			{
				JoinBeeTypes = function(types)
					return table.concat(types, ",")
				end,
				IsValidBeeTypesValue = function()
					return known
				end,
				GetSettings = function(data)
					local types = tostring(data.Settings.RollToBeeType):split(",")
					return { BeeTypes = types, Rarities = {}, Gifted = data.Settings.RollToGifted, Mutation = false }
				end,
				GetTargetableRarity = constant("Legendary"),
				StopsFor = function(_, _, rarity)
					return if rarity == "Mythic" then "Always" else stops
				end,
			}
		do
			rawset(tools, name, fn)
		end
		remotes.Event = setmetatable({}, {
			__index = function(_, name)
				return function(...)
					table.insert(sends, { name, ... })
					if name == "ConstructHiveCellFromEgg" then
						if left == "error" then
							error("the event is gone")
						elseif left == "silent" then
							coroutine.yield()
						end
						hive.x1.y1.Type = "Lion"
						return left, left ~= nil, { x1 = { y1 = { Type = "Lion" } } }, {}, {}
					end
					return nil
				end
			end,
		})
		--here a new thread runs at once, like in the game
		local spawn_was = env.task.spawn
		env.task.spawn = function(fn)
			assert(coroutine.resume(coroutine.create(fn)))
		end
		local hive_was = hive.x1.y1.Type
		cache.Settings.RollToGifted, cache.Settings.RollToBeeType = true, nil
		cache.Eggs.RoyalJelly = 100
		local function roll(types)
			table.clear(sends)
			local _, result = run("auto_jelly", function()
				return AutoJelly.Roll(1, 1, types, 50, constant(false))
			end, 4000)
			local used, last = false, {}
			for _, send in sends do
				used = used or send[1] == "ConstructHiveCellFromEgg"
				if send[1] == "PlayerSettingsEvent" then
					last[send[2]] = send[3]
				end
			end
			if last.RollToGifted ~= true or last.RollToBeeType ~= false or cache.Settings.RollToGifted ~= true then
				report("auto_jelly", "the settings of the player did not come back")
			end
			return result, used
		end
		local result, used = roll({ "Lion", "Baby" })
		if not used or result.Type ~= "Lion" or result.Used ~= 10 then
			report("auto_jelly", `ten jellies for a Lion Bee: {result.Type} for {result.Used}, {result.Reason}`)
		end
		stops = nil
		result, used = roll({ "Lion" })
		if used or not (result.Reason or ""):find("would not stop at a Lion Bee", 1, true) then
			report("auto_jelly", `a jelly was used although it would not stop: {result.Reason}`)
		end
		stops, known = "Always", false
		result, used = roll({ "Lion" })
		if used or not result.Reason then
			report("auto_jelly", "a jelly was used for a bee the game does not know")
		end
		known, left = true, nil
		result = roll({ "Lion" })
		if result.Type or not (result.Reason or ""):find("refused", 1, true) then
			report("auto_jelly", `refused, but it says {result.Type}`)
		end
		left = "error"
		result = roll({ "Lion" })
		if result.Type or not (result.Reason or ""):find("the event is gone", 1, true) then
			report("auto_jelly", `an error of the game: {result.Reason}`)
		end
		left = "silent"
		result = roll({ "Lion" })
		if result.Type or not (result.Reason or ""):find("did not answer", 1, true) or not sends[10] then
			report("auto_jelly", `a server that never answers: {result.Reason}`)
		end
		-- the game was left in the middle of it
		left = 90
		env.writefile("atlas/_auto_jelly.json", "saved")
		local http = import("@s/services").HttpService
		local decode_was = rawget(http, "JSONDecode")
		rawset(http, "JSONDecode", function()
			return { Settings = { RollToMythic = true } }
		end)
		table.clear(sends)
		run("auto_jelly", function()
			if not AutoJelly.Restore() or cache.Settings.RollToMythic ~= true or cache.Settings.RollToGifted ~= false then
				report("auto_jelly", "settings from before the last stop did not come back")
			end
		end, 400)
		rawset(http, "JSONDecode", decode_was)
		hive.x1.y1.Type = hive_was
		cache.Honeycomb = hive
		table.clear(cache.Settings)
		remotes.Event, env.task.spawn = event_was, spawn_was
	end

	-- bees for a combo that lacks one: which bee goes, and that it waits while another combo can be built
	do
		local Maker, api = import("@s/plus/hive_maker"), import("@s/plus/remotes")
		local types_was = rawget(api, "BeeTypes")
		rawset(api, "BeeTypes", {
			Get = function(_, name)
				return { Rarity = if name == "Bomber" or name == "Hasty" then "Rare" else "Mythic", ColorType = "Red" }
			end,
			GetAllTypes = function()
				return {}
			end,
		})
		cache.Eggs.RoyalJelly = 1000
		local fast = combo_plan("Fast", 3, { "Hasty Bee" })
		fast.Slots = { { X = 3, Y = 4 }, { X = 3, Y = 5 } }
		local listed = { fast }
		local own = { Hasty = true }
		Combos.Summarize = function()
			return { Total = 9, Known = 4, Active = {}, Plans = listed, Suggested = listed }
		end
		Combos.Score = constant(0.05)
		Combos.IsGuide, Combos.Swappers = constant(false), constant(10)
		Combos.BusySlots = function()
			return { [304] = true }
		end
		Combos.BeesOf = function()
			return own
		end
		local changed
		Combos.PlanChanged = function(_, changes)
			changed = changes
			return combo_plan("Fast", 2)
		end
		Config.State.combo_allowed, Config.State.combo_keep_swappers, Config.State.combo_max_swaps = {}, 2, 15
		local function next_combo()
			changed = nil
			local _, change, waits = run("next_combo", function()
				return { Maker.NextCombo() }
			end, 400)
			return change[1], change[2], waits
		end
		local change, waits = next_combo()
		local step = change and change.Steps[1]
		--(3, 4) is in a combo that runs, so the other slot of the new one is the best
		if not step or step.X ~= 3 or step.Y ~= 5 or step.With[1] ~= "Hasty" or changed[305] ~= "Hasty" or waits then
			report("next_combo", `it would change {step and step.X}, {step and step.Y}`)
		end
		own.Bomber = true
		if next_combo() then
			report("next_combo", "a bee that the combo needs would be given up for it")
		end
		own.Bomber = nil
		Config.State.maker_keep_types = { Bomber = true }
		if next_combo() then
			report("next_combo", "a bee the player keeps would go")
		end
		Config.State.maker_keep_types = {}
		cache.Eggs.RoyalJelly = 205
		if next_combo() then
			report("next_combo", "five jellies are not enough to start")
		end
		cache.Eggs.RoyalJelly = 1000
		listed = { fast, combo_plan("Ready", 2) }
		change, waits = next_combo()
		if change or not waits then
			report("next_combo", "it does not wait for the combo that can be built")
		end
		listed[2] = combo_plan("Ready", 9)
		if not next_combo() then
			report("next_combo", "it waits for a combo with more swaps than allowed")
		end
		rawset(api, "BeeTypes", types_was)
		for name in Combos do
			Combos[name] = combos_before[name]
		end
		Combos.Swappers, Combos.CanFinish = constant(10), constant(true)
		Combos.Swap = function(swap)
			table.insert(swapped, swap.Bee)
			return true
		end
	end

	-- the whole hive: every swap once and in order, also when something else came in between
	local HiveLayout = import("@s/plus/hive_layout")
	local active = {}
	Combos.Active = function()
		return active
	end
	Combos.Summarize = function()
		return { Total = 9, Known = 4, Active = active, Plans = {}, Suggested = {} }
	end
	Combos.IsGuide = function(name)
		return name == "New"
	end
	local failed = {}
	Combos.GuideFailed = function(name)
		table.insert(failed, name)
	end
	local function layout_of(count, lost)
		local swaps = {}
		for i = 1, count do
			swaps[i] = { FromX = i, FromY = 1, ToX = i, ToY = 2, Bee = tostring(i) }
		end
		local parts = { { Name = "Old", Slots = {}, Worth = 1 }, { Name = "New", Slots = {}, Worth = 1 } }
		return { Combos = parts, Swaps = swaps, Worth = 2, Hive = {}, Lost = lost or {} }
	end
	local limit
	local function build_layout(layout, running)
		table.clear(swapped)
		table.clear(told)
		active = running
		Combos.MakeLayout = function(most)
			limit = most
			return layout
		end
		Config.State.layout_from, Config.State.layout_swaps = "My Bees", 7
		run("layout_find", function()
			Config.RunAction("layout_find")
		end, 60)
		Config.RunAction("layout_build")
		run_task("auto_combo")
		return table.concat(swapped, " "), told[1] or ""
	end
	done, text = build_layout(layout_of(4), { "Old", "New" })
	if done ~= "1 2 3 4" or limit ~= 7 or not text:find("All 2 combos", 1, true) or Manager.EnabledTasks.auto_combo then
		report("layout", `four swaps: did "{done}" with a limit of {limit} and said "{text}"`)
	end
	done, text = build_layout(layout_of(4), { "Old" })
	if done ~= "1 2 3 4" or not text:find("Not running: New", 1, true) or failed[1] ~= "New" then
		report("layout", `a combo that does not start: {text}`)
	end
	done, text = build_layout(layout_of(9), {})
	if done ~= "" or not text:find("9 Slot Swappers, 8 may be spent", 1, true) then
		report("layout", `more swaps than allowed: "{done}", {text}`)
	end
	done, text = build_layout(nil, {})
	if done ~= "" or not text:find("Find The Best Layout", 1, true) then
		report("layout", `without a layout: "{done}", {text}`)
	end
	if not HiveLayout.Question():find("Find The Best Layout", 1, true) then
		report("layout", "it asks to build a layout that is not there")
	end
	--refused in the middle
	local swap_before = Combos.Swap
	Combos.Swap = function(swap)
		if swap.Bee == "3" then
			return false, "Changed"
		end
		return swap_before(swap)
	end
	done, text = build_layout(layout_of(4), {})
	if done ~= "1 2" or not text:find("after 2 of 4 swaps: the hive changed", 1, true) then
		report("layout", `refused in the middle: "{done}", {text}`)
	end
	run_task("auto_combo")
	if #swapped ~= 2 then
		report("layout", "it goes on after it was refused")
	end
	--something more important comes after the second swap, then it goes on with the third
	Combos.Swap = function(swap)
		if #swapped == 1 then
			State.Context.Cancelled = true
		end
		return swap_before(swap)
	end
	done = build_layout(layout_of(4), { "Old", "New" })
	local goes_on = Manager.EnabledTasks.auto_combo
	Combos.Swap = swap_before
	run_task("auto_combo")
	if done ~= "1 2" or not goes_on or table.concat(swapped, " ") ~= "1 2 3 4" then
		report("layout", `stopped for something else: "{done}", then "{table.concat(swapped, " ")}"`)
	end
	Combos.Swap = swap_before
	for name, fn in combos_before do
		Combos[name] = fn
	end
	State.Notify = notify_before
	stand(stood)

	-- Runes: activates what is ready, changes the shape of one that stays silent, leaves alone what it can't reach
	do
		local Runes = import("@s/plus/beesmas/runes")
		local Anomalies = import("@s/plus/beesmas/anomalies")
		local runes_before, left_before = table.clone(Runes), Anomalies.LeftIn
		local presses, near = {}, true
		local rune
		local function put_rune(status, change_left)
			rune = {
				ID = 1,
				Field = "Rose Field",
				Position = vector3(0, 0, 0),
				Status = status,
				Left = 0,
				Shape = "old",
				ChangeLeft = change_left,
				Combos = {},
				Unknown = 0,
			}
			table.clear(presses)
		end
		Runes.List = function()
			return { table.clone(rune) }
		end
		Runes.InReach = function()
			return near
		end
		Runes.StandAt = constant({})
		Runes.RunningCombos = constant(1)
		Runes.Press = function(pressed)
			table.insert(presses, pressed.Status)
			if rune.Status == "Ready" then
				rune.Status = "Busy"
			else
				rune.Status, rune.Shape, rune.ChangeLeft = "Ready", "new", nil
			end
		end
		Config.State.rune_auto, Config.State.rune_change, Config.State.rune_fields_bl = true, true, {}
		Config.State.anomaly_farm = false
		local function look(what, wanted)
			run_task("runes")
			local got = table.concat(presses, " ")
			if got ~= wanted then
				report("runes", `{what}: pressed "{got}", not "{wanted}"`)
			end
		end
		put_rune("Ready")
		look("a ready one", "Ready")
		put_rune("NoCombo", 100)
		look("one without a combo", "")
		put_rune("NoCombo", 0)
		look("one that was silent for two hours", "NoCombo")
		look("its new shape fits", "NoCombo Ready")
		put_rune("NoCombo", 0)
		Config.State.rune_change = false
		look("changing is off", "")
		put_rune("Ready")
		Config.State.rune_fields_bl = { ["Rose Field"] = true }
		look("a field that is not allowed", "")
		Config.State.rune_fields_bl = {}
		near = false
		look("one that can't be reached", "")
		near = true
		clock -= 4900
		look("not again right after that", "")
		clock += 4900
		for name, fn in runes_before do
			Runes[name] = fn
		end

		-- an anomaly: starts and ends with the news of the game, or with its folder
		local happenings, folder = make("Happenings"), make("BrambleAnomaly")
		local attributes = { RosebudLevel = 4 }
		rawset(folder, "GetAttribute", function(_, name)
			return attributes[name]
		end)
		local function bramble(name, pos, values)
			local model, top = make(name), make("Top")
			rawset(top, "Position", pos)
			rawset(top, "IsA", constant(true))
			rawset(model, "Name", name)
			rawset(model, "FindFirstChild", constant(top))
			rawset(model, "GetExtentsSize", constant(vector3(30, 8, 26)))
			rawset(model, "IsA", constant(true))
			rawset(model, "GetAttribute", function(_, attribute)
				return values[attribute]
			end)
			return model
		end
		local up = { State = "Up", Need = 100, Meter = 90, Level = 1 }
		local middle = State.FieldPosition
		local brambles = {
			bramble("Bramble1", middle + vector3(8, 0, 0), { State = "Defeated", Need = 100, Meter = 100 }),
			bramble("Bramble2", middle + vector3(30, 0, 0), up),
			bramble("Bramble3", middle + vector3(-6, 0, 0), { State = "Up", Need = 100, Meter = 0 }),
		}
		rawset(folder, "GetChildren", constant(brambles))
		rawset(happenings, "FindFirstChild", function(_, name)
			return if name == "BrambleAnomaly" then rawget(happenings, "here") else nil
		end)
		rawset(world, "Happenings", happenings)
		Config.State.anomaly_farm, Config.State.anomaly_fields_bl = true, {}
		Manager.EnabledTasks.anomaly = true
		if run_task("anomaly") ~= true or Anomalies.Current() then
			report("anomaly", "it farms one that is not there")
		end
		rawset(happenings, "here", folder)
		FieldApi.Set("Rose Field", true, true)
		if run_task("anomaly") ~= "farm" or State.FarmingFieldName ~= "Rose Field" then
			report("anomaly", `it does not farm the one that runs, but {State.FarmingFieldName}`)
		end
		if Anomalies.Level("Rose Field") ~= 4 then
			report("anomaly", "its level is not known")
		end
		stand(middle)
		local spot = Anomalies.Spot("Rose Field")
		if not spot or math.abs(spot.X - middle.X - 30) > 0.1 or spot.Range ~= 15 then
			report("anomaly", `it stays at {if spot then `{spot.X}, range {spot.Range}` else "nothing"}`)
		end
		for _, entry in Manager.Fallback do
			if entry.Name == "anomaly_spot" then
				table.clear(State.Context)
				run("anomaly_spot", function()
					return entry.FN(State.Context)
				end, 300)
			end
		end
		if State.Context.Range ~= 15 or math.abs(State.Context.Origin.X - middle.X - 30) > 0.1 then
			report("anomaly", "everything else is not kept near the Bramble")
		end
		up.State = "Defeated"
		spot = Anomalies.Spot("Rose Field")
		if not spot or math.abs(spot.X - middle.X + 6) > 0.1 then
			report("anomaly", "it does not go on with the next Bramble")
		end
		Config.State.anomaly_fields_bl = { ["Rose Field"] = true }
		if Anomalies.Current() then
			report("anomaly", "a field that is not allowed is farmed")
		end
		--one that was paid for is farmed anyway
		Anomalies.Claim("Rose Field")
		if Anomalies.Current() ~= "Rose Field" then
			report("anomaly", "the one of the Rune Shards is not farmed")
		end
		Config.State.anomaly_farm = false
		rawset(happenings, "here", nil)
		clock += 60
		if run_task("anomaly") ~= true or Anomalies.Current() then
			report("anomaly", "it goes on after the end")
		end

		-- Rune Shards: only with the switch or the button, and never below what is kept
		local Shards = import("@s/plus/beesmas/rune_shards")
		local use_before, used_at = Shards.Use, {}
		Shards.Use = function(where)
			table.insert(used_at, where)
			cache.Eggs.RuneShards -= 1
			cache.PlayerActiveTimes["Rune Shards"] = clock
			return true
		end
		FieldApi.FieldNames["Rose Field"] = true
		local find_before = FieldApi.Find
		FieldApi.Find = constant("Rose Field")
		cache.Eggs.RuneShards = 4
		Config.State.shards_use, Config.State.shards_field = true, "Rose Field"
		Config.State.shards_keep, Config.State.shards_every = 2, 30
		for _ = 1, 4 do
			run_task("rune_shards")
		end
		if #used_at ~= 2 or cache.Eggs.RuneShards ~= 2 then
			report("rune_shards", `{#used_at} were used, {cache.Eggs.RuneShards} are left of 4 with 2 to keep`)
		end
		Config.State.shards_use = false
		Config.RunAction("shards_now")
		run_task("rune_shards")
		if #used_at ~= 3 or Manager.EnabledTasks.rune_shards then
			report("rune_shards", `the button used {#used_at - 2}`)
		end
		run_task("rune_shards")
		if #used_at ~= 3 then
			report("rune_shards", "one press of the button uses more than one")
		end
		Shards.Use, FieldApi.Find = use_before, find_before
		Anomalies.LeftIn = left_before
		rawset(world, "Happenings", nil)
		stand(stood)
	end
end

-- parts of the game that are missing here on purpose
-- and no download gives a script here
local expected = { "^check ", "^update$" }
local text = Errors.Text()
for source in text:gmatch("\n%[([^%]]+)%] x%d+") do
	local fine = false
	for _, pattern in expected do
		fine = fine or source:match(pattern) ~= nil
	end
	if not fine then
		report(source, text)
	end
end
print(`{MODE}: {count} runs`)
process.exit(if next(problems) then 1 else 0)

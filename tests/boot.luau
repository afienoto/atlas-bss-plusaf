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
	for _, mode in
		{ "tasks", "farm", "options", "background", "bundle" }
	do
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

local function signal(name)
	return setmetatable({}, {
		__index = function(_, key)
			return function()
				if key == "Wait" then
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

local meta = {}
function meta:__index(key)
	if type(key) == "string" then
		if key:sub(1, 2) == "__" then
			return nil
		elseif SIGNALS[key] then
			rawset(self, key, signal(key))
			return rawget(self, key)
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
rawset(game.ReplicatedFirst, "IsBeesmas", valued("IsBeesmas", true))
local player = game.Players.LocalPlayer
local stats = { Capacity = valued("Capacity", 1e6), Honey = valued("Honey", 1e6), Pollen = valued("Pollen", 10) }
function stats:FindFirstChild(name)
	return self[name]
end
rawset(player, "CoreStats", stats)
rawset(player, "SpawnPos", valued("SpawnPos", roblox.CFrame.new(0, 5, 0)))

local FIELDS = { "Rose Field", "Pepper Patch", "Clover Field", "Pine Tree Forest", "Stump Field", "Mountain Top Field" }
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
		return { Plastic = { DisplayName = "Plastic Planter", MaxGrowth = 7200 } }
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
	getconnections = function()
		return { { Function = nothing, Disable = nothing, Enable = nothing } }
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

const Types = require("@s/types")
const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State
const State = require("@s/state")
const Field = require("@s/movement/field")
const Items = require("@s/listeners/state").Items
const Listeners = require("@s/core/listeners")
const Events = require("@s/plus/remotes").Events
const KeepAway = require("@s/plus/keep_away").Away
const Daily = require("@s/plus/windy_daily")
const Player = require("@s/services").LocalPlayer

--- Its hit reaches 4.5 studs, but it jumps
const RADIUS = 14
const RANGE = 45
const MAX_DEATHS = 2
const DEATH_PAUSE = 1800
const LOOT_SECONDS = 8

type Windy = { Root: BasePart, Field: string }

local loot_field: string?
local loot_until = 0
local fighting: string?
local deaths = 0
local paused_until = 0

Listeners.Add(
	"windyKills",
	Events.ServerMonsterEvent.OnClientEvent:Connect(function(data: Types.MonsterEventData)
		if data.Action ~= "Kill" or type(data.MonsterType) ~= "string" then
			return
		elseif not string.find(data.MonsterType, "Windy Bee", 1, true) or not fighting then
			return
		end
		loot_field = fighting
		loot_until = os.clock() + LOOT_SECONDS
		deaths = 0
		Daily.Record()
	end)
)

Listeners.Add(
	"windyDeaths",
	Player.CharacterAdded:Connect(function()
		if not fighting then
			return
		end
		fighting = nil
		deaths += 1
		if deaths >= MAX_DEATHS then
			deaths = 0
			paused_until = os.clock() + DEATH_PAUSE
			const console = assert(State.Console)
			console.Warn("Died to Windy Bee twice, leaving it alone for 30 minutes")
		end
	end)
)

const function find(): Windy?
	for model in Items.WindyMob do
		const level = tonumber(string.match(model.Name, "Lvl (%d+)")) or 1
		if not model.Parent or level < StateConfig.windy_min or level > StateConfig.windy_max then
			continue
		end
		const root = model:FindFirstChild("HumanoidRootPart")
		const field = if root and root:IsA("BasePart") then Field.Find(root.Position) else nil
		if root and root:IsA("BasePart") and field and Field.FieldNames[field] then
			return { Root = root, Field = field }
		end
	end
	return nil
end

Manager.Add("windy", function(context)
	const now = os.clock()
	context.SkipConvert = true
	context.SkipSprinklers = true
	context.SkipMats = true
	const looting = loot_field
	if looting and now < loot_until then
		if State.FieldName ~= looting then
			Field.Set(looting)
		end
		context.NoFarm = true
		context.SkipFlower = true
		return "farm"
	end
	loot_field = nil

	const windy = if now >= paused_until
			and not (StateConfig.windy_degrade and Daily.Count() >= StateConfig.windy_max_kills)
		then find()
		else nil
	if not windy then
		fighting = nil
		context.SkipConvert = nil
		context.SkipSprinklers = nil
		context.SkipMats = nil
		return true
	end

	fighting = windy.Field
	if State.FieldName ~= windy.Field then
		Field.Set(windy.Field)
	end
	const console = assert(State.Console)
	console.Status(true, "Fighting Windy Bee in", windy.Field)

	if StateConfig.dodge_attacks then
		context.Dodge = true
	else
		if Field.Find(State.Root.Position) == windy.Field and not KeepAway(windy.Root, RADIUS) then
			return false
		end
		context.Avoid = { [windy.Root] = RADIUS }
	end
	context.Origin = windy.Root.Position
	context.Range = RANGE
	return "farm"
end)

const function refresh()
	paused_until, deaths = 0, 0
	Manager.Cancel("windy", StateConfig.windy, State.Task1, "Cancelled", true)
end
refresh()
Config.Subscribe("windy", refresh)
return nil

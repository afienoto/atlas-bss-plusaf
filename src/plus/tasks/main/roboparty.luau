const Types = require("@s/types")
const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State
const State = require("@s/state")
const Context = State.Context
const Remotes = require("@s/plus/remotes")
const Field = require("@s/movement/field")
const Toys = require("@s/features/toys")
const Materials = require("@s/features/materials").Run
const Core = require("@s/plus/party_core")
const Player = require("@s/services").LocalPlayer

const TOY = "Robo Party Cake"
const CHECK_SECONDS = 15
const RETRY = 300
const LOOK_SECONDS = 0.5
const AVOID_RADIUS = 9

local next_check, next_look = 0, 0
local mobs: { Core.PartyMob & { Part: BasePart } } = {}

--- The window with the remaining robots is there while a party runs
const function running(): boolean
	const gui = Player.PlayerGui:FindFirstChild("ScreenGui")
	const info = if gui then gui:FindFirstChild("RoboPartyInfo") else nil
	return info ~= nil and info:IsA("GuiObject") and info.Visible
end

const function look()
	next_look = os.clock() + LOOK_SECONDS
	table.clear(mobs)
	const me = State.Root.Position
	for _, model in workspace:GetChildren() do
		if not model:IsA("Model") or not string.find(model.Name, "Party ", 1, true) then
			continue
		end
		const part = model.PrimaryPart
		const field = if part then Field.Find(part.Position) else nil
		if part and field and not StateConfig.roboparty_mobs_bl[model.Name] then
			table.insert(mobs, {
				Name = model.Name,
				Field = field,
				Distance = (part.Position - me).Magnitude,
				Part = part,
			})
		end
	end
end

const function spawn_party(): boolean
	const toy = workspace.Toys:FindFirstChild(TOY)
	const platform = if toy then toy:FindFirstChild("Platform") else nil
	if not toy or not platform or not platform:IsA("BasePart") then
		next_check = os.clock() + RETRY
		return true
	end
	const left = Toys.GetCooldown(TOY, toy, Remotes.Cache())
	if left > 0 then
		next_check = os.clock() + math.min(left, RETRY)
		return true
	end
	if not Toys.DoToy(TOY, { Instance = toy, Position = platform.Position }) and not Context.Cancelled then
		next_check = os.clock() + RETRY
	end
	return false
end

Manager.Add("roboparty", function(context)
	if not running() then
		if not StateConfig.roboparty_spawn or os.clock() < next_check then
			return true
		end
		next_check = os.clock() + CHECK_SECONDS
		return spawn_party()
	elseif not StateConfig.roboparty then
		return true
	end

	if os.clock() >= next_look then
		look()
	end
	const field = Core.Choose(mobs :: any, State.FieldName)
	if not field then
		return true
	end
	if State.FieldName ~= field then
		Field.Set(field)
	end
	const console = assert(State.Console)
	console.Status(true, `Robo Party: {#mobs} robots, fighting in {field}`)

	Materials(context, {
		Skip = true,
		Stingers = StateConfig.stingers and StateConfig.stingers_wl["Robo Party"],
		StarSaw = StateConfig.starsaw and StateConfig.starsaw_wl["Robo Party"],
	})
	const avoid: Types.AvoidMap = {}
	for _, mob in mobs do
		if mob.Field == field then
			avoid[mob.Part] = AVOID_RADIUS
		end
	end
	if StateConfig.dodge_attacks then
		context.Dodge = true
	else
		context.Avoid = avoid
	end
	context.SkipConvert = true
	context.SkipSprinklers = true
	return "farm"
end)

const function refresh()
	next_check, next_look = 0, 0
	const enabled = StateConfig.roboparty or StateConfig.roboparty_spawn
	Manager.Cancel("roboparty", enabled, State.Task1, "Cancelled", true)
end
refresh()
for _, id in { "roboparty", "roboparty_spawn", "roboparty_mobs_bl" } do
	Config.OnChange(id, refresh)
end
return nil

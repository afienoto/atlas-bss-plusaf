const Types = require("@s/types")
const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State
const State = require("@s/state")
const Context = State.Context
const Remotes = require("@s/plus/remotes")
const Items = require("@s/listeners/state").Items
const Field = require("@s/movement/field")
const Toys = require("@s/features/toys")
const Core = require("@s/plus/party_core")

const TOY = "Gummy Beacon"
const CHECK_SECONDS = 15
const RETRY = 300
const LOOK_SECONDS = 0.5
const RADIUS = 9
--- What comes out of a Gummy Invasion
const MOBS = { "Goo Ghost", "Slime" }

local next_check, next_look = 0, 0
local mobs: { Core.PartyMob & { Part: BasePart } } = {}

const function look()
	next_look = os.clock() + LOOK_SECONDS
	table.clear(mobs)
	const me = State.Root.Position
	for model in Items.Mob do
		local wanted = false
		for _, name in MOBS do
			wanted = wanted or string.find(model.Name, name, 1, true) ~= nil
		end
		const root = if wanted and model.Parent then model:FindFirstChild("HumanoidRootPart") else nil
		const field = if root and root:IsA("BasePart") then Field.Find(root.Position) else nil
		if root and root:IsA("BasePart") and field and Field.FieldNames[field] then
			if not StateConfig.gummy_beacon_fields_bl[field] then
				table.insert(
					mobs,
					{ Name = model.Name, Field = field, Distance = (root.Position - me).Magnitude, Part = root }
				)
			end
		end
	end
end

const function activate(): boolean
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

Manager.Add("gummy", function(context)
	if StateConfig.gummy_beacon then
		if os.clock() >= next_look then
			look()
		end
		const field = Core.Choose(mobs :: any, State.FieldName)
		if field then
			if State.FieldName ~= field then
				Field.Set(field)
			end
			const console = assert(State.Console)
			console.Status(true, `Gummy Invasion: {#mobs} left, fighting in {field}`)
			const avoid: Types.AvoidMap = {}
			for _, mob in mobs do
				if mob.Field == field then
					avoid[mob.Part] = RADIUS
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
		end
	end

	if not StateConfig.gummy_beacon_activate or os.clock() < next_check then
		return true
	end
	next_check = os.clock() + CHECK_SECONDS
	return activate()
end)

const function refresh()
	next_check, next_look = 0, 0
	const enabled = StateConfig.gummy_beacon or StateConfig.gummy_beacon_activate
	Manager.Cancel("gummy", enabled, State.Task1, "Cancelled", true)
end
refresh()
for _, id in { "gummy_beacon", "gummy_beacon_activate", "gummy_beacon_fields_bl" } do
	Config.OnChange(id, refresh)
end
return nil

const Types = require("@s/types")
const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State
const State = require("@s/state")
const Context = State.Context
const Remotes = require("@s/plus/remotes")
const Items = require("@s/listeners/state").Items
const Field = require("@s/movement/field")
const Boosts = require("@s/plus/boosts")
const Quests = require("@s/features/quests")
const Reach = require("@s/plus/reach")
const Toys = require("@s/features/toys")
const Errands = require("@s/plus/errands")
const FarmParticle = require("@s/movement").FarmParticle
const Materials = require("@s/features/materials").Run
const FlowersToggle = require("@s/listeners/events/flowers")
const Services = require("@s/services")
const Player = Services.LocalPlayer
const WaitWhile = Services.WaitWhile

const FIELD = "Ant Field"
const BUFF = "Ant Challenge"
const MIN_BEES = 20
const CHECK_SECONDS = 5
const RETRY = 600
const BUY_INTERVAL = 300
const CHALLENGE_SECONDS = 310
--- Studs to keep from an ant, by how far it hits
const GIANT_RADIUS = 15
const ANT_RADIUS = 8
const FIRE_RADIUS = 5

local next_check = 0
local next_buy = 0
local started_at = -math.huge
local last_trip: number?

--- The challenge takes 5 minutes. The buff is the sure sign, being in its field right after the start another.
const function playing(): boolean
	if Remotes.GetBuffInfo(BUFF) then
		return true
	end
	return os.clock() - started_at < CHALLENGE_SECONDS and Field.Find(State.Root.Position) == FIELD
end

const function quest_wants_ants(): boolean
	if not StateConfig.quest_enabled or not StateConfig.quest_ants then
		return false
	end
	Quests.Refresh()
	for _, quest in Quests.State.Priority do
		if quest.Type == "Ant" then
			return true
		end
	end
	return false
end

const function get_toy(name: string): (Instance?, BasePart?)
	const toy = workspace.Toys:FindFirstChild(name)
	const platform = if toy then toy:FindFirstChild("Platform") else nil
	return toy, if platform and platform:IsA("BasePart") then platform else nil
end

const function buy_pass(): boolean
	const toy, platform = get_toy("Ant Pass Dispenser")
	next_buy = os.clock() + BUY_INTERVAL
	if not toy or not platform or Toys.GetCooldown("Ant Pass Dispenser", toy, Remotes.Cache()) > 30 then
		return false
	end
	return Toys.DoToy("Ant Pass Dispenser", { Instance = toy, Position = platform.Position })
end

const function start(): boolean
	const toy, platform = get_toy("Ant Challenge")
	if not toy or not platform then
		next_check = os.clock() + RETRY
		return true
	end

	const console = assert(State.Console)
	console.Status(nil, "Starting the Ant Challenge")
	if not Reach(platform.Position, "Ant Challenge") then
		if not Context.Cancelled then
			next_check = os.clock() + RETRY
		end
		return false
	end
	Field.Include(FIELD)
	started_at = os.clock()
	Remotes.Button("Toys", false, Player, toy)
	WaitWhile(function()
		return not Context.Cancelled and not playing()
	end, 10)
	if not playing() and not Context.Cancelled then
		started_at = -math.huge
		next_check = os.clock() + RETRY
		console.Warn("The Ant Challenge did not start")
	end
	return false
end

const function dangers(): Types.AvoidMap?
	const avoid: Types.AvoidMap = {}
	for mob in Items.Mob do
		if string.find(mob.Name, "Ant", 1, true) then
			const root = mob:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") then
				avoid[root] = if string.find(mob.Name, "Giant", 1, true) then GIANT_RADIUS else ANT_RADIUS
			end
		end
	end
	for flower in Items.AntFire do
		if flower:IsA("BasePart") then
			avoid[flower.Position] = FIRE_RADIUS
		end
	end
	return if next(avoid) then avoid else nil
end

--- Collecting pollen fills the meter, the bees kill what comes out
const function play(context: Types.Context): boolean | string
	const console = assert(State.Console)
	console.Status(true, "Ant Challenge")
	Field.Include(FIELD)
	if State.FieldName ~= FIELD then
		Field.Set(FIELD)
	end
	const center = assert(State.FieldPosition)
	if Field.Find(State.Root.Position) ~= FIELD then
		--the field is right behind the gate the game opened
		FarmParticle(center, 8)
		return false
	end

	Materials(context, {
		Skip = true,
		Stingers = StateConfig.stingers and StateConfig.stingers_wl["Ant Challenge"],
		StarSaw = StateConfig.starsaw and StateConfig.starsaw_wl["Ant Challenge"],
	})
	context.SkipConvert = true
	context.SkipMask = true
	context.SkipSprinklers = State.SprinklersField == FIELD or nil
	if StateConfig.dodge_attacks then
		context.Dodge = true
	else
		context.Avoid = dangers()
	end
	return "farm"
end

--early in the list: leaving for a mob or a planter would end the challenge
Manager.Add("ant_challenge", function(context)
	if playing() then
		return play(context)
	end
	if os.clock() < next_check then
		return true
	end
	next_check = os.clock() + CHECK_SECONDS

	--one for every trip: with ten passes it would be nearly an hour without farming
	const trip = Errands.Trip()
	if not trip or trip > 0 and trip == last_trip then
		return true
	end

	const data = Remotes.Cache()
	if
		State.Bees < MIN_BEES
		--it can wait, a strong boost can not
		or Boosts.HoldField()
		or Remotes.StatTools.CheckIfRoboBearChallengeIsActive(data)
		or not StateConfig.ant and not quest_wants_ants()
	then
		return true
	end

	if (data.Eggs.AntPass or 0) < 1 then
		if StateConfig.ant_buy_pass and os.clock() >= next_buy and (data.Eggs.Ticket or 0) > 0 then
			buy_pass()
			return false
		end
		return true
	end
	last_trip = trip
	return start()
end)

const function refresh()
	next_check, next_buy = 0, 0
	FlowersToggle()
	const enabled = StateConfig.ant or StateConfig.quest_enabled and StateConfig.quest_ants
	Manager.Cancel("ant_challenge", enabled, State.Task1, "Cancelled", true)
end
refresh()
Config.OnChange("ant", refresh)
--37.quests has the callback of this one
Config.Subscribe("quest_ants", refresh)
Config.OnChange("ant_buy_pass", refresh)
Config.Subscribe("quest_enabled", refresh)
return nil

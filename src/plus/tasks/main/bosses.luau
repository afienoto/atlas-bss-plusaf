const Types = require("@s/types")
const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State

const State = require("@s/state")
const Context = State.Context

const Services = require("@s/services")
const Player = Services.LocalPlayer
const WaitWhile = Services.WaitWhile
const RunService = Services.RunService

const Remotes = require("@s/plus/remotes")
const Items = require("@s/listeners/state").Items
const Field = require("@s/movement/field")
const Farm = require("@s/tasks").Farm
const Loot = require("@s/features/loot")
const Reach = require("@s/plus/reach")
const Arena = require("@s/plus/arena")
const Escape = require("@s/plus/bee_escape")
const KeepAway = require("@s/plus/keep_away").Away
const Materials = require("@s/features/materials").Run

type Boss = {
	read Name: string,
	read Setting: "tunnel_bear" | "king_beetle" | "crab",
	read Spawner: string,
	read Get: () -> Model?,
	read Bees: number,
	read Place: Types.ArenaPlace?,
	read Field: string?,
}

const BOSSES: { Boss } = {
	{
		Name = "King Beetle",
		Setting = "king_beetle",
		Spawner = "King Beetle Cave",
		Get = function()
			return Items.KingBeetle
		end,
		Bees = 5,
		Place = { Start = 2727, Radius = 75, WalkSpeed = 20 },
	},
	{
		Name = "Tunnel Bear",
		Setting = "tunnel_bear",
		Spawner = "TunnelBear",
		Get = function()
			return Items.TunnelBear
		end,
		Bees = 10,
		Place = { Start = 2994, Radius = 140, WalkSpeed = 6 },
	},
	{
		Name = "Coconut Crab",
		Setting = "crab",
		Spawner = "CoconutCrab",
		Get = function()
			return Items.CocoCrab
		end,
		Bees = 35,
		Field = "Coconut Field",
	},
}

const CHECK_SECONDS = 5
const MAX_DEATHS = 2
const DEATH_PAUSE = 3600
const RETRY = 600
--- Studs from where the boss appears, one try after the other
const WAIT_DISTANCES = { 45, 30, 18 }
const APPEAR_SECONDS = 5
const CRAB_RADIUS = 32
--- A falling coconut hits 20 studs around it
const COCONUT_RADIUS = 23
const FIELD_FIGHT_SECONDS = 600

local next_check = 0
const deaths: { [string]: number } = {}
const paused_until: { [string]: number } = {}

const function died(boss: Boss)
	const console = assert(State.Console)
	const count = (deaths[boss.Name] or 0) + 1
	deaths[boss.Name] = count
	if count >= MAX_DEATHS then
		deaths[boss.Name] = 0
		paused_until[boss.Name] = os.clock() + DEATH_PAUSE
		console.Warn(`Died to {boss.Name} {MAX_DEATHS} times, leaving it alone for an hour`)
	else
		console.Warn("Died to", boss.Name)
	end
	if State.Humanoid.Health <= 0 then
		Player.CharacterAdded:Wait()
		task.wait(1)
	end
end

const function finished(boss: Boss)
	const console = assert(State.Console)
	--it also disappears when the time is over
	const left = Remotes.MobTimeLeft(boss.Spawner)
	if left and left > 0 then
		deaths[boss.Name] = 0
		console.Log("Killed", boss.Name)
	else
		paused_until[boss.Name] = os.clock() + RETRY
		console.Warn(boss.Name, "got away")
	end
end

const function fight_in_arena(boss: Boss, place: Types.ArenaPlace, spawner: BasePart): boolean
	local model = boss.Get()
	for _, distance in WAIT_DISTANCES do
		if model then
			break
		elseif not Reach(Arena.Entrance(place, spawner.Position, distance), boss.Name) then
			if not Context.Cancelled then
				paused_until[boss.Name] = os.clock() + RETRY
				const console = assert(State.Console)
				const at = State.Root.Position
				const left = math.floor((at - spawner.Position).Magnitude)
				console.Warn(
					`Could not reach {boss.Name}, stopped {left} studs away at {math.floor(at.X)}, {math.floor(at.Y)}, {math.floor(
						at.Z
					)}`
				)
			end
			return false
		end
		WaitWhile(function()
			return not boss.Get() and not Context.Cancelled
		end, APPEAR_SECONDS)
		model = boss.Get()
	end
	if not model then
		if not Context.Cancelled then
			paused_until[boss.Name] = os.clock() + RETRY
		end
		return false
	end

	const result = Arena.Fight(place, boss.Name, model)
	if result == "died" then
		died(boss)
	elseif result ~= "stopped" then
		finished(boss)
		Arena.LootAround(State.Root.Position)
	end
	return false
end

const function fight_in_field(boss: Boss, field: string): boolean
	Field.Set(field)
	const started = os.clock()
	local seen = boss.Get() ~= nil

	while os.clock() - started < FIELD_FIGHT_SECONDS and RunService.Heartbeat:Wait() do
		if State.Humanoid.Health <= 0 then
			died(boss)
			return false
		elseif Context.Cancelled or not State.Active or not StateConfig.autofarm then
			return false
		end

		const model = boss.Get()
		if model then
			seen = true
		elseif seen then
			finished(boss)
			Loot(field, 4, 30)
			return false
		elseif Field.Find(State.Root.Position) == field and os.clock() - started > 90 then
			paused_until[boss.Name] = os.clock() + RETRY
			return false
		end

		const avoid: Types.AvoidMap = {}
		const now = os.clock()
		const dodging = StateConfig.dodge_attacks
		for pos, data in if dodging then {} else Items.CrabCoconut do
			if data.End > now then
				avoid[pos] = COCONUT_RADIUS
			end
		end

		const inside = Field.Find(State.Root.Position) == field
		const direction = if inside then Escape(State.Root.Position, field, avoid) else nil
		if direction then
			State.Humanoid:Move(direction, false)
			continue
		end

		const body = if model then model:FindFirstChild("HumanoidRootPart") else nil
		if body and body:IsA("BasePart") then
			if not dodging then
				if inside and not KeepAway(body, CRAB_RADIUS) then
					continue
				end
				avoid[body] = CRAB_RADIUS
			end
			Materials(Context, {
				Skip = true,
				Oil = StateConfig.crab_oil,
				Stingers = StateConfig.stingers and StateConfig.stingers_wl[boss.Name],
			})
		end

		Farm({
			SkipConvert = true,
			SkipSprinklers = true,
			SkipMats = true,
			Avoid = if next(avoid) then avoid else nil,
			Dodge = dodging or nil,
		})
		if Context.Cancelled and State.Humanoid.Health > 0 then
			return false
		end
	end
	return false
end

Manager.Add("bosses", function()
	const now = os.clock()
	if now < next_check then
		return true
	end
	next_check = now + CHECK_SECONDS

	for _, boss in BOSSES do
		if
			not Config.Values[boss.Setting]
			or State.Bees < boss.Bees
			or now < (paused_until[boss.Name] or 0)
			or not boss.Get() and not Remotes.IsMobReady(boss.Spawner)
		then
			continue
		end

		const spawners = workspace:FindFirstChild("MonsterSpawners")
		const spawner = if spawners then spawners:FindFirstChild(boss.Spawner) else nil
		if not spawner or not spawner:IsA("BasePart") then
			paused_until[boss.Name] = now + RETRY
			continue
		end

		const console = assert(State.Console)
		console.Status(nil, "Fighting", boss.Name)
		next_check = 0
		if boss.Place then
			return fight_in_arena(boss, boss.Place, spawner)
		elseif boss.Field and Field.FieldNames[boss.Field] then
			return fight_in_field(boss, boss.Field)
		end
	end
	return true
end, { "Passive", "Stay" })

const function refresh()
	next_check = 0
	table.clear(paused_until)
	const enabled = StateConfig.king_beetle or StateConfig.tunnel_bear or StateConfig.crab
	Manager.Cancel("bosses", enabled, State.Task1, "Cancelled", true)
end

refresh()
for _, boss in BOSSES do
	Config.OnChange(boss.Setting, refresh)
end
return nil

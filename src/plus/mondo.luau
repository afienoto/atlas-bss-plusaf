-- Mondo Chick: when he is here or about to come, waiting for him, and the fight. Used by the mondo task and before a
-- boost.
const Config = require("@s/core/config")
const StateConfig = Config.State
const State = require("@s/state")
const Context = State.Context

const Services = require("@s/services")
const RunService = Services.RunService
const Player = Services.LocalPlayer

const Items = require("@s/listeners/state").Items
const Field = require("@s/movement/field")
const Farm = require("@s/tasks").Farm
const Loot = require("@s/features/loot")
const WaitForMondo = require("@s/plus/instant_core").WaitForMondo
const Listeners = require("@s/core/listeners")

const FIELD = "Mountain Top Field"
const DESPAWN_SECONDS = 15 * 60
const MIN_BEES = 25
const MAX_DEATHS = 3

local seen: Model?
local seen_at = 0
local deaths = 0
--- When he was seen coming, by the clock of the server
local came_at: number?

Listeners.Add(
	"mondo_spawn",
	workspace.Monsters.ChildAdded:Connect(function(instance)
		if string.find(instance.Name, "Mondo Chick", 1, true) then
			came_at = workspace:GetServerTimeNow()
		end
	end)
)

--- He, when he can be beaten, and how many seconds he still stays
const function Here(): (Model?, number)
	const mondo = Items.Mondo
	if not mondo or not mondo.Parent or (State.Bees or 0) < MIN_BEES then
		return nil, 0
	end
	if seen ~= mondo then
		seen = mondo
		seen_at = os.clock()
		deaths = 0
	end
	if deaths >= MAX_DEATHS then
		return nil, 0
	end
	return mondo, DESPAWN_SECONDS - (os.clock() - seen_at)
end

--- Whether he comes within so many seconds
const function Coming(seconds: number): boolean
	const now = workspace:GetServerTimeNow()
	return (State.Bees or 0) >= MIN_BEES
		--he was here already in this hour
		and not (came_at and now - came_at < 600)
		and WaitForMondo(now, came_at, seconds)
end

--- Farms his field until he is there
const function Wait(): string
	if State.FieldName ~= FIELD then
		Field.Set(FIELD)
	end
	const console = assert(State.Console)
	console.Status(nil, "Waiting for Mondo Chick")
	Context.SkipConvert = true
	Context.SkipSprinklers = true
	return "farm"
end

const function Kill(mondo: Model)
	const console = assert(State.Console)
	console.Status(nil, "Killing Mondo Chick")
	Field.Set(FIELD)

	while mondo.Parent and RunService.Heartbeat:Wait() do
		if State.Humanoid.Health == 0 then
			deaths += 1
			console.Warn(
				if deaths < MAX_DEATHS then "Died to Mondo Chick" else "Died to Mondo Chick too often, leaving it alone"
			)
			Player.CharacterAdded:Wait()
			task.wait(1)
			return
		end

		Farm({ SkipConvert = true })
		if Context.Cancelled then
			return
		end
	end

	--it also disappears when nobody kills it in time
	if os.clock() - seen_at < DESPAWN_SECONDS - 5 then
		console.Log("Mondo Chick is dead")
		if StateConfig.mondo_loot then
			Loot(FIELD, 4, 40)
		end
	end
end

return { Here = Here, Coming = Coming, Wait = Wait, Kill = Kill }

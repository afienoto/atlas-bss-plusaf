const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State
const State = require("@s/state")
const Context = State.Context
const Remotes = require("@s/plus/remotes")
const Items = require("@s/listeners/state").Items
const Toys = require("@s/features/toys")
const Arena = require("@s/plus/arena")
const Player = require("@s/services").LocalPlayer
const WaitWhile = require("@s/services").WaitWhile

const TOY = "Snowbear"
const CHECK_SECONDS = 15
const RETRY = 300
const DEATH_PAUSE = 3600
const RADIUS = 60
const WALK_SPEED = 25

local next_check = 0

const function find(): Model?
	for model in Items.Snowbear do
		if model.Parent and model:IsA("Model") then
			return model
		end
	end
	return nil
end

Manager.Add("snowbear", function()
	if os.clock() < next_check then
		return true
	end
	next_check = os.clock() + CHECK_SECONDS

	const toy = workspace.Toys:FindFirstChild(TOY)
	const platform = if toy then toy:FindFirstChild("Platform") else nil
	if not toy or not platform or not platform:IsA("BasePart") then
		next_check = os.clock() + RETRY
		return true
	end

	const console = assert(State.Console)
	const position = platform.Position
	local bear = find()
	if not bear then
		const left = Toys.GetCooldown(TOY, toy, Remotes.Cache())
		if left > 0 then
			next_check = os.clock() + math.min(left, RETRY)
			return true
		end
		if not Toys.DoToy(TOY, { Instance = toy, Position = position }) then
			if not Context.Cancelled then
				next_check = os.clock() + RETRY
			end
			return false
		end
		WaitWhile(function()
			return not Context.Cancelled and not find()
		end, 8)
		bear = find()
	end
	if not bear or Context.Cancelled then
		return false
	end

	console.Status(nil, "Fighting", bear.Name)
	const result = Arena.Fight(Arena.PlaceNear(position, RADIUS, WALK_SPEED), TOY, bear)
	if result == "died" then
		next_check = os.clock() + DEATH_PAUSE
		console.Warn("Died to the Snowbear, leaving it alone for an hour")
		if State.Humanoid.Health <= 0 then
			Player.CharacterAdded:Wait()
			task.wait(1)
		end
	elseif result ~= "stopped" then
		console.Log("The Snowbear is gone, collecting its loot")
		Arena.LootAround(position)
	end
	return false
end, { "Passive", "Stay" })

const function refresh()
	next_check = 0
	Manager.Cancel("snowbear", StateConfig.snowbear, State.Task1, "Cancelled", true)
end
refresh()
Config.OnChange("snowbear", refresh)
return nil

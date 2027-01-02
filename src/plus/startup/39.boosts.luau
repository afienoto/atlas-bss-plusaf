-- Boosts that are used from anywhere: dice, the Sticker Stack and the Nectar Condenser.
const Tasks = require("@s/core/tasks")
const Config = require("@s/core/config")
const StateConfig = Config.State
const State = require("@s/state")
const Remotes = require("@s/plus/remotes")
const Boosts = require("@s/plus/boosts")
const Dice = require("@s/plus/dice_core")
const Field = require("@s/movement/field")

const ROLL_SECONDS = 4
const MOST_ROLLS = 12

--- The stats of the game can be behind, so one Glitter is not followed by a second one at once
const GLITTER_RETRY = 60

const may_roll = Dice.Limit(MOST_ROLLS)
local glitter_at = -math.huge

const function roll()
	--Boost Mode has its own dice and limits
	const own = State.Boosting ~= nil and State.Boosting ~= "Watch"
	if not StateConfig.boosters_enabled or not StateConfig.autofarm or own then
		return
	end
	const data = Remotes.Cache()
	if Remotes.StatTools.CheckIfRoboBearChallengeIsActive(data) then
		return
	end

	const running = Boosts.Running()
	const options = {
		Wanted = StateConfig.boosters_wanted,
		Time = StateConfig.boosters_dice_time,
		Keep = StateConfig.boosters_dice_keep,
		Required = StateConfig.boosters_required,
	}
	const field = State.FarmingFieldName
	const last = data.PlayerActiveTimes.Glitter
	if
		StateConfig.boosters_allowed.Glitter
		and field
		and not StateConfig.boosters_fields_bl[field]
		and Field.Find(State.Root.Position) == field
		and Dice.WantsGlitter(
			running[field],
			data.Eggs.Glitter or 0,
			if last then workspace:GetServerTimeNow() - last else nil,
			options
		)
		and os.clock() - glitter_at > GLITTER_RETRY
	then
		glitter_at = os.clock()
		assert(State.Console).Log("Using Glitter")
		Remotes.Event.PlayerActivesCommand({ Name = "Glitter" })
		return
	end

	const item = Dice.Choose(running, function(field)
		return Field.FieldNames[field] == true and not StateConfig.boosters_fields_bl[field]
	end, StateConfig.boosters_allowed, data.Eggs, options)
	if not item or not may_roll(os.clock()) then
		return
	end

	const name = Remotes.EggTypes[item].DisplayName
	const console = assert(State.Console)
	console.Log("Rolling", name)
	Remotes.Event.PlayerActivesCommand({ Name = name })
end

Tasks.Add("dice", function()
	while true do
		task.wait(ROLL_SECONDS)
		pcall(roll)
	end
end)
return true

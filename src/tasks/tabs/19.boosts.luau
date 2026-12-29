-- Boosts that are used from anywhere: dice, the Sticker Stack and the Nectar Condenser.
const Tasks = require("@s/core/tasks")
const Config = require("@s/core/config")
const StateConfig = Config.State
const State = require("@s/state")
const Remotes = require("@s/remotes")
const Boosts = require("@s/features/boosts")
const Dice = require("@s/features/dice_core")
const Field = require("@s/movement/field")

const ROLL_SECONDS = 4
const MOST_ROLLS = 12

const may_roll = Dice.Limit(MOST_ROLLS)

const function roll()
	if not StateConfig.boosters_enabled or not StateConfig.autofarm then
		return
	end
	const data = Remotes.Cache()
	if Remotes.StatTools.CheckIfRoboBearChallengeIsActive(data) then
		return
	end

	const item = Dice.Choose(
		Boosts.Running(),
		function(field)
			return Field.FieldNames[field] == true and not StateConfig.boosters_fields_bl[field]
		end,
		StateConfig.boosters_allowed,
		data.Eggs,
		{
			Wanted = StateConfig.boosters_wanted,
			Time = StateConfig.boosters_dice_time,
			Keep = StateConfig.boosters_dice_keep,
			Required = StateConfig.boosters_required,
		}
	)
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
